import Foundation

/// 기기 내 전송 제한: 5분에 15개, 하루 200개.
public struct RateLimiter: Sendable {
    public enum Result: Equatable { case ok, tooFast, dailyLimit }
    var recent: [Date] = []
    public var day: String
    public var count: Int
    public init(day: String = "", count: Int = 0) { self.day = day; self.count = count }

    public mutating func register(now: Date = Date()) -> Result {
        recent.removeAll { now.timeIntervalSince($0) >= 300 }
        let today = String(ISO8601DateFormatter().string(from: now).prefix(10))
        if day != today { day = today; count = 0 }
        if recent.count >= 15 { return .tooFast }
        if count >= 200 { return .dailyLimit }
        recent.append(now); count += 1
        return .ok
    }
}

public struct Translation: Codable, Equatable, Sendable {
    public var translation: String
    public var alternatives: [String]
    public init(translation: String, alternatives: [String]) {
        self.translation = translation; self.alternatives = alternatives
    }
    public static let failed = Translation(translation: Message.failedTranslation, alternatives: [])

    /// 모델 응답에서 첫 JSON 객체를 뽑는다. 대체 표현은 1개만 쓴다.
    public static func parse(_ raw: String) -> Translation? {
        guard let start = raw.firstIndex(of: "{"), let end = raw.lastIndex(of: "}"), start < end,
              var value = try? JSONDecoder().decode(Translation.self, from: Data(raw[start...end].utf8))
        else { return nil }
        value.alternatives = Array(value.alternatives.prefix(1))
        return value
    }
}
