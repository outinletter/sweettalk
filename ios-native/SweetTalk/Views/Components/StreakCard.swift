import SwiftUI

struct StreakCard: View {
    var streak: Int
    var minutes: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "flame.fill")
                .font(.largeTitle)
                .foregroundStyle(Color("Amber"))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text(streak > 0 ? String(format: L("%lld일 연속 학습"), streak) : L("오늘 첫 대화를 시작해 보세요"))
                    .font(.headline)
                Text(String(format: L("오늘 %1$lld분 · 목표 %2$lld분"), minutes, StudyLog.goalMinutes))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                ProgressView(value: Double(min(minutes, StudyLog.goalMinutes)), total: Double(StudyLog.goalMinutes))
                    .tint(Color("Amber"))
            }
        }
        .card()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    StreakCard(streak: 12, minutes: 15).padding().background { SkyBackground() }
}
