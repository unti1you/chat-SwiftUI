import SwiftUI

@main
struct SKChatSwiftApp: App {
    @StateObject private var userService = UserService.shared
    
    var body: some Scene {
        WindowGroup {
            if userService.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
    }
}
