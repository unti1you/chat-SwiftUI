import SwiftUI

struct GroupListView: View {
    @EnvironmentObject var viewModel: GroupListViewModel
    @State private var showCreateGroup = false
    
    var body: some View {
        NavigationView {
            ZStack {
                if viewModel.isLoading {
                    ProgressView("加载中...")
                } else if viewModel.groups.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "message.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.gray)
                        Text("暂无群聊")
                            .font(.title2)
                            .foregroundColor(.gray)
                    }
                } else {
                    List {
                        ForEach(viewModel.groups) { group in
                            NavigationLink(destination: ChatView(group: group)) {
                                GroupRowView(group: group)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    viewModel.deleteGroup(group)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .refreshable {
                        viewModel.loadGroups()
                    }
                }
            }
            .navigationTitle("群聊")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showCreateGroup = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showCreateGroup) {
                CreateGroupView(isPresented: $showCreateGroup)
            }
            .alert("错误", isPresented: $viewModel.showError) {
                Button("确定", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "未知错误")
            }
            .onAppear {
                // 连接WebSocket以接收实时消息
                connectWebSocket()
            }
        }
    }
    
    // MARK: - 连接WebSocket
    private func connectWebSocket() {
        guard let userId = UserService.shared.currentUser?.id else { return }
        // 使用groupId=0表示监听所有群组的消息
        WebSocketService.shared.connect(groupId: 0, userId: userId)
    }
}

struct GroupRowView: View {
    let group: Group
    
    var body: some View {
        HStack(spacing: 12) {
            // 群头像
            Circle()
                .fill(Color(hex: Constants.Colors.primary))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(group.groupName.prefix(1)))
                        .font(.title2)
                        .foregroundColor(.white)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(group.groupName)
                        .font(.headline)
                    
                    Spacer()
                    
                    if let time = group.latestMessageTime {
                        Text(formatTime(time))
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                HStack {
                    Text(group.latestMessage ?? "暂无消息")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if let unreadCount = group.unreadCount, unreadCount > 0 {
                        Text("\(unreadCount > 99 ? "99+" : "\(unreadCount)")")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.red)
                            .cornerRadius(10)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private func formatTime(_ timeString: String) -> String {
        // 简化时间显示
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        if let date = formatter.date(from: timeString) {
            let calendar = Calendar.current
            if calendar.isDateInToday(date) {
                formatter.dateFormat = "HH:mm"
            } else if calendar.isDateInYesterday(date) {
                return "昨天"
            } else {
                formatter.dateFormat = "MM-dd"
            }
            return formatter.string(from: date)
        }
        
        return timeString
    }
}

#Preview {
    GroupListView()
        .environmentObject(GroupListViewModel())
}
