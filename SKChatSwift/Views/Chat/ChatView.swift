import SwiftUI

struct ChatView: View {
    @StateObject private var viewModel: ChatViewModel
    @Environment(\.presentationMode) var presentationMode
    @State private var showMembers = false
    @State private var showImagePicker = false
    @State private var showDocumentPicker = false
    @State private var showMentionPicker = false
    @State private var selectedImages: [UIImage] = []
    @State private var selectedFileURL: URL?
    
    init(group: Group) {
        _viewModel = StateObject(wrappedValue: ChatViewModel(group: group))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // 消息列表
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            MessageRowView(message: message, currentUserId: UserService.shared.currentUser?.id ?? 0)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _ in
                    if let lastMessage = viewModel.messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            Divider()
            
            // 工具栏
            HStack(spacing: 20) {
                // 图片按钮
                Button(action: {
                    showImagePicker = true
                }) {
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundColor(Color(hex: Constants.Colors.primary))
                }
                
                // 文件按钮
                Button(action: {
                    showDocumentPicker = true
                }) {
                    Image(systemName: "doc")
                        .font(.title2)
                        .foregroundColor(Color(hex: Constants.Colors.primary))
                }
                
                // @按钮
                Button(action: {
                    showMentionPicker = true
                }) {
                    Image(systemName: "at")
                        .font(.title2)
                        .foregroundColor(Color(hex: Constants.Colors.primary))
                }
                
                Spacer()
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            
            // 输入框
            HStack(spacing: 12) {
                TextField("输入消息...", text: $viewModel.inputText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .onSubmit {
                        viewModel.sendMessage()
                    }
                
                if viewModel.isLoading {
                    ProgressView()
                        .frame(width: 36, height: 36)
                } else {
                    Button(action: {
                        viewModel.sendMessage()
                    }) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color(hex: Constants.Colors.primary))
                            .cornerRadius(18)
                    }
                    .disabled(viewModel.inputText.trimmed().isEmpty)
                }
            }
            .padding()
            .background(Color(.systemBackground))
        }
        .navigationTitle("\(viewModel.group.groupName)(\(viewModel.members.count)人)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showMembers = true
                }) {
                    Image(systemName: "person.2.fill")
                }
            }
        }
        .sheet(isPresented: $showMembers) {
            GroupMembersView(members: viewModel.members)
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImages: $selectedImages, maxSelection: 9)
        }
        .sheet(isPresented: $showDocumentPicker) {
            DocumentPicker(selectedFileURL: $selectedFileURL)
        }
        .sheet(isPresented: $showMentionPicker) {
            MentionPickerView(members: viewModel.members) { selectedMember in
                viewModel.inputText += "@\(selectedMember.user?.nickname ?? "") "
                showMentionPicker = false
            }
        }
        .onChange(of: selectedImages) { images in
            if !images.isEmpty {
                viewModel.sendImages(images)
                selectedImages = []
            }
        }
        .onChange(of: selectedFileURL) { fileURL in
            if let fileURL = fileURL {
                viewModel.sendFile(fileURL)
                selectedFileURL = nil
            }
        }
        .onAppear {
            viewModel.loadMessages()
            viewModel.loadMembers()
            viewModel.markAsRead()
        }
        .onDisappear {
            viewModel.disconnect()
        }
        .alert("错误", isPresented: $viewModel.showError) {
            Button("确定", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "未知错误")
        }
    }
}

struct MessageRowView: View {
    let message: Message
    let currentUserId: Int
    
    var isCurrentUser: Bool {
        message.userId == currentUserId
    }
    
    var isPrivateMessage: Bool {
        message.messageType == MessageType.privateChat.rawValue
    }
    
