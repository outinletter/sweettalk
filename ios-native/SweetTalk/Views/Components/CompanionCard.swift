import SwiftUI

struct CompanionCard: View {
    var persona: Persona

    private static let topicLabels = ["일상": "Daily Conversation", "여행": "Travel English",
                                      "비즈니스": "Business English", "프리토킹": "Free Talking • Casual"]

    /// 영어 표현을 익히는 앱이므로 원문과 번역 중 영어 쪽을 미리 보여준다.
    private var preview: String {
        guard let last = persona.messages.last(where: { $0.isError != true }) else { return L("대화 없음") }
        if last.translation.isEmpty || last.translationFailed || TextLanguage.code(of: last.text) == "en" { return last.text }
        return last.translation
    }

    var body: some View {
        HStack(spacing: 14) {
            AvatarView(persona: persona)
            VStack(alignment: .leading, spacing: 6) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) { name; level }
                    VStack(alignment: .leading, spacing: 4) { name; level }
                }
                Text(preview)
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Badge(text: persona.topic.flatMap { Self.topicLabels[$0] } ?? L(persona.interest))
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .card()
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private var name: some View {
        Text("\(persona.name) · AI").font(.headline).foregroundStyle(.primary)
    }

    @ViewBuilder private var level: some View {
        if let level = persona.level, let topic = persona.topic {
            Badge(text: "\(L(level)) · \(L(topic))", tint: Badge.tint(forLevel: level))
        }
    }
}

#Preview {
    CompanionCard(persona: Presets.all[0]).padding().background { SkyBackground() }
}
