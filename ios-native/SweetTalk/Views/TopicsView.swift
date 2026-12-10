import SwiftUI

struct TopicsView: View {
    @Environment(AppStore.self) private var store

    private let topics: [(topic: String, symbol: String, scenarios: [String])] = [
        ("일상", "cup.and.saucer.fill", ["카페에서 음료를 주문하는 대화를 연습하고 싶어요. 먼저 주문을 물어봐 주세요.",
                                       "친구에게 주말 약속을 제안하는 대화를 연습하고 싶어요. 제가 먼저 제안할게요."]),
        ("여행", "airplane", ["공항 체크인 대화를 연습하고 싶어요. 직원 역할을 해 주세요.",
                            "길을 묻는 대화를 연습하고 싶어요. 제가 먼저 물어볼게요."]),
        ("비즈니스", "briefcase.fill", ["회의에서 의견을 말하는 연습을 하고 싶어요. 안건을 하나 제시해 주세요.",
                                    "면접 연습을 하고 싶어요. 첫 질문을 해 주세요."]),
        ("프리토킹", "bubble.left.fill", ["요즘 재미있게 본 영화 이야기를 하고 싶어요.",
                                       "이 대화에서 제가 쓴 문장 하나의 자연스러운 교정과 이유를 알려주세요."]),
    ]

    var body: some View {
        NavigationStack {
            List {
                ForEach(topics, id: \.topic) { item in
                    Section {
                        ForEach(item.scenarios, id: \.self) { scenario in
                            Button(L(scenario)) { start(item.topic, L(scenario)) }
                                .foregroundStyle(.primary)
                                .listRowBackground(Color("Surface"))
                        }
                    } header: {
                        Label(L(item.topic), systemImage: item.symbol)
                    }
                }
            }
            .skyBackground()
            .disabled(store.personas.isEmpty)
            .navigationTitle(L("대화 주제"))
        }
    }

    private func start(_ topic: String, _ text: String) {
        guard let persona = store.personas.first(where: { $0.topic == topic }) ?? store.personas.first else { return }
        store.open(persona.id, draft: text)
    }
}
