import Foundation

// MARK: - 用户模型
struct User: Codable, Identifiable {
    let id: Int
    let username: String
    let nickname: String
    let avatar: String
    let phone: String?
    let email: String?
    let isRealName: Int
    let createTime: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case username
        case nickname
        case avatar
        case phone
        case email
        case isRealName = "is_real_name"
        case createTime = "create_time"
    }
}

// MARK: - 登录请求
struct LoginRequest: Codable {
    let username: String
    let password: String
}

// MARK: - 注册请求
struct RegisterRequest: Codable {
    let username: String
    let password: String
    let nickname: String
    let phone: String?
    let email: String?
}
