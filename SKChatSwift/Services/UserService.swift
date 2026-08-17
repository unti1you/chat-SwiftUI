import Foundation

class UserService: ObservableObject {
    static let shared = UserService()
    
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    
    private init() {
        loadUser()
    }
    
    // MARK: - 加载用户
    private func loadUser() {
        if let user = UserDefaults.standard.getCodable(User.self, forKey: Constants.UserDefaults.currentUser) {
            self.currentUser = user
            self.isLoggedIn = true
        }
    }
    
    // MARK: - 保存用户
    func saveUser(_ user: User) {
        self.currentUser = user
        self.isLoggedIn = true
        UserDefaults.standard.setCodable(user, forKey: Constants.UserDefaults.currentUser)
        UserDefaults.standard.set(true, forKey: Constants.UserDefaults.isLoggedIn)
    }
    
    // MARK: - 登出
    func logout() {
        self.currentUser = nil
        self.isLoggedIn = false
        UserDefaults.standard.removeObject(forKey: Constants.UserDefaults.currentUser)
        UserDefaults.standard.set(false, forKey: Constants.UserDefaults.isLoggedIn)
    }
    
    // MARK: - 登录
    func login(username: String, password: String, completion: @escaping (Result<User, Error>) -> Void) {
        APIService.shared.login(username: username, password: password) { [weak self] result in
            switch result {
            case .success(let user):
                self?.saveUser(user)
                completion(.success(user))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // MARK: - 注册
    func register(username: String, password: String, nickname: String, completion: @escaping (Result<User, Error>) -> Void) {
        APIService.shared.register(username: username, password: password, nickname: nickname) { [weak self] result in
            switch result {
            case .success(let user):
                self?.saveUser(user)
                completion(.success(user))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
