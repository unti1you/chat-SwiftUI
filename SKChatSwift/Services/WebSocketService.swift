import Foundation

class WebSocketService: ObservableObject {
    static let shared = WebSocketService()
    
    @Published var isConnected = false
    @Published var receivedMessage: Message?
    
    private var webSocketTask: URLSessionWebSocketTask?
    private var urlSession: URLSession?
    private var groupId: Int?
    private var userId: Int?
    private var pingTimer: Timer?
    private var isHandshakeComplete = false
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 300
        urlSession = URLSession(configuration: config)
    }
    
    // MARK: - 连接WebSocket
    func connect(groupId: Int, userId: Int) {
        // 如果已经连接，先断开
        if isConnected {
            disconnect()
        }
        
        self.groupId = groupId
        self.userId = userId
        self.isHandshakeComplete = false
        
        guard let url = URL(string: "\(Constants.wsURL)/socket.io/?EIO=4&transport=websocket") else {
            print("Invalid WebSocket URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        
        webSocketTask = urlSession?.webSocketTask(with: request)
        webSocketTask?.resume()
        
        isConnected = true
        print("WebSocket connecting...")
        
        // 开始接收消息
        receiveMessage()
    }
    
    // MARK: - 断开连接
    func disconnect() {
        guard isConnected else { return }
        
        stopPingTimer()
        leaveGroup()
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
        isConnected = false
        isHandshakeComplete = false
        print("WebSocket disconnected")
    }
    
    // MARK: - 启动心跳定时器
    private func startPingTimer() {
        stopPingTimer()
        
        // Socket.IO ping interval 是 25 秒
        pingTimer = Timer.scheduledTimer(withTimeInterval: 25.0, repeats: true) { [weak self] _ in
            self?.sendPing()
        }
    }
    
    // MARK: - 停止心跳定时器
    private func stopPingTimer() {
        pingTimer?.invalidate()
        pingTimer = nil
    }
    
    // MARK: - 发送 ping
    private func sendPing() {
        // Engine.IO ping 消息
        webSocketTask?.send(.string("2")) { error in
            if let error = error {
                print("WebSocket ping error: \(error)")
            } else {
                print("WebSocket ping sent")
            }
        }
    }
    
    // MARK: - 重连
    private func reconnect() {
        guard let groupId = groupId, let userId = userId else { return }
        
        print("WebSocket reconnecting...")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            self?.connect(groupId: groupId, userId: userId)
        }
    }
    
    // MARK: - 加入群组
    private func joinGroup() {
        guard let groupId = groupId, let userId = userId else { return }
        
        let message: [String: Any] = [
            "type": "join",
            "data": [
                "group_id": groupId,
                "user_id": userId
            ]
        ]
        
        sendMessage(message)
    }
    
    // MARK: - 离开群组
    private func leaveGroup() {
        guard let groupId = groupId, let userId = userId else { return }
        
        let message: [String: Any] = [
            "type": "leave",
            "data": [
                "group_id": groupId,
                "user_id": userId
            ]
        ]
        
        sendMessage(message)
    }
    
    // MARK: - 发送消息（Socket.IO 格式）
    private func sendMessage(_ message: [String: Any]) {
        guard let type = message["type"] as? String,
              let data = message["data"] as? [String: Any] else {
            return
        }
        
        // Socket.IO 消息格式: 42["event_name",{data}]
        let socketIOMessage: [Any] = [type, data]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: socketIOMessage),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return
        }
        
        let messageString = "42\(jsonString)"
        
        webSocketTask?.send(.string(messageString)) { error in
            if let error = error {
                print("WebSocket send error: \(error)")
            }
        }
    }
    
    // MARK: - 接收消息
    private func receiveMessage() {
        webSocketTask?.receive { [weak self] result in
            switch result {
            case .success(let message):
                switch message {
                case .string(let text):
                    self?.handleMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        self?.handleMessage(text)
                    }
                @unknown default:
                    break
                }
                
                // 继续接收下一条消息
                self?.receiveMessage()
                
            case .failure(let error):
                print("WebSocket receive error: \(error)")
                self?.isConnected = false
                
                // 尝试重连
                self?.reconnect()
            }
        }
    }
    
    // MARK: - 处理接收到的消息
    private func handleMessage(_ text: String) {
        // Engine.IO 消息类型:
        // 0 = open (握手)
        // 1 = close
        // 2 = ping
        // 3 = pong
        // 4 = message
        
        if text.hasPrefix("0") {
            // Engine.IO 握手响应
            print("Engine.IO handshake: \(text)")
            
            // 发送 Socket.IO 连接请求 (40)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.sendSocketIOConnect()
            }
            return
        }
        
        if text == "2" {
            // Engine.IO ping，回复 pong
            sendPong()
            return
        }
        
        if text == "3" {
            // Engine.IO pong
            print("Received pong")
            return
        }
        
        if text.hasPrefix("40") {
            // Socket.IO 连接确认
            print("Socket.IO connection established")
            isHandshakeComplete = true
            
            // 启动心跳
            startPingTimer()
            
            // 加入群组
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.joinGroup()
            }
            return
        }
        
        // Socket.IO 消息格式: 42["event_name",{data}]
        if text.hasPrefix("42") {
            print("收到Socket.IO消息: \(text)")
            
            let jsonStart = text.index(text.startIndex, offsetBy: 2)
            let jsonString = String(text[jsonStart...])
            
            guard let data = jsonString.data(using: .utf8) else { 
                print("无法转换为Data")
                return 
            }
            
            do {
                if let jsonArray = try JSONSerialization.jsonObject(with: data) as? [Any],
                   jsonArray.count >= 2,
                   let eventName = jsonArray[0] as? String {
                    
                    print("事件名称: \(eventName)")
                    
                    switch eventName {
                    case "new_message":
                        if let eventData = jsonArray[1] as? [String: Any] {
                            print("收到新消息数据: \(eventData)")
                            let messageData = try JSONSerialization.data(withJSONObject: eventData)
                            let message = try JSONDecoder().decode(Message.self, from: messageData)
                            print("解析消息成功: \(message.message ?? "")")
                            DispatchQueue.main.async {
                                self.receivedMessage = message
                                print("已触发receivedMessage")
                            }
                        } else {
                            print("无法解析消息数据")
                        }
                    case "connected":
                        print("Socket.IO connected")
                    case "joined":
                        print("Joined group successfully")
                    default:
                        print("Received event: \(eventName)")
                    }
                } else {
                    print("无法解析JSON数组")
                }
            } catch {
                print("Failed to parse Socket.IO message: \(error)")
            }
        }
    }
    
    // MARK: - 发送 Socket.IO 连接请求
    private func sendSocketIOConnect() {
        webSocketTask?.send(.string("40")) { error in
            if let error = error {
                print("Failed to send Socket.IO connect: \(error)")
            } else {
                print("Sent Socket.IO connect request")
            }
        }
    }
    
    // MARK: - 发送 pong
    private func sendPong() {
        webSocketTask?.send(.string("3")) { error in
            if let error = error {
                print("Failed to send pong: \(error)")
            }
        }
    }
    
    // MARK: - 发送聊天消息
    func sendChatMessage(_ message: Message) {
        guard let groupId = groupId, let userId = userId else { return }
        
        let messageDict: [String: Any] = [
            "type": "send_message",
            "data": [
                "group_id": groupId,
                "user_id": userId,
                "message": message.message,
                "content_type": message.contentType
            ]
        ]
        
        sendMessage(messageDict)
    }
}
