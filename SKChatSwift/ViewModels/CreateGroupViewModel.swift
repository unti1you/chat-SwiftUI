import Foundation
import SwiftUI

class CreateGroupViewModel: ObservableObject {
    @Published var groupName = ""
    @Published var briefIntroduction = ""
    @Published var groupRule = "1.尊重法律：遵守国家法律法规，不发布违法信息。\n2.维护秩序：保持群内讨论积极健康，避免敏感和不当话题。\n3.保护隐私：不泄露公司或个人敏感信息。\n4.文明交流：使用礼貌用语，尊重他人，避免冲突。\n5.遵守纪律：群管理员有权管理群聊，违规者将受到警告或移除。"
    @Published var isAgree = true
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    private let apiService = APIService.shared
    private let userService = UserService.shared
    
    func createGroup(completion: @escaping (Bool) -> Void) {
        guard !groupName.trimmed().isEmpty else {
            errorMessage = "请填写群名"
            showError = true
            completion(false)
            return
        }
        
        if isAgree && groupRule.trimmed().isEmpty {
            errorMessage = "请填写群规则"
            showError = true
            completion(false)
            return
        }
        
        guard let userId = userService.currentUser?.id else {
            errorMessage = "用户未登录"
            showError = true
            completion(false)
            return
        }
        
        isLoading = true
        
        apiService.createGroup(
            groupName: groupName.trimmed(),
            briefIntroduction: briefIntroduction.trimmed(),
            groupRule: groupRule.trimmed(),
            groupRuleSetting: isAgree ? 1 : 0,
            userId: userId
        ) { [weak self] result in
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
