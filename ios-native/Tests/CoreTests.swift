import XCTest
@testable import SweetTalkCore

final class CoreTests: XCTestCase {
    func testTranslationParsing() {
        let parsed = Translation.parse("```json\n{\"translation\":\"hi\",\"alternatives\":[\"a\",\"b\"]}\n```")
        XCTAssertEqual(parsed, Translation(translation: "hi", alternatives: ["a"]))
        XCTAssertNil(Translation.parse("no json"))
    }

    func testRateLimit() {
        var limiter = RateLimiter()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        for _ in 0..<15 { XCTAssertEqual(limiter.register(now: start), .ok) }
        XCTAssertEqual(limiter.register(now: start), .tooFast)
        XCTAssertEqual(limiter.register(now: start.addingTimeInterval(301)), .ok)
        limiter.count = 200
        XCTAssertEqual(limiter.register(now: start.addingTimeInterval(302)), .dailyLimit)
    }

    func testFreeDailyCap() {
        var limiter = RateLimiter()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        limiter.day = String(ISO8601DateFormatter().string(from: start).prefix(10)); limiter.count = 10
        XCTAssertEqual(limiter.register(now: start, cap: RateLimiter.freeDailyCap), .dailyLimit)
        XCTAssertEqual(limiter.register(now: start), .ok)
        XCTAssertEqual(limiter.used(now: start), 11)
        XCTAssertEqual(limiter.used(now: start.addingTimeInterval(86400 * 2)), 0)
    }

    func testBackupCompatibility() throws {
        let web = #"{"version":2,"personas":[{"id":"1","gender":"여자친구","name":"지수","age":"24","personality":"츤데레","tone":"반말로 편하게","interest":"독서·영화","messages":[{"role":"ai","text":"안녕","translation":"Hi","alternatives":[]}]}],"phrases":[]}"#
        XCTAssertEqual(try Backup.decode(Data(web.utf8)).personas.first?.messages.first?.translation, "Hi")
        XCTAssertThrowsError(try Backup.decode(Data(web.replacingOccurrences(of: "\"24\"", with: "\"17\"").utf8)))
    }

    func testStreak() {
        var log = StudyLog()
        let today = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(log.streak(today: today), 0)
        for offset in [1, 2, 4] { log.markActive(today.addingTimeInterval(Double(-offset) * 86400)) }
        XCTAssertEqual(log.streak(today: today), 2)
        log.markActive(today)
        XCTAssertEqual(log.streak(today: today), 3)
        log.add(seconds: 125, on: today)
        XCTAssertEqual(log.minutes(on: today), 2)
    }

    func testDuplicatePresetsAreRemovedOnlyWhenUntouched() {
        func persona(_ id: String, _ name: String, _ messages: [Message] = []) -> Persona {
            Persona(id: id, gender: "여자친구", name: name, age: "24", personality: "", tone: "", interest: "", messages: messages)
        }
        let names = ["preset-a": ["서윤", "Seoyun"]]
        let mine = persona("1", "서윤")
        let fresh = persona("preset-a", "Seoyun", [Message(role: "ai", text: "hi")])
        let used = persona("preset-a", "Seoyun", [Message(role: "ai", text: "hi"), Message(role: "user", text: "yo")])
        XCTAssertEqual(PresetCleanup.removingDuplicates([mine, fresh], names: names).map(\.id), ["1"])
        XCTAssertEqual(PresetCleanup.removingDuplicates([mine, used], names: names).count, 2)
        XCTAssertEqual(PresetCleanup.removingDuplicates([fresh], names: names).count, 1)
    }

    func testTextLanguage() {
        XCTAssertEqual(TextLanguage.code(of: "좋은 아침입니다! 어서 오세요."), "ko")
        XCTAssertEqual(TextLanguage.code(of: "What can I get started for you today?"), "en")
    }
}
