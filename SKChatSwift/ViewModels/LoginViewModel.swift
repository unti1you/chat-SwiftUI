import Foundation
import SwiftUI

class LoginViewModel: ObservableObject {
    @Published var username = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    private let userService = UserService.shared
    
    func login(completion: @escaping (Bool) -> Void) {
        guard !username.isEmpty, !password.isEmpty else {
            errorMessage = "请输入用户名和密码"
            showError = true
            completion(false)
            return
        }
        
        isLoading = true
        
        userService.login(username: username, password: password) { [weak self] result in
            self?.isLoading = false
            
            switch result {
            case .success:
                completion(true)
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
                completion(false)
            }
        }
    }
    
    func register(completion: @escaping (Bool) -> Void) {
        guard !username.isEmpty, !password.isEmpty else {
            errorMessage = "请输入用户名和密码"
            showError = true
            completion(false)
            return
        }
        
        isLoading = true
        
        userService.register(username: username, password: password, nickname: username) { [weak self] result in
            self?.isLoading = false
            
            switch result {
            case .success:
                completion(true)
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
                self?.showError = true
                completion(false)
            }
        }
    }
}
