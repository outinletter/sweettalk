import SwiftUI

enum CompanionFilter: String, CaseIterable, Identifiable {
    case all = "전체", daily = "일상", travel = "여행", business = "비즈니스", free = "프리토킹"
    var id: String { rawValue }
    var title: String { L(self == .daily ? "일상 대화" : rawValue) }
    func matches(_ persona: Persona) -> Bool { self == .all || persona.topic == rawValue }
}

struct FilterChips: View {
    @Binding var selection: CompanionFilter

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CompanionFilter.allCases) { filter in
                    let selected = filter == selection
                    Button { selection = filter } label: {
                        Text(filter.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(selected ? Color.white : Color.primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(selected ? Color("Teal") : Color("Surface"), in: .capsule)
                            .overlay(Capsule().stroke(.quaternary, lineWidth: selected ? 0 : 1))
                            .frame(minHeight: 44)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(.horizontal, 16)
        }
        .sensoryFeedback(.selection, trigger: selection)
    }
}
