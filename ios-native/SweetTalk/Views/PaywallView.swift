import SwiftUI

/// 무료 한도에 도달했을 때 뜨는 구독 안내.
struct PaywallView: View {
    var embedded = false
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        if embedded { content } else { NavigationStack { content } }
    }

    private var content: some View {
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "bubble.left.and.bubble.right.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color.accentColor)
                        .padding(.top, 24)
                        .accessibilityHidden(true)
                    Text(L("SweetTalk 프리미엄")).font(.title.bold())
                    Text(L("무료 사용자는 하루 10번까지 대화할 수 있어요. 구독하면 하루 한도를 훨씬 넉넉하게 쓸 수 있어요."))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.secondary)
                    SubscribeControls()
                    LegalFooter()
                }
                .padding()
            }
            .skyBackground()
            .navigationTitle(L("구독"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !embedded {
                    ToolbarItem(placement: .cancellationAction) { Button(L("닫기")) { dismiss() } }
                }
            }
            .onChange(of: store.subscription.isPremium) { _, premium in if premium { dismiss() } }
    }
}

/// 가격·구독 버튼·복원. 가격은 App Store가 지역 통화로 내려 준 값을 그대로 쓴다.
struct SubscribeControls: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        let sub = store.subscription
        VStack(spacing: 12) {
            if let product = sub.product {
                Text(String(format: L("1년 %@ · 자동 갱신"), product.displayPrice)).font(.headline)
                Button {
                    Task { await sub.purchase() }
                } label: {
                    Group {
                        if sub.purchasing { ProgressView() } else { Text(L("구독하기")).bold() }
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)
                .disabled(sub.purchasing)
            } else if sub.loadFailed {
                Text(L("구독 정보를 불러오지 못했어요. 네트워크를 확인해 주세요."))
                    .font(.footnote).foregroundStyle(.secondary)
                Button(L("다시 시도")) { Task { await sub.load() } }
                    .frame(minHeight: 44)
            } else {
                ProgressView()
            }
            Button(L("구매 복원")) { Task { await sub.restore() } }
                .frame(minHeight: 44)
            if let message = sub.message {
                Text(message).font(.footnote).foregroundStyle(.red)
            }
        }
    }
}

/// 구독 약관 안내와 필수 링크.
struct LegalFooter: View {
    var body: some View {
        VStack(spacing: 8) {
            Text(L("구독은 확인 시 Apple ID로 결제되며, 현재 기간이 끝나기 최소 24시간 전에 해지하지 않으면 1년 단위로 자동 갱신됩니다. 구독 관리와 해지는 아이폰 설정 > Apple ID > 구독에서 할 수 있어요."))
                .font(.caption).foregroundStyle(.secondary).multilineTextAlignment(.center)
            HStack(spacing: 16) {
                NavigationLink(L("이용약관")) { LegalView(name: "terms", title: "이용약관") }
                NavigationLink(L("개인정보 처리방침")) { LegalView(name: "privacy", title: "개인정보 처리방침") }
            }
            .font(.footnote)
        }
    }
}

/// 마이페이지의 구독 상태.
struct PlanSection: View {
    @Environment(AppStore.self) private var store
    @Environment(\.openURL) private var openURL

    var body: some View {
        let sub = store.subscription
        Section {
            if sub.isPremium {
                Label(L("프리미엄 이용 중"), systemImage: "checkmark.seal.fill")
                if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
                    Button(L("구독 관리")) { openURL(url) }.frame(minHeight: 44)
                }
            } else {
                Text(String(format: L("오늘 무료 대화 %lld/%lld회 사용"), max(0, store.usedToday), RateLimiter.freeDailyCap))
                NavigationLink(L("프리미엄 구독")) { PaywallView(embedded: true) }
            }
        } header: {
            Text(L("구독"))
        }
    }
}
