import SwiftUI

struct HomeView: View {
    @Environment(AppStore.self) private var store
    @State private var model = HomeViewModel()

    private var path: Binding<[String]> {
        Binding(get: { store.selection.map { [$0] } ?? [] }, set: { store.selection = $0.last })
    }

    var body: some View {
        NavigationStack(path: path) {
            let companions = model.visible(store.personas)
            List {
                Text(L("AI 친구들과 대화하며 표현을 익혀 보세요"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .cardRow()
                    .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 6, trailing: 16))
                if let featured = model.featured(store.personas) {
                    FeaturedBanner(persona: featured) { store.open(featured.id) }.cardRow()
                }
                StreakCard(streak: store.study.streak(), minutes: store.study.minutes()).cardRow()
                ForEach(companions) { persona in
                    Button { store.open(persona.id) } label: { CompanionCard(persona: persona) }
                        .buttonStyle(.plain)
                        .cardRow()
                        .swipeActions(allowsFullSwipe: false) {
                            Button(L("삭제"), systemImage: "trash") { model.deleting = persona }.tint(.red)
                        }
                        .contextMenu {
                            Button(L("삭제"), systemImage: "trash", role: .destructive) { model.deleting = persona }
                        }
                }
                if companions.isEmpty {
                    VStack(spacing: 12) {
                        Text(L("이 분류에는 아직 친구가 없어요")).foregroundStyle(.secondary)
                        Button(L("새 친구 추가")) { model.showEditor = true }
                            .buttonStyle(.borderedProminent)
                            .tint(Color("Teal"))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 24)
                    .cardRow()
                }
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 0)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
            .skyBackground()
            .safeAreaInset(edge: .bottom, spacing: 0) {
                // 아래로 스크롤되는 카드가 칩과 겹쳐 보이지 않도록 배경을 깐다.
                FilterChips(selection: $model.filter)
                    .padding(.vertical, 4)
                    .background(Color("SkyBottom"))
            }
            .navigationTitle("Companions")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L("설정"), systemImage: "gearshape") { model.showSettings = true }
                        .keyboardShortcut(",", modifiers: .command)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("새 친구 추가"), systemImage: "plus") { model.showEditor = true }
                        .keyboardShortcut("n", modifiers: .command)
                }
            }
            .navigationDestination(for: String.self) { id in
                ChatView(personaID: id).id(id).toolbar(.hidden, for: .tabBar)
            }
            .confirmationDialog(
                "\(model.deleting?.name ?? "")\(L("와의 대화를 삭제할까요?"))",
                isPresented: Binding(get: { model.deleting != nil }, set: { if !$0 { model.deleting = nil } }),
                titleVisibility: .visible, presenting: model.deleting
            ) { persona in
                Button(L("삭제하기"), role: .destructive) { store.delete(persona.id) }
            }
            .sheet(isPresented: $model.showEditor) {
                PersonaEditorView(persona: nil) { store.upsert($0); store.open($0.id) }
            }
            .sheet(isPresented: $model.showSettings) { SettingsView() }
        }
    }
}
