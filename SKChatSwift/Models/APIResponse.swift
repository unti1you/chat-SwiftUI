import Foundation

// MARK: - API响应模型
struct APIResponse<T: Codable>: Codable {
    let code: Int
    let message: String
    let data: T?
}

// MARK: - 空数据响应
struct EmptyData: Codable {}

// MARK: - 上传响应
struct UploadResponse: Codable {
    let filePath: String
    let fileUrl: String
    let fileName: String?
    
    enum CodingKeys: String, CodingKey {
        case filePath = "file_path"
        case fileUrl = "file_url"
        case fileName = "file_name"
    }
}
