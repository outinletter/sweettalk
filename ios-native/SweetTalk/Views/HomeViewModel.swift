import Observation
import Foundation

@MainActor @Observable
final class HomeViewModel {
    var filter = CompanionFilter.all
    var showEditor = false
    var showSettings = false
    var deleting: Persona?

    func visible(_ personas: [Persona]) -> [Persona] { personas.filter(filter.matches) }

    /// 날짜에 따라 하루에 한 명씩 추천한다.
    func featured(_ personas: [Persona], on date: Date = Date()) -> Persona? {
        guard !personas.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return personas[day % personas.count]
    }
}
