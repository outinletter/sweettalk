import SwiftUI

struct PersonaEditorView: View {
    @Environment(\.dismiss) private var dismiss
    private let isNew: Bool
    private let onSave: (Persona) -> Void
    @State private var draft: Persona
    @State private var confirmDiscard = false
    @FocusState private var nameFocused: Bool
    private let original: Persona

    init(persona: Persona?, onSave: @escaping (Persona) -> Void) {
        let value = persona ?? Persona(
            gender: PersonaOptions.genders[0], name: "", age: "24",
            personality: PersonaOptions.personalities[0], tone: PersonaOptions.tones[0],
            interest: PersonaOptions.interests[0], level: PersonaOptions.levels[0], topic: PersonaOptions.topics[0])
        isNew = persona == nil
        original = value
        self.onSave = onSave
        _draft = State(initialValue: value)
    }

    private var name: String { draft.name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(L("이름"), text: $draft.name)
                        .focused($nameFocused)
                        .textContentType(.nickname)
                        .submitLabel(.done)
                    Picker(L("나이"), selection: $draft.age) {
                        ForEach(PersonaOptions.ages, id: \.self) { Text("\($0)").tag(String($0)) }
                    }
                } footer: {
                    Text(L("캐릭터는 18세 이상 가상의 성인입니다."))
                }
                Section {
                    optionalPicker("레벨", $draft.level, PersonaOptions.levels)
                    optionalPicker("주제", $draft.topic, PersonaOptions.topics)
                }
                Section {
                    picker("성별", $draft.gender, PersonaOptions.genders)
                    picker("성격", $draft.personality, PersonaOptions.personalities)
                    picker("말투", $draft.tone, PersonaOptions.tones)
                    picker("관심사", $draft.interest, PersonaOptions.interests)
                }
            }
            .skyBackground()
            .navigationTitle(L(isNew ? "새 친구 추가" : "페르소나 편집"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("취소")) {
                        if draft == original { dismiss() } else { confirmDiscard = true }
                    }
                    .confirmationDialog(L("정말 취소할까요?"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                        Button(L("변경 내용 버리기"), role: .destructive) { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("저장")) {
                        draft.name = String(name.prefix(60))
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
            .onAppear { nameFocused = isNew }
        }
        .interactiveDismissDisabled(draft != original)
    }

    private func optionalPicker(_ title: String, _ selection: Binding<String?>, _ options: [String]) -> some View {
        Picker(L(title), selection: selection) {
            Text(L("없음")).tag(String?.none)
            ForEach(options, id: \.self) { Text(L($0)).tag(String?.some($0)) }
        }
    }

    private func picker(_ title: String, _ selection: Binding<String>, _ options: [String]) -> some View {
        Picker(L(title), selection: selection) {
            // 가져온 백업의 사용자 지정 값도 유지한다.
            ForEach(options.contains(selection.wrappedValue) ? options : options + [selection.wrappedValue], id: \.self) {
                Text(L($0)).tag($0)
            }
        }
    }
}