    var hasMention: Bool {
        message.messageType == MessageType.mention.rawValue
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if isCurrentUser {
                Spacer()
            }
            
            if !isCurrentUser {
                // 对方头像
                Circle()
                    .fill(Color.gray)
                    .frame(width: Constants.Sizes.avatarSize, height: Constants.Sizes.avatarSize)
                    .overlay(
                        Text(String(message.user?.nickname.prefix(1) ?? "?"))
                            .foregroundColor(.white)
                    )
            }
            
            VStack(alignment: isCurrentUser ? .trailing : .leading, spacing: 4) {
                if !isCurrentUser {
                    HStack(spacing: 4) {
                        Text(message.user?.nickname ?? "未知用户")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        // 私聊标识
                        if isPrivateMessage {
                            Text("[私聊]")
                                .font(.caption2)
                                .foregroundColor(.orange)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 2)
                                .background(Color.orange.opacity(0.2))
                                .cornerRadius(4)
                        }
                    }
                }
                
                // 消息内容
                if message.contentType == MessageContentType.text.rawValue {
                    // 文本消息（支持@高亮）
                    Text(highlightMentions(message.message))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(isCurrentUser ? Color(hex: Constants.Colors.chatBubbleMe) : Color(hex: Constants.Colors.chatBubbleOther))
                        .foregroundColor(isCurrentUser ? .white : .black)
                        .cornerRadius(Constants.Sizes.messageBubbleCornerRadius)
                } else if message.contentType == MessageContentType.image.rawValue {
                    // 图片消息（支持九宫格）
                    if let fileSrc = message.fileSrc {
                        MultiImageView(fileSrc: fileSrc)
                    }
                } else if message.contentType == MessageContentType.file.rawValue {
                    // 文件消息
                    HStack {
                        Image(systemName: "doc.fill")
                            .font(.title)
                            .foregroundColor(Color(hex: Constants.Colors.primary))
                        VStack(alignment: .leading) {
                            Text(message.message)
                                .font(.subheadline)
                            Text("文件")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                
                // 时间
                if let createTime = message.createTime {
                    Text(formatTime(createTime))
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
            }
            
            if isCurrentUser {
                // 自己的头像
                Circle()
                    .fill(Color(hex: Constants.Colors.primary))
                    .frame(width: Constants.Sizes.avatarSize, height: Constants.Sizes.avatarSize)
                    .overlay(
                        Text(String(message.user?.nickname.prefix(1) ?? "?"))
                            .foregroundColor(.white)
                    )
            } else {
                Spacer()
            }
        }
    }
    
    private func formatTime(_ timeString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        if let date = formatter.date(from: timeString) {
            formatter.dateFormat = "HH:mm"
            return formatter.string(from: date)
        }
        
        return timeString
    }
    
    // 高亮@提醒
    private func highlightMentions(_ text: String) -> AttributedString {
        var attributedString = AttributedString(text)
        
        let pattern = "@([\\w\\u4e00-\\u9fa5]+)"
        if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
            let matches = regex.matches(in: text, options: [], range: NSRange(text.startIndex..., in: text))
            for match in matches.reversed() {
                if let range = Range(match.range, in: text) {
                    if let attributedRange = Range(range, in: attributedString) {
                        attributedString[attributedRange].foregroundColor = .blue
                        attributedString[attributedRange].font = .body.bold()
                    }
                }
            }
        }
        
        return attributedString
    }
}

struct GroupMembersView: View {
    let members: [GroupMember]
    @Environment(\.presentationMode) var presentationMode
    @State private var showPrivateChat = false
    @State private var selectedMember: GroupMember?
    @State private var privateMessage = ""
    
