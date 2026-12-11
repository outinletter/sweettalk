import SwiftUI

struct PracticeView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    /// 대화 화면은 상황 연습을 메뉴에서 고르므로 여기서는 숨긴다.
    var showsScenarios = true
    var onUse: (String) -> Void
    @State private var index = 0
    @State private var answer = ""
    @State private var revealed = false
    @State private var completed = 0

    static let scenarios: [(title: String, icon: String, text: String)] = [
        ("카페에서 주문하기", "cup.and.saucer", "카페에서 음료를 주문하는 대화를 연습하고 싶어요. 먼저 주문을 물어봐 주세요."),
        ("주말 약속 제안하기", "calendar", "친구에게 주말 약속을 제안하는 대화를 연습하고 싶어요. 제가 먼저 제안할게요."),
        ("내 문장 교정받기", "pencil", "이 대화에서 제가 쓴 문장 하나의 자연스러운 교정과 이유를 알려주세요."),
    ]

    var body: some View {
        NavigationStack {
            Form {
                if store.phrases.isEmpty {
                    Section(L("표현 다시 쓰기")) {
                        Text(L("대화의 별 버튼으로 표현을 먼저 저장하세요.")).foregroundStyle(.secondary)
                    }
                } else {
                    let phrase = store.phrases[index % store.phrases.count]
                    Section {
                        Text(phrase.translation).font(.headline)
                        TextField(L("기억나는 표현으로 새 문장을 써보세요"), text: $answer, axis: .vertical)
                            .lineLimit(2...6)
                        if revealed {
                            Text(phrase.text)
                            Button(L("확인 완료 · 다음")) {
                                completed += 1
                                index = (index + 1) % store.phrases.count
                                reset()
                            }
                        } else {
                            Button(L("원문 확인")) { revealed = true }
                        }
                        Button(L("대화에서 사용")) { use(answer.trimmingCharacters(in: .whitespacesAndNewlines)) }
                            .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    } header: {
                        Text(L("표현 다시 쓰기"))
                    } footer: {
                        Text("\(L("자동 채점이 아닙니다. 원문과 비교하여 확인하세요."))\n\(L("이번 복습 완료")): \(completed)")
                    }
                }
                if showsScenarios {
                    Section(L("상황 연습 시작")) {
                        ForEach(Self.scenarios, id: \.text) { scenario in
                            Button(L(scenario.text)) { use(L(scenario.text)) }
                        }
                    }
                }
            }
            .skyBackground()
            .navigationTitle(L("연습"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L("닫기")) { dismiss() } }
            }
            .sensoryFeedback(.success, trigger: completed)
        }
    }

    private func reset() { answer = ""; revealed = false }

    private func use(_ text: String) {
        onUse(text)
        dismiss()
    }
}

struct PhraseBookView: View {
    @Environment(AppStore.self) private var store
    @State private var revealed: Set<Phrase> = []

    var body: some View {
        List {
            ForEach(store.phrases, id: \.self) { phrase in
                Button {
                    revealed.formSymmetricDifference([phrase])
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(phrase.text).foregroundStyle(.primary)
                        Text(revealed.contains(phrase) ? phrase.translation : L("번역 확인"))
                            .font(.subheadline)
                            .foregroundStyle(revealed.contains(phrase) ? AnyShapeStyle(.secondary) : AnyShapeStyle(.tint))
                    }
                }
            }
            .onDelete { store.phrases.remove(atOffsets: $0) }
        }
        .overlay {
            if store.phrases.isEmpty {
                ContentUnavailableView(L("대화에서 번역 옆 별 버튼으로 표현을 저장하세요."), systemImage: "star")
            }
        }
        .navigationTitle(L("저장한 표현 복습"))
        .toolbar { if !store.phrases.isEmpty { EditButton() } }
    }
}
