import SwiftUI

enum AppTab: Hashable { case friends, topics, review, my }

struct RootView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.tab) {
            HomeView()
                .tabItem { Label(L("친구들"), systemImage: "bubble.left.and.bubble.right.fill") }
                .tag(AppTab.friends)
            TopicsView()
                .tabItem { Label(L("대화 주제"), systemImage: "list.bullet") }
                .tag(AppTab.topics)
            ReviewView()
                .tabItem { Label(L("리뷰/학습"), systemImage: "book.fill") }
                .tag(AppTab.review)
            SettingsView(isSheet: false)
                .tabItem { Label(L("마이페이지"), systemImage: "person.fill") }
                .tag(AppTab.my)
        }
        .alert(L("저장 공간 오류"), isPresented: $store.storageError) {
            Button(L("확인"), role: .cancel) {}
        } message: {
            Text(L("대화를 저장하거나 불러오지 못했어요. 기기 저장 공간을 확인하고 백업 파일을 내보내 주세요."))
        }
        .sheet(isPresented: $store.showPaywall) { PaywallView() }
        .onAppear {
            store.addPresetsIfNeeded()
            store.refreshGreetings()
        }
        .onChange(of: AppLanguage.current) { store.refreshGreetings() }
    }
}
