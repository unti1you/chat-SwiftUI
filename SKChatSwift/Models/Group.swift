import Foundation

// MARK: - 群聊模型
struct Group: Codable, Identifiable {
    let id: Int
    let groupName: String
    let groupType: Int
    let briefIntroduction: String?
    let groupRule: String?
    let groupRuleSetting: Int
    let creatorId: Int
    let avatar: String
    let isDel: Int
    let createTime: String?
    
    // 扩展字段
    var latestMessage: String?
    var latestMessageTime: String?
    var latestMessageTimestamp: Int64?
    var unreadCount: Int?
    var memberCount: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupName = "group_name"
        case groupType = "group_type"
        case briefIntroduction = "brief_introduction"
        case groupRule = "group_rule"
        case groupRuleSetting = "group_rule_setting"
        case creatorId = "creator_id"
        case avatar
        case isDel = "is_del"
        case createTime = "create_time"
        case latestMessage = "latest_message"
        case latestMessageTime = "latest_message_time"
        case latestMessageTimestamp = "latest_message_timestamp"
        case unreadCount = "unread_count"
        case memberCount = "member_count"
    }
}

// MARK: - 群成员模型
struct GroupMember: Codable, Identifiable {
    let id: Int
    let groupId: Int
    let userId: Int
    let role: Int // 0-普通成员 1-管理员 2-群主
    let isRemove: Int
    let joinTime: String?
    let user: User?
    
    enum CodingKeys: String, CodingKey {
        case id
        case groupId = "group_id"
        case userId = "user_id"
        case role
        case isRemove = "is_remove"
        case joinTime = "join_time"
        case user
    }
}

// MARK: - 创建群聊请求
struct CreateGroupRequest: Codable {
    let groupName: String
    let briefIntroduction: String
    let groupRule: String
    let groupRuleSetting: Int
    let userId: Int
    
    enum CodingKeys: String, CodingKey {
        case groupName = "group_name"
        case briefIntroduction = "brief_introduction"
        case groupRule = "group_rule"
        case groupRuleSetting = "group_rule_setting"
        case userId = "user_id"
    }
}

// MARK: - 群聊列表响应
struct GroupListResponse: Codable {
    let items: [Group]
    let totalRecord: Int
    let totalUnreadCount: Int
    
    enum CodingKeys: String, CodingKey {
        case items
        case totalRecord = "total_record"
        case totalUnreadCount = "total_unread_count"
    }
}
