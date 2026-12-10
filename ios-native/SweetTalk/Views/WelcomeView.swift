import SwiftUI

/// 최초 실행: 기능 소개, 18세 이상 확인, 외부 전송 동의.
struct WelcomeView: View {
    @Environment(AppStore.self) private var store
    @State private var adult = false
    @State private var dataConsent = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(spacing: 8) {
                        Image("Hero")
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 220)
                            .clipShape(.rect(cornerRadius: 52, style: .continuous))
                            .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                            .padding(.bottom, 8)
                            .accessibilityHidden(true)
                        Text(verbatim: "SweetTalk").font(.largeTitle.bold())
                        Text(L("AI 연인 대화와 언어 연습")).foregroundStyle(.secondary)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .listRowBackground(Color.clear)
                }
                Section {
                    LanguagePicker()
                }
                Section {
                    feature("bubble.left.and.bubble.right", "AI 연인 채팅", "이름, 성격, 말투, 관심사까지 설정하여 나만의 연인과 대화")
                    feature("character.bubble", "메시지 번역", "영어 대화는 한국어로, 그 외 언어는 영어로 번역")
                    feature("star", "표현 저장과 복습", "대체 표현 1가지와 저장한 표현 다시 쓰기")
                }
                Section {
                    Text(L("SweetTalk의 대화 상대는 AI가 생성한 가상의 캐릭터이며, 실제 인간관계를 대체하지 않습니다."))
                    Text(L("본 서비스는 만 18세 이상만 이용할 수 있습니다."))
                    Text(L("AI 응답·번역·안전 검사를 위해 대화 내용, 캐릭터 설정과 AI 응답이 Cloudflare Workers AI에 전송됩니다. 날씨 기능을 켠 경우에만 입력한 위치가 wttr.in과 Cloudflare Workers AI에 전송됩니다. 민감한 개인정보는 입력하지 마세요."))
                    LegalLinks()
                } header: {
                    Text(L("시작하기 전에 확인해주세요"))
                }
                .font(.subheadline)
                Section {
                    Toggle(L("위 내용을 확인했으며 만 18세 이상입니다"), isOn: $adult)
                    Toggle(L("위 데이터의 외부 서비스 전송에 동의합니다"), isOn: $dataConsent)
                }
            }
            .skyBackground()
            .safeAreaInset(edge: .bottom) {
                Button {
                    store.agree()
                } label: {
                    Text(L("동의하고 시작하기")).bold().frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(Color("Teal"))
                .disabled(!(adult && dataConsent))
                .padding()
                .background(.bar)
            }
            .toolbar {
                Button(L("설정"), systemImage: "gearshape") { showSettings = true }
            }
            .sheet(isPresented: $showSettings) { SettingsView() }
        }
        .sensoryFeedback(.selection, trigger: adult)
        .sensoryFeedback(.selection, trigger: dataConsent)
    }

    private func feature(_ symbol: String, _ title: String, _ detail: String) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(L(title)).font(.headline)
                Text(L(detail)).font(.subheadline).foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: symbol)
        }
        .accessibilityElement(children: .combine)
    }
}
