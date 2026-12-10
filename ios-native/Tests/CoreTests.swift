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
}
