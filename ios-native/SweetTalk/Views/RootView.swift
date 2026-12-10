import SwiftUI

struct RootView: View {
    @Environment(AppStore.self) private var store
    @State private var showEditor = false
    @State private var showSettings = false
    @State private var deleting: Persona?
    @SceneStorage("selection") private var lastSelection = ""

    var body: some View {
        @Bindable var store = store
        NavigationSplitView {
            List(selection: $store.selection) {
                ForEach(store.personas) { persona in
                    NavigationLink(value: persona.id) { PersonaRow(persona: persona) }
                        .swipeActions(allowsFullSwipe: false) {
                            Button(L("삭제"), systemImage: "trash") { deleting = persona }.tint(.red)
                        }
                        .contextMenu {
                            Button(L("삭제"), systemImage: "trash", role: .destructive) { deleting = persona }
                        }
                }
            }
            .skyBackground()
            .navigationTitle(L("연인 목록"))
            .overlay {
                if store.personas.isEmpty {
                    ContentUnavailableView {
                        Label(L("아직 만든 연인이 없어요"), systemImage: "heart")
                    } actions: {
                        Button(L("새 연인 추가")) { showEditor = true }.buttonStyle(.borderedProminent).tint(Color("Teal"))
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(L("설정"), systemImage: "gearshape") { showSettings = true }
                        .keyboardShortcut(",", modifiers: .command)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("새 연인 추가"), systemImage: "plus") { showEditor = true }
                        .keyboardShortcut("n", modifiers: .command)
                }
            }
            .confirmationDialog(
                "\(deleting?.name ?? "")\(L("와의 대화를 삭제할까요?"))",
                isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                titleVisibility: .visible, presenting: deleting
            ) { persona in
                Button(L("삭제하기"), role: .destructive) { store.delete(persona.id) }
            }
        } detail: {
            if let id = store.selection, store.persona(id) != nil {
                ChatView(personaID: id).id(id)
            } else {
                ContentUnavailableView(L("대화할 연인을 선택하세요"), systemImage: "bubble.left.and.bubble.right")
                    .background { SkyBackground() }
            }
        }
        .sheet(isPresented: $showEditor) {
            PersonaEditorView(persona: nil) { store.upsert($0); store.selection = $0.id }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .alert(L("저장 공간 오류"), isPresented: $store.storageError) {
            Button(L("확인"), role: .cancel) {}
        } message: {
            Text(L("대화를 저장하거나 불러오지 못했어요. 기기 저장 공간을 확인하고 백업 파일을 내보내 주세요."))
        }
        .onAppear {
            if store.selection == nil, store.persona(lastSelection) != nil { store.selection = lastSelection }
        }
        .onChange(of: store.selection) { _, id in lastSelection = id ?? "" }
    }
}

struct Avatar: View {
    var name: String
    var color: Color
    @ScaledMetric private var size = 44.0

    var body: some View {
        Text(name.prefix(1))
            .font(.headline)
            .foregroundStyle(.primary)
            .frame(width: size, height: size)
            .background(color.opacity(0.35), in: .circle)
            .accessibilityHidden(true)
    }
}

private struct PersonaRow: View {
    var persona: Persona

    var body: some View {
        HStack(spacing: 12) {
            Avatar(name: persona.name, color: Color(persona.gender == "여자친구" ? "Sunny" : "Teal"))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(persona.name) · AI").font(.headline)
                Text(persona.messages.last?.text ?? L("대화 없음"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