    var body: some View {
        NavigationView {
            List(members) { member in
                HStack {
                    Circle()
                        .fill(Color(hex: Constants.Colors.primary))
                        .frame(width: 40, height: 40)
                        .overlay(
                            Text(String(member.user?.nickname.prefix(1) ?? "?"))
                                .foregroundColor(.white)
                        )
                    
                    VStack(alignment: .leading) {
                        Text(member.user?.nickname ?? "未知用户")
                            .font(.headline)
                        
                        Text(roleText(member.role))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    // 私聊按钮（不显示自己）
                    if member.userId != UserService.shared.currentUser?.id {
                        Button(action: {
                            selectedMember = member
                            showPrivateChat = true
                        }) {
                            Image(systemName: "message.fill")
                                .foregroundColor(Color(hex: Constants.Colors.primary))
                        }
                    }
                }
            }
            .navigationTitle("群成员(\(members.count))")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .sheet(isPresented: $showPrivateChat) {
                if let member = selectedMember {
                    PrivateChatView(targetUser: member)
                }
            }
        }
    }
    
    private func roleText(_ role: Int) -> String {
        switch role {
        case 2:
            return "群主"
        case 1:
            return "管理员"
        default:
            return "成员"
        }
    }
}

// MARK: - 私聊视图
struct PrivateChatView: View {
    let targetUser: GroupMember
    @Environment(\.presentationMode) var presentationMode
    @State private var messageText = ""
    @State private var messages: [Message] = []
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 消息列表
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messages) { message in
                            MessageRowView(message: message, currentUserId: UserService.shared.currentUser?.id ?? 0)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                
                Divider()
                
                // 输入框
                HStack(spacing: 12) {
                    TextField("发送私聊消息...", text: $messageText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onSubmit {
                            sendPrivateMessage()
                        }
                    
                    Button(action: {
                        sendPrivateMessage()
                    }) {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(Color(hex: Constants.Colors.primary))
                            .cornerRadius(18)
                    }
                    .disabled(messageText.trimmed().isEmpty)
                }
                .padding()
            }
            .navigationTitle("私聊 - \(targetUser.user?.nickname ?? "")")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("关闭") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func sendPrivateMessage() {
        guard !messageText.trimmed().isEmpty else { return }
        guard let currentUserId = UserService.shared.currentUser?.id else { return }
        
        let text = messageText.trimmed()
        messageText = ""
        
        // 这里需要调用发送私聊消息的API
        // 暂时先添加到本地列表
        let message = Message(
            id: Int(Date().timeIntervalSince1970),
            recordId: 0,
            groupId: 0,
            userId: currentUserId,
            messageType: MessageType.privateChat.rawValue,
            contentType: MessageContentType.text.rawValue,
            message: text,
            fileSrc: nil,
            imgWidth: nil,
            imgHeight: nil,
            originalId: nil,
            toWho: nil,
            privateUserId: targetUser.userId,
            disableComment: 0,
            canDelete: 1,
            createTime: nil,
            createTimestamp: Int64(Date().timeIntervalSince1970),
            user: UserService.shared.currentUser,
            reply: nil,
            replyCount: nil
        )
        
        messages.append(message)
    }
}

// MARK: - 多图显示视图（九宫格）
struct MultiImageView: View {
    let fileSrc: String
    
    var imageUrls: [String] {
        fileSrc.components(separatedBy: ",").filter { !$0.isEmpty }
    }
    
    // 固定网格总宽度
    private let totalWidth: CGFloat = 200
    private let spacing: CGFloat = 4
    
    var body: some View {
        let urls = imageUrls
        let count = urls.count
        
        if count == 1 {
            // 单张图片 - 保持宽高比
            CachedImageView(url: urls[0], maxWidth: totalWidth, maxHeight: totalWidth, cornerRadius: 8, contentMode: .fit)
        } else if count == 2 || count == 4 {
            // 2张或4张图片 - 2列网格，固定大小
            let itemSize = (totalWidth - spacing) / 2
            LazyVGrid(columns: [
                GridItem(.fixed(itemSize), spacing: spacing),
                GridItem(.fixed(itemSize), spacing: spacing)
            ], spacing: spacing) {
                ForEach(urls.indices, id: \.self) { index in
                    CachedImageView(
                        url: urls[index],
                        maxWidth: itemSize,
                        maxHeight: itemSize,
                        cornerRadius: 4,
                        contentMode: .fill
                    )
                    .frame(width: itemSize, height: itemSize)
                    .clipped()
                }
            }
            .frame(width: totalWidth)
        } else {
            // 3张或5-9张图片 - 3列网格，固定大小
            let itemSize = (totalWidth - spacing * 2) / 3
            LazyVGrid(columns: [
                GridItem(.fixed(itemSize), spacing: spacing),
                GridItem(.fixed(itemSize), spacing: spacing),
                GridItem(.fixed(itemSize), spacing: spacing)
            ], spacing: spacing) {
                ForEach(urls.indices, id: \.self) { index in
                    CachedImageView(
                        url: urls[index],
                        maxWidth: itemSize,
                        maxHeight: itemSize,
                        cornerRadius: 4,
                        contentMode: .fill
                    )
                    .frame(width: itemSize, height: itemSize)
                    .clipped()
                }
            }
            .frame(width: totalWidth)
        }
    }
}

// MARK: - 缓存图片加载视图
struct CachedImageView: View {
    let url: String
    let maxWidth: CGFloat
    let maxHeight: CGFloat
    let cornerRadius: CGFloat
    let contentMode: ContentMode
    
