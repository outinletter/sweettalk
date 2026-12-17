import Foundation
import NaturalLanguage

/// 기기 내 전송 제한: 5분에 15개, 하루 200개(무료 사용자는 앱에서 하루 10개로 낮춘다).
public struct RateLimiter: Sendable {
    public enum Result: Equatable { case ok, tooFast, dailyLimit }
    var recent: [Date] = []
    public var day: String
    public var count: Int
    public init(day: String = "", count: Int = 0) { self.day = day; self.count = count }

    public static let freeDailyCap = 10
    public static let dailyCap = 200

    public func used(now: Date = Date()) -> Int {
        day == String(ISO8601DateFormatter().string(from: now).prefix(10)) ? count : 0
    }

    public mutating func register(now: Date = Date(), cap: Int = RateLimiter.dailyCap) -> Result {
        recent.removeAll { now.timeIntervalSince($0) >= 300 }
        let today = String(ISO8601DateFormatter().string(from: now).prefix(10))
        if day != today { day = today; count = 0 }
        if recent.count >= 15 { return .tooFast }
        if count >= cap { return .dailyLimit }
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

/// 학습 기록: 메시지를 보낸 날과 대화 화면에 머문 시간(초).
public struct StudyLog: Codable, Equatable, Sendable {
    public static let goalMinutes = 20
    public var seconds: [String: Int] = [:]
    public var activeDays: Set<String> = []
    public init() {}

    public static func key(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    public mutating func markActive(_ date: Date = Date()) { activeDays.insert(Self.key(date)) }
    public mutating func add(seconds value: Int, on date: Date = Date()) { seconds[Self.key(date), default: 0] += max(0, value) }
    public func minutes(on date: Date = Date()) -> Int { (seconds[Self.key(date)] ?? 0) / 60 }

    /// 오늘(아직 안 했으면 어제)부터 거꾸로 이어진 날 수.
    public func streak(today: Date = Date(), calendar: Calendar = .current) -> Int {
        var day = today
        if !activeDays.contains(Self.key(day, calendar: calendar)) {
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        var count = 0
        while activeDays.contains(Self.key(day, calendar: calendar)) {
            count += 1
            day = calendar.date(byAdding: .day, value: -1, to: day) ?? day
        }
        return count
    }
}

public enum TextLanguage {
    /// 앱이 다루는 4개 언어 중에서 판별한다: "ko", "en", "ja", "zh".
    public static func code(of text: String) -> String? {
        let recognizer = NLLanguageRecognizer()
        recognizer.languageConstraints = [.korean, .english, .japanese, .simplifiedChinese]
        recognizer.processString(text)
        return recognizer.dominantLanguage.map { String($0.rawValue.prefix(2)) }
    }
}

public enum PresetCleanup {
    /// 같은 이름의 친구를 이미 만든 사용자에게 생긴, 대화한 적 없는 기본 친구를 뺀다.
    /// `names`는 기본 친구 id별 이름(언어별 표기 모두).
    public static func removingDuplicates(_ personas: [Persona], names: [String: [String]]) -> [Persona] {
        let own = Set(personas.filter { names[$0.id] == nil }.map(\.name))
        return personas.filter { persona in
            guard let variants = names[persona.id], persona.messages.count <= 1,
                  !persona.messages.contains(where: \.isUser) else { return true }
            return own.isDisjoint(with: variants)
        }
    }
}
