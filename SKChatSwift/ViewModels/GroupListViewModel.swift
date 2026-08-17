import Foundation
import SwiftUI
import Combine

class GroupListViewModel: ObservableObject {
    @Published var groups: [Group] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var totalUnreadCount = 0
    
    private let apiService = APIService.shared
    private let userService = UserService.shared
    private let webSocketService = WebSocketService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupWebSocketListener()
        setupNotificationListener()
    }
    
    // MARK: - 设置WebSocket监听
    private func setupWebSocketListener() {
        // 监听新消息
        webSocketService.$receivedMessage
            .compactMap { $0 }
            .sink { [weak self] message in
                self?.handleNewMessage(message)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - 设置通知监听
    private func setupNotificationListener() {
        // 监听群聊标记已读通知
        NotificationCenter.default.publisher(for: NSNotification.Name("GroupMarkedAsRead"))
            .sink { [weak self] notification in
                if let groupId = notification.userInfo?["groupId"] as? Int {
                    self?.handleGroupMarkedAsRead(groupId)
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - 处理群聊标记已读
    private func handleGroupMarkedAsRead(_ groupId: Int) {
        if let index = groups.firstIndex(where: { $0.id == groupId }) {
            groups[index].unreadCount = 0
            
            // 更新总未读数
            totalUnreadCount = groups.reduce(0) { $0 + ($1.unreadCount ?? 0) }
            
            print("群聊 \(groupId) 未读数已清零")
        }
    }
    
    // MARK: - 处理新消息
    private func handleNewMessage(_ message: Message) {
        guard let currentUserId = userService.currentUser?.id else { return }
        
        // 查找对应的群聊
        if let index = groups.firstIndex(where: { $0.id == message.groupId }) {
            // 更新最后一条消息
            groups[index].latestMessage = message.message
            groups[index].latestMessageTimestamp = message.createTimestamp
            
            // 格式化时间
            if let timestamp = message.createTimestamp {
                let date = Date(timeIntervalSince1970: TimeInterval(timestamp) / 1000)
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                groups[index].latestMessageTime = formatter.string(from: date)
            }
            
            // 如果不是自己发送的消息，增加未读数
            if message.userId != currentUserId {
                let currentUnread = groups[index].unreadCount ?? 0
                groups[index].unreadCount = currentUnread + 1
                
                // 更新总未读数
                totalUnreadCount = groups.reduce(0) { $0 + ($1.unreadCount ?? 0) }
            }
            
            // 将该群聊移到最前面
            let group = groups.remove(at: index)
            groups.insert(group, at: 0)
            
            print("群聊列表已更新: 群\(message.groupId), 未读数: \(groups[0].unreadCount ?? 0)")
        }
    }
    
    func loadGroups() {
        guard let userId = userService.currentUser?.id else { return }
        
        isLoading = true
        
        apiService.getGroupList(userId: userId) { [weak self] result in
            self?.isLoading = false
            
            switch result {
            case .success(let response):
                self?.groups = response.items
                self?.totalUnreadCount = response.totalUnreadCount
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
            }
        }
    }
    
    func deleteGroup(_ group: Group) {
        guard let userId = userService.currentUser?.id else { return }
        
        apiService.deleteGroup(groupId: group.id, userId: userId) { [weak self] result in
            switch result {
            case .success:
                self?.loadGroups()
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
            }
        }
    }
    
    func markGroupAsRead(_ group: Group) {
        guard let userId = userService.currentUser?.id else { return }
        
        apiService.markMessageRead(groupId: group.id, userId: userId) { [weak self] result in
            switch result {
            case .success:
                // 更新本地未读数
                if let index = self?.groups.firstIndex(where: { $0.id == group.id }) {
                    self?.groups[index].unreadCount = 0
                    self?.totalUnreadCount = self?.groups.reduce(0) { $0 + ($1.unreadCount ?? 0) } ?? 0
                }
            case .failure(let error):
                print("标记已读失败: \(error)")
            }
        }
    }
}
