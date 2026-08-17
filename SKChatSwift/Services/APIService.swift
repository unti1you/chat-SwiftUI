import Foundation
import UIKit

class APIService {
    static let shared = APIService()
    
    private init() {}
    
    // MARK: - 通用请求方法
    func request<T: Codable>(
        url: String,
        method: String = "GET",
        parameters: [String: Any]? = nil,
        completion: @escaping (Result<T, Error>) -> Void
    ) {
        guard let url = URL(string: Constants.baseURL + url) else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let parameters = parameters {
            if method == "GET" {
                // GET请求将参数添加到URL
                var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
                components?.queryItems = parameters.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
                if let urlWithParams = components?.url {
                    request.url = urlWithParams
                }
            } else {
                // POST请求将参数添加到Body
                request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
            }
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "No data", code: -1)))
                }
                return
            }
            
            do {
                let response = try JSONDecoder().decode(APIResponse<T>.self, from: data)
                if response.code == 200 {
                    if let responseData = response.data {
                        DispatchQueue.main.async {
                            completion(.success(responseData))
                        }
                    } else {
                        DispatchQueue.main.async {
                            completion(.failure(NSError(domain: "No data in response", code: -1)))
                        }
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: response.message, code: response.code)))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
    
    // MARK: - 用户相关
    func login(username: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        let parameters: [String: Any] = [
            "username": username,
            "password": password
        ]
        request(url: Constants.API.login, method: "POST", parameters: parameters, completion: completion)
    }
    
    func register(username: String, password: String, nickname: String, completion: @escaping (Result<User, Error>) -> Void) {
        let parameters: [String: Any] = [
            "username": username,
            "password": password,
            "nickname": nickname
        ]
        request(url: Constants.API.register, method: "POST", parameters: parameters, completion: completion)
    }
    
    // MARK: - 群聊相关
    func getGroupList(userId: Int, completion: @escaping (Result<GroupListResponse, Error>) -> Void) {
        print("开始请求群聊列表，用户ID: \(userId)")
        let parameters: [String: Any] = ["user_id": userId]
        
        guard let url = URL(string: Constants.baseURL + Constants.API.groupList) else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = parameters.map { URLQueryItem(name: $0.key, value: "\($0.value)") }
        
        guard let finalURL = components?.url else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        print("请求URL: \(finalURL.absoluteString)")
        
        var request = URLRequest(url: finalURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 30
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("群聊列表请求失败: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data = data else {
                print("群聊列表响应无数据")
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "No data", code: -1)))
                }
                return
            }
            
            if let responseString = String(data: data, encoding: .utf8) {
                print("群聊列表响应: \(responseString)")
            }
            
            do {
                let response = try JSONDecoder().decode(APIResponse<GroupListResponse>.self, from: data)
                if response.code == 200 {
                    if let responseData = response.data {
                        print("群聊列表解析成功，共 \(responseData.items.count) 个群")
                        DispatchQueue.main.async {
                            completion(.success(responseData))
                        }
                    } else {
                        print("群聊列表响应数据为空")
                        DispatchQueue.main.async {
                            completion(.failure(NSError(domain: "No data in response", code: -1)))
                        }
                    }
                } else {
                    print("群聊列表响应错误: \(response.message)")
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: response.message, code: response.code)))
                    }
                }
            } catch {
                print("群聊列表解析失败: \(error)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
    
    func createGroup(groupName: String, briefIntroduction: String, groupRule: String, groupRuleSetting: Int, userId: Int, completion: @escaping (Result<Group, Error>) -> Void) {
        let parameters: [String: Any] = [
            "group_name": groupName,
            "brief_introduction": briefIntroduction,
            "group_rule": groupRule,
            "group_rule_setting": groupRuleSetting,
            "user_id": userId
        ]
        request(url: Constants.API.createGroup, method: "POST", parameters: parameters, completion: completion)
    }
    
    func deleteGroup(groupId: Int, userId: Int, completion: @escaping (Result<EmptyData, Error>) -> Void) {
        let parameters: [String: Any] = [
            "group_id": groupId,
            "user_id": userId
        ]
        request(url: Constants.API.deleteGroup, method: "POST", parameters: parameters, completion: completion)
    }
    
    func getGroupMembers(groupId: Int, completion: @escaping (Result<[GroupMember], Error>) -> Void) {
        let parameters: [String: Any] = ["group_id": groupId]
        request(url: Constants.API.groupMembers, method: "GET", parameters: parameters, completion: completion)
    }
    
    // MARK: - 消息相关
    func sendMessage(groupId: Int, userId: Int, message: String, contentType: Int, messageType: Int = 1, fileSrc: String? = nil, toWho: String? = nil, privateUserId: Int? = nil, completion: @escaping (Result<Message, Error>) -> Void) {
        var parameters: [String: Any] = [
            "group_id": groupId,
            "user_id": userId,
            "message": message,
            "content_type": contentType,
            "message_type": messageType
        ]
        
        if let fileSrc = fileSrc {
            parameters["file_src"] = fileSrc
        }
        if let toWho = toWho {
            parameters["to_who"] = toWho
        }
        if let privateUserId = privateUserId {
            parameters["private_user_id"] = privateUserId
        }
        
        request(url: Constants.API.sendMessage, method: "POST", parameters: parameters, completion: completion)
    }
    
    func getMessageHistory(groupId: Int, userId: Int, lastTime: String? = nil, pageSize: Int = 50, completion: @escaping (Result<MessageHistoryResponse, Error>) -> Void) {
        var parameters: [String: Any] = [
            "group_id": groupId,
            "user_id": userId,
            "page_size": pageSize
        ]
        
        if let lastTime = lastTime {
            parameters["last_time"] = lastTime
        }
        
        request(url: Constants.API.messageHistory, method: "GET", parameters: parameters, completion: completion)
    }
    
    func deleteMessage(recordId: Int, userId: Int, completion: @escaping (Result<EmptyData, Error>) -> Void) {
        let parameters: [String: Any] = [
            "record_id": recordId,
            "user_id": userId
        ]
        request(url: Constants.API.deleteMessage, method: "POST", parameters: parameters, completion: completion)
    }
    
    func markMessageRead(groupId: Int, userId: Int, completion: @escaping (Result<EmptyData, Error>) -> Void) {
        let parameters: [String: Any] = [
            "group_id": groupId,
            "user_id": userId
        ]
        
        guard let url = URL(string: Constants.baseURL + Constants.API.markRead) else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            // 标记已读可能返回空数据，只要状态码是200就认为成功
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                DispatchQueue.main.async {
                    completion(.success(EmptyData()))
                }
            } else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "Request failed", code: -1)))
                }
            }
        }.resume()
    }
    
    // MARK: - 文件上传
    func uploadImage(_ image: UIImage, completion: @escaping (Result<String, Error>) -> Void) {
        // 压缩图片
        let compressedImage = compressImage(image, maxSize: 1024 * 1024) // 最大1MB
        
        guard let imageData = compressedImage.jpegData(compressionQuality: 0.7) else {
            completion(.failure(NSError(domain: "Failed to convert image", code: -1)))
            return
        }
        
        let fileName = "image_\(Int(Date().timeIntervalSince1970))_\(UUID().uuidString.prefix(8)).jpg"
        uploadFile(data: imageData, fileName: fileName, mimeType: "image/jpeg", completion: completion)
    }
    
    // 压缩图片
    private func compressImage(_ image: UIImage, maxSize: Int) -> UIImage {
        var compression: CGFloat = 0.9
        var imageData = image.jpegData(compressionQuality: compression)
        
        while let data = imageData, data.count > maxSize && compression > 0.1 {
            compression -= 0.1
            imageData = image.jpegData(compressionQuality: compression)
        }
        
        if let data = imageData, let compressedImage = UIImage(data: data) {
            return compressedImage
        }
        
        return image
    }
    
    func uploadFile(_ fileURL: URL, completion: @escaping (Result<String, Error>) -> Void) {
        do {
            let fileData = try Data(contentsOf: fileURL)
            let fileName = fileURL.lastPathComponent
            let mimeType = mimeTypeForPathExtension(fileURL.pathExtension)
            
            uploadFile(data: fileData, fileName: fileName, mimeType: mimeType, completion: completion)
        } catch {
            completion(.failure(error))
        }
    }
    
    private func uploadFile(data: Data, fileName: String, mimeType: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: Constants.baseURL + Constants.API.uploadFile) else {
            completion(.failure(NSError(domain: "Invalid URL", code: -1)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        var body = Data()
        
        // 添加文件数据
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(data)
        body.append("\r\n".data(using: .utf8)!)
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        request.httpBody = body
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "No data", code: -1)))
                }
                return
            }
            
            do {
                let response = try JSONDecoder().decode(APIResponse<UploadResponse>.self, from: data)
                if response.code == 200, let fileUrl = response.data?.fileUrl {
                    DispatchQueue.main.async {
                        completion(.success(fileUrl))
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(.failure(NSError(domain: response.message, code: response.code)))
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
    
    private func mimeTypeForPathExtension(_ pathExtension: String) -> String {
        switch pathExtension.lowercased() {
        case "jpg", "jpeg":
            return "image/jpeg"
        case "png":
            return "image/png"
        case "gif":
            return "image/gif"
        case "pdf":
            return "application/pdf"
        case "doc", "docx":
            return "application/msword"
        case "xls", "xlsx":
            return "application/vnd.ms-excel"
        case "zip":
            return "application/zip"
        default:
            return "application/octet-stream"
        }
    }
}
