import SwiftUI

struct Badge: View {
    var text: String
    var tint: Color = .secondary

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.primary)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(tint.opacity(0.2), in: .capsule)
    }

    static func tint(forLevel level: String) -> Color {
        switch level {
        case "초급": Color("Amber")
        case "중급": Color("Teal")
        default: .gray
        }
    }
}
