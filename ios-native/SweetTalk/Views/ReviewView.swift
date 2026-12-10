import SwiftUI

struct ReviewView: View {
    @Environment(AppStore.self) private var store
    @State private var practicing = false

    var body: some View {
        NavigationStack {
            List {
                StreakCard(streak: store.study.streak(), minutes: store.study.minutes()).cardRow()
                Section {
                    Button(L("표현 다시 쓰기"), systemImage: "graduationcap.fill") { practicing = true }
                    NavigationLink {
                        PhraseBookView()
                    } label: {
                        Label(L("저장한 표현 복습"), systemImage: "star.fill").badge(store.phrases.count)
                    }
                }
                .listRowBackground(Color("Surface"))
            }
            .skyBackground()
            .navigationTitle(L("리뷰/학습"))
            .sheet(isPresented: $practicing) {
                PracticeView { text in
                    if let id = store.personas.first?.id { store.open(id, draft: text) }
                }
            }
        }
    }
}
