import SwiftUI

struct CreateGroupView: View {
    @Binding var isPresented: Bool
    @StateObject private var viewModel = CreateGroupViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("群信息")) {
                    TextField("群名称", text: $viewModel.groupName)
                    
                    TextField("群简介（可选）", text: $viewModel.briefIntroduction)
                }
                
                Section(header: Text("群规则")) {
                    Toggle("开启群规则", isOn: $viewModel.isAgree)
                    
                    if viewModel.isAgree {
                        TextEditor(text: $viewModel.groupRule)
                            .frame(height: 200)
                    }
                }
                
                Section {
                    Button(action: {
                        viewModel.createGroup { success in
                            if success {
                                isPresented = false
                            }
                        }
                    }) {
                        if viewModel.isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                Spacer()
                            }
                        } else {
                            HStack {
                                Spacer()
                                Text("创建")
                                    .fontWeight(.semibold)
                                Spacer()
                            }
                        }
                    }
                    .disabled(viewModel.isLoading)
                }
            }
            .navigationTitle("创建群聊")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        isPresented = false
                    }
                }
            }
            .alert("错误", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "未知错误")
            }
        }
    }
}

#Preview {
    CreateGroupView(isPresented: .constant(true))
}
