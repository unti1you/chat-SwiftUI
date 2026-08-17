import Foundation

struct Constants {
    // MARK: - API配置
    static let baseURL = "http://localhost:5001"
    static let wsURL = "ws://localhost:5001"
    
    // MARK: - API路径
    struct API {
        // 用户
        static let login = "/api/user/login"
        static let register = "/api/user/register"
        static let userInfo = "/api/user/info"
        static let updateUser = "/api/user/update"
        
        // 群聊
        static let createGroup = "/api/group/create"
        static let deleteGroup = "/api/group/delete"
        static let groupList = "/api/group/list"
        static let groupMembers = "/api/group/members"
        static let groupInfo = "/api/group/info"
        static let addMember = "/api/group/add_member"
        static let removeMember = "/api/group/remove_member"
        
        // 消息
        static let sendMessage = "/api/message/send"
        static let messageHistory = "/api/message/history"
        static let deleteMessage = "/api/message/delete"
        static let markRead = "/api/message/read"
        static let replyMessage = "/api/message/reply"
        static let disableComment = "/api/message/disable_comment"
        static let unreadCount = "/api/message/unread_count"
        
        // 上传
        static let uploadImage = "/api/upload/image"
        static let uploadFile = "/api/upload/file"
        static let uploadAvatar = "/api/upload/avatar"
    }
    
    // MARK: - UserDefaults Keys
    struct UserDefaults {
        static let currentUser = "current_user"
        static let isLoggedIn = "is_logged_in"
    }
    
    // MARK: - 颜色
    struct Colors {
        static let primary = "#007AFF"
        static let background = "#F5F5F5"
        static let chatBubbleMe = "#007AFF"
        static let chatBubbleOther = "#E9E9EB"
        static let textPrimary = "#000000"
        static let textSecondary = "#8E8E93"
    }
    
    // MARK: - 尺寸
    struct Sizes {
        static let avatarSize: CGFloat = 40
        static let messageBubbleCornerRadius: CGFloat = 16
        static let chatInputHeight: CGFloat = 50
    }
}
