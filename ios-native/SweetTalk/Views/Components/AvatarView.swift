import SwiftUI

struct AvatarView: View {
    var persona: Persona
    @ScaledMetric(relativeTo: .headline) private var size = 56.0

    private var asset: String { persona.avatar ?? (persona.gender == "여자친구" ? "AvatarSeoyun" : "AvatarMinwoo") }

    var body: some View {
        Image(asset)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(.circle)
            // AI 친구는 언제든 대화할 수 있어 항상 접속 중으로 표시한다.
            .overlay(alignment: .bottomTrailing) {
                Circle()
                    .fill(.green)
                    .frame(width: size * 0.26, height: size * 0.26)
                    .overlay(Circle().stroke(Color("Surface"), lineWidth: 2))
            }
            .accessibilityHidden(true)
    }
}
