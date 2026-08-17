import Foundation
import SwiftUI

class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var members: [GroupMember] = []
    @Published var inputText = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    private let apiService = APIService.shared
    private let userService = UserService.shared
    private let webSocketService = WebSocketService.shared
    
    let group: Group
    
    private var lastTime: String?
    private var nextTime: String?
    
    init(group: Group) {
        self.group = group
        setupWebSocket()
    }
    
    // MARK: - 设置WebSocket
    private func setupWebSocket() {
        guard let userId = userService.currentUser?.id else { return }
        
        webSocketService.connect(groupId: group.id, userId: userId)
        
        // 监听新消息
        webSocketService.$receivedMessage
            .compactMap { $0 }
            .sink { [weak self] message in
                self?.handleNewMessage(message)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - 处理新消息
    private func handleNewMessage(_ message: Message) {
        if message.groupId == group.id {
            messages.append(message)
        }
    }
    
    // MARK: - 加载消息历史
    func loadMessages() {
        guard let userId = userService.currentUser?.id else { return }
        
        isLoading = true
        
        apiService.getMessageHistory(groupId: group.id, userId: userId, lastTime: lastTime) { [weak self] result in
            self?.isLoading = false
            
            switch result {
            case .success(let response):
                self?.messages = response.item
                self?.lastTime = response.lastTime
                self?.nextTime = response.nextTime
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
            }
        }
    }
    
    // MARK: - 加载更多消息
    func loadMoreMessages() {
        guard let userId = userService.currentUser?.id, let lastTime = lastTime else { return }
        
        apiService.getMessageHistory(groupId: group.id, userId: userId, lastTime: lastTime) { [weak self] result in
            switch result {
            case .success(let response):
                self?.messages.insert(contentsOf: response.item, at: 0)
                self?.lastTime = response.lastTime
            case .failure(let error):
                print("加载更多消息失败: \(error)")
            }
        }
    }
    
    // MARK: - 加载群成员
    func loadMembers() {
        apiService.getGroupMembers(groupId: group.id) { [weak self] result in
            switch result {
            case .success(let members):
                self?.members = members
            case .failure(let error):
                print("加载群成员失败: \(error)")
            }
        }
    }
    
    // MARK: - 发送消息
    func sendMessage() {
        guard let userId = userService.currentUser?.id else { return }
        guard !inputText.trimmed().isEmpty else { return }
        
        let messageText = inputText.trimmed()
        inputText = ""
        
        // 检查是否有@提醒
        let toWho = extractMentions(from: messageText)
        let messageType = toWho.isEmpty ? MessageType.normal.rawValue : MessageType.mention.rawValue
        
        apiService.sendMessage(
            groupId: group.id,
            userId: userId,
            message: messageText,
            contentType: MessageContentType.text.rawValue,
            messageType: messageType,
            toWho: toWho.isEmpty ? nil : toWho.joined(separator: ",")
        ) { [weak self] result in
            switch result {
            case .success(let message):
                self?.messages.append(message)
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
            }
        }
    }
    
    // MARK: - 发送图片（单张）
    func sendImage(_ image: UIImage) {
        sendImages([image])
    }
    
    // MARK: - 发送图片（多张）
    func sendImages(_ images: [UIImage]) {
        guard let userId = userService.currentUser?.id else { return }
        guard !images.isEmpty else { return }
        
        isLoading = true
        
        var uploadedUrls: [String] = []
        var hasError = false
        let uploadGroup = DispatchGroup()
        
        // 上传所有图片
        for image in images {
            uploadGroup.enter()
            
            apiService.uploadImage(image) { (result: Result<String, Error>) in
                defer { uploadGroup.leave() }
                
                switch result {
                case .success(let fileUrl):
                    uploadedUrls.append(fileUrl)
                case .failure(let error):
                    hasError = true
                    print("图片上传失败: \(error.localizedDescription)")
                }
            }
        }
        
        // 所有图片上传完成后发送消息
        uploadGroup.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            
            self.isLoading = false
            
            if hasError {
                self.errorMessage = "部分图片上传失败"
                self.showError = true
            }
            
            if !uploadedUrls.isEmpty {
                // 将多个图片URL用逗号分隔
                let fileSrc = uploadedUrls.joined(separator: ",")
                let messageText = uploadedUrls.count > 1 ? "[图片x\(uploadedUrls.count)]" : "[图片]"
                
                self.apiService.sendMessage(
                    groupId: self.group.id,
                    userId: userId,
                    message: messageText,
                    contentType: MessageContentType.image.rawValue,
                    fileSrc: fileSrc
                ) { (messageResult: Result<Message, Error>) in
                    switch messageResult {
                    case .success(let message):
                        self.messages.append(message)
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                        self.showError = true
                    }
                }
            }
        }
    }
    
    // MARK: - 发送文件
    func sendFile(_ fileURL: URL) {
        guard let userId = userService.currentUser?.id else { return }
        
        isLoading = true
        
        // 先上传文件
        apiService.uploadFile(fileURL) { [weak self] (result: Result<String, Error>) in
            guard let self = self else { return }
            
            switch result {
            case .success(let fileUrl):
                let fileName = fileURL.lastPathComponent
                // 上传成功后发送消息
                self.apiService.sendMessage(
                    groupId: self.group.id,
                    userId: userId,
                    message: fileName,
                    contentType: MessageContentType.file.rawValue,
                    fileSrc: fileUrl
                ) { (messageResult: Result<Message, Error>) in
                    self.isLoading = false
                    switch messageResult {
                    case .success(let message):
                        self.messages.append(message)
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                        self.showError = true
                    }
                }
            case .failure(let error):
                self.isLoading = false
                self.errorMessage = "文件上传失败: \(error.localizedDescription)"
                self.showError = true
            }
        }
    }
    
    // MARK: - 发送私聊消息
    func sendPrivateMessage(to targetUserId: Int, message: String) {
        guard let userId = userService.currentUser?.id else { return }
        
        apiService.sendMessage(
            groupId: group.id,
            userId: userId,
            message: message,
            contentType: MessageContentType.text.rawValue,
            messageType: MessageType.privateChat.rawValue,
            privateUserId: targetUserId
        ) { [weak self] result in
            switch result {
            case .success(let message):
                self?.messages.append(message)
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
            }
        }
    }
    
    // MARK: - 提取@提醒
    private func extractMentions(from text: String) -> [String] {
        var mentions: [String] = []
        let pattern = "@([\\w\\u4e00-\\u9fa5]+)"
        
        if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
            let matches = regex.matches(in: text, options: [], range: NSRange(text.startIndex..., in: text))
            for match in matches {
                if let range = Range(match.range(at: 1), in: text) {
                    mentions.append(String(text[range]))
                }
            }
        }
        
        return mentions
    }
    
    // MARK: - 删除消息
    func deleteMessage(_ message: Message) {
        guard let userId = userService.currentUser?.id else { return }
        
        apiService.deleteMessage(recordId: message.recordId, userId: userId) { [weak self] result in
            switch result {
            case .success:
                self?.messages.removeAll { $0.id == message.id }
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
            }
        }
    }
    
    // MARK: - 标记已读
    func markAsRead() {
        guard let userId = userService.currentUser?.id else { return }
        
        apiService.markMessageRead(groupId: group.id, userId: userId) { result in
            switch result {
            case .success:
                print("标记已读成功")
                // 通知群聊列表更新未读数
                NotificationCenter.default.post(
                    name: NSNotification.Name("GroupMarkedAsRead"),
                    object: nil,
                    userInfo: ["groupId": self.group.id]
                )
            case .failure(let error):
                print("标记已读失败: \(error)")
            }
        }
    }
    
    // MARK: - 断开WebSocket
    func disconnect() {
        webSocketService.disconnect()
    }
    
    private var cancellables = Set<AnyCancellable>()
}

import Combine
