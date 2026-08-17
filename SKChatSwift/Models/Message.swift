import Foundation

// MARK: - 消息模型
struct Message: Codable, Identifiable {
    let id: Int
    let recordId: Int
    let groupId: Int
    let userId: Int
    let messageType: Int // 1-普通消息 8-@消息 10-私聊 12-评论
    let contentType: Int // 1-文本 2-图片 3-文件 4-视频
    let message: String
    let fileSrc: String?
    let imgWidth: Int?
    let imgHeight: Int?
    let originalId: Int?
    let toWho: String?
    let privateUserId: Int?
    let disableComment: Int
    let canDelete: Int
    let createTime: String?
    let createTimestamp: Int64?
    let user: User?
    
    // 扩展字段
    var reply: [MessageReply]?
    var replyCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case recordId = "record_id"
        case groupId = "group_id"
        case userId = "user_id"
        case messageType = "message_type"
        case contentType = "content_type"
        case message
        case fileSrc = "file_src"
        case imgWidth = "img_width"
        case imgHeight = "img_height"
        case originalId = "original_id"
        case toWho = "to_who"
        case privateUserId = "private_user_id"
        case disableComment = "disable_comment"
        case canDelete = "can_delete"
        case createTime = "create_time"
        case createTimestamp = "create_timestamp"
        case user
        case reply
        case replyCount = "reply_count"
    }
}

// MARK: - 消息回复模型
struct MessageReply: Codable, Identifiable {
    let id: Int
    let messageId: Int
    let userId: Int
    let message: String
    let fileUrl: String?
    let createTime: String?
    let user: User?
    
    enum CodingKeys: String, CodingKey {
        case id
        case messageId = "message_id"
        case userId = "user_id"
        case message
        case fileUrl = "file_url"
        case createTime = "create_time"
        case user
    }
}

// MARK: - 发送消息请求
struct SendMessageRequest: Codable {
    let groupId: Int
    let userId: Int
    let message: String
    let contentType: Int
    let fileSrc: String?
    let imgWidth: Int?
    let imgHeight: Int?
    let toWho: String?
    let privateUserId: Int?
    let originalId: Int?
    
    enum CodingKeys: String, CodingKey {
        case groupId = "group_id"
        case userId = "user_id"
        case message
        case contentType = "content_type"
        case fileSrc = "file_src"
        case imgWidth = "img_width"
        case imgHeight = "img_height"
        case toWho = "to_who"
        case privateUserId = "private_user_id"
        case originalId = "original_id"
    }
}

// MARK: - 消息历史响应
struct MessageHistoryResponse: Codable {
    let item: [Message]
    let lastTime: String
    let nextTime: String
    let isDel: Int
    let isRemove: Int
    
    enum CodingKeys: String, CodingKey {
        case item
        case lastTime = "last_time"
        case nextTime = "next_time"
        case isDel = "is_del"
        case isRemove = "is_remove"
    }
}

// MARK: - 消息类型枚举
enum MessageContentType: Int {
    case text = 1
    case image = 2
    case file = 3
    case video = 4
}

// MARK: - 消息类型枚举
enum MessageType: Int {
    case normal = 1
    case system = 2
    case mention = 8  // @提醒
    case privateChat = 10
    case comment = 12
}
