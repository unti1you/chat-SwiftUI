import SwiftUI

struct MainTabView: View {
    @StateObject private var groupListViewModel = GroupListViewModel()
    
    var body: some View {
        TabView {
            GroupListView()
                .environmentObject(groupListViewModel)
                .tabItem {
                    Label("群聊", systemImage: "message.fill")
                }
                .badge(groupListViewModel.totalUnreadCount)
            
            ProfileView()
                .tabItem {
                    Label("我的", systemImage: "person.fill")
                }
        }
        .onAppear {
            groupListViewModel.loadGroups()
        }
    }
}

#Preview {
    MainTabView()
}