    @State private var image: UIImage? = nil
    @State private var isLoading = false
    
    init(url: String, maxWidth: CGFloat = 200, maxHeight: CGFloat = 200, cornerRadius: CGFloat = 8, contentMode: ContentMode = .fit) {
        self.url = url
        self.maxWidth = maxWidth
        self.maxHeight = maxHeight
        self.cornerRadius = cornerRadius
        self.contentMode = contentMode
    }
    
    var body: some View {
        ZStack {
            if let loadedImage = image {
                Image(uiImage: loadedImage)
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
                    .frame(maxWidth: maxWidth, maxHeight: maxHeight)
                    .cornerRadius(cornerRadius)
            } else {
                ProgressView()
                    .frame(width: maxWidth, height: maxHeight)
            }
        }
        .onAppear(perform: loadImage)
    }
    
    private func loadImage() {
        guard !isLoading else { return }
        guard image == nil else { return }
        
        isLoading = true
        
        // 检查缓存
        if let cachedImage = ImageCache.shared.get(forKey: url) {
            self.image = cachedImage
            self.isLoading = false
            return
        }
        
        // 构建完整URL
        var fullUrl = url
        if !url.hasPrefix("http") {
            fullUrl = Constants.baseURL + url
        }
        
        guard let imageUrl = URL(string: fullUrl) else {
            isLoading = false
            return
        }
        
        URLSession.shared.dataTask(with: imageUrl) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                guard let data = data, let uiImage = UIImage(data: data) else {
                    return
                }
                
                // 缓存图片
                ImageCache.shared.set(uiImage, forKey: self.url)
                self.image = uiImage
            }
        }.resume()
    }
}

// MARK: - 图片缓存
class ImageCache {
    static let shared = ImageCache()
    private var cache = NSCache<NSString, UIImage>()
    
    private init() {
        cache.countLimit = 100 // 最多缓存100张图片
        cache.totalCostLimit = 50 * 1024 * 1024 // 最多50MB
    }
    
    func get(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func set(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}

// MARK: - @提醒选择器
struct MentionPickerView: View {
    let members: [GroupMember]
    let onSelect: (GroupMember) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List(members) { member in
                Button(action: {
                    onSelect(member)
                }) {
                    HStack {
                        Circle()
                            .fill(Color(hex: Constants.Colors.primary))
                            .frame(width: 40, height: 40)
                            .overlay(
                                Text(String(member.user?.nickname.prefix(1) ?? "?"))
                                    .foregroundColor(.white)
                            )
                        
                        VStack(alignment: .leading) {
                            Text(member.user?.nickname ?? "未知用户")
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Text(roleText(member.role))
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        Spacer()
                    }
                }
            }
            .navigationTitle("选择提醒的人")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func roleText(_ role: Int) -> String {
        switch role {
        case 2:
            return "群主"
        case 1:
            return "管理员"
        default:
            return "成员"
        }
    }
}

#Preview {
    ChatView(group: Group(
        id: 1,
        groupName: "测试群",
        groupType: 1,
        briefIntroduction: nil,
        groupRule: nil,
        groupRuleSetting: 1,
        creatorId: 1,
        avatar: "",
        isDel: 0,
        createTime: nil
    ))
}
