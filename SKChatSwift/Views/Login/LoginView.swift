import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = LoginViewModel()
    @State private var isRegisterMode = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Logo
                Image(systemName: "message.circle.fill")
                    .resizable()
                    .frame(width: 100, height: 100)
                    .foregroundColor(Color(hex: Constants.Colors.primary))
                    .padding(.top, 60)
                
                Text(isRegisterMode ? "注册账号" : "登录")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Spacer()
                
                // 输入框
                VStack(spacing: 15) {
                    TextField("用户名", text: $viewModel.username)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    
                    SecureField("密码", text: $viewModel.password)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding(.horizontal, 30)
                
                // 登录/注册按钮
                Button(action: {
                    if isRegisterMode {
                        viewModel.register { success in
                            if success {
                                print("注册成功")
                            }
                        }
                    } else {
                        viewModel.login { success in
                            if success {
                                print("登录成功")
                            }
                        }
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text(isRegisterMode ? "注册" : "登录")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color(hex: Constants.Colors.primary))
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(.horizontal, 30)
                .disabled(viewModel.isLoading)
                
                // 切换模式按钮
                Button(action: {
                    isRegisterMode.toggle()
                }) {
                    Text(isRegisterMode ? "已有账号？去登录" : "没有账号？去注册")
                        .foregroundColor(Color(hex: Constants.Colors.primary))
                }
                .padding(.top, 10)
                
                Spacer()
                
                // 测试账号提示
                VStack(alignment: .leading, spacing: 5) {
                    Text("测试账号：")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("admin / 123456")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text("user1 / 123456")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
            .alert("错误", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "未知错误")
            }
        }
    }
}

#Preview {
    LoginView()
}
