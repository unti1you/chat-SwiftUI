import SwiftUI

struct ProfileView: View {
    @StateObject private var userService = UserService.shared
    @State private var showLogoutAlert = false
    
    var body: some View {
        NavigationView {
            List {
                // 用户信息
                Section {
                    HStack(spacing: 15) {
                        Circle()
                            .fill(Color(hex: Constants.Colors.primary))
                            .frame(width: 60, height: 60)
                            .overlay(
                                Text(String(userService.currentUser?.nickname.prefix(1) ?? "?"))
                                    .font(.title)
                                    .foregroundColor(.white)
                            )
                        
                        VStack(alignment: .leading, spacing: 5) {
                            Text(userService.currentUser?.nickname ?? "未登录")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text("@\(userService.currentUser?.username ?? "")")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.vertical, 10)
                }
                
                // 功能列表
                Section {
                    NavigationLink(destination: Text("个人资料")) {
                        Label("个人资料", systemImage: "person.fill")
                    }
                    
                    NavigationLink(destination: Text("设置")) {
                        Label("设置", systemImage: "gear")
                    }
                    
                    NavigationLink(destination: Text("关于")) {
                        Label("关于", systemImage: "info.circle")
                    }
                }
                
                // 退出登录
                Section {
                    Button(action: {
                        showLogoutAlert = true
                    }) {
                        HStack {
                            Spacer()
                            Text("退出登录")
                                .foregroundColor(.red)
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("我的")
            .alert("退出登录", isPresented: $showLogoutAlert) {
                Button("取消", role: .cancel) {}
                Button("退出", role: .destructive) {
                    userService.logout()
                }
            } message: {
                Text("确定要退出登录吗？")
            }
        }
    }
}

#Preview {
    ProfileView()
}
