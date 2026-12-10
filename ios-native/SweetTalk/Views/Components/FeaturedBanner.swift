import SwiftUI

struct FeaturedBanner: View {
    var persona: Persona
    var onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 14) {
            if !typeSize.isAccessibilitySize {
                Image("Duo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 112)
                    .clipShape(.rect(cornerRadius: 16, style: .continuous))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(L("오늘의 추천 대화")).font(.title3.bold())
                Text(String(format: L("나의 AI 친구 %@ 님과 대화하기"), persona.name))
                    .font(.subheadline)
                Button(action: onStart) {
                    Label(L("시작하기"), systemImage: "arrow.right")
                        .labelStyle(TrailingIconLabelStyle())
                        .font(.subheadline.bold())
                        .frame(minHeight: 30)
                }
                .buttonStyle(.borderedProminent)
                .buttonBorderShape(.capsule)
                .tint(Color("Teal"))
                .frame(minHeight: 44)
            }
        }
        .card(Color("Cream"))
    }
}

private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 6) {
            configuration.title
            configuration.icon
        }
    }
}

#Preview {
    FeaturedBanner(persona: Presets.all[0]) {}.padding()
}
