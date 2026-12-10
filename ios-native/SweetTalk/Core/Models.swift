import Foundation

public struct Message: Codable, Hashable, Identifiable, Sendable {
    public var id = UUID()
    public var role: String          // "user" | "ai"
    public var text: String
    public var translation: String = ""
    public var alternatives: [String] = []
    public var isError: Bool?

    public init(role: String, text: String, translation: String = "", alternatives: [String] = [], isError: Bool? = nil) {
        self.role = role; self.text = text; self.translation = translation
        self.alternatives = alternatives; self.isError = isError
    }

    // 백업 파일은 기존(웹) 앱 형식을 유지한다. id는 저장하지 않는다.
    enum CodingKeys: String, CodingKey { case role, text, translation, alternatives, isError }

    public var isUser: Bool { role == "user" }
    public var translationFailed: Bool { translation == Message.failedTranslation }
    public static let failedTranslation = "(번역 실패)"
}

public struct Persona: Codable, Hashable, Identifiable, Sendable {
    public var id: String
    public var gender: String
    public var name: String
    public var age: String
    public var personality: String
    public var tone: String
    public var interest: String
    public var messages: [Message]
    public var level: String?
    public var topic: String?
    public var avatar: String?
    public var isFriend: Bool?

    public init(id: String = UUID().uuidString, gender: String, name: String, age: String,
                personality: String, tone: String, interest: String, messages: [Message] = [],
                level: String? = nil, topic: String? = nil, avatar: String? = nil, isFriend: Bool? = nil) {
        self.id = id; self.gender = gender; self.name = name; self.age = age
        self.personality = personality; self.tone = tone; self.interest = interest; self.messages = messages
        self.level = level; self.topic = topic; self.avatar = avatar; self.isFriend = isFriend
    }
}

public struct Phrase: Codable, Hashable, Sendable {
    public var text: String
    public var translation: String
    public var language: String
    public init(text: String, translation: String, language: String) {
        self.text = text; self.translation = translation; self.language = language
    }
}

public enum PersonaOptions {
    public static let genders = ["여자친구", "남자친구"]
    public static let personalities = ["다정하고 따뜻한", "츤데레", "밝고 활발한", "조용하고 지적인", "장난기 많은"]
    public static let tones = ["애교 섞인 말투", "반말로 편하게", "존댓말로 다정하게", "직설적이고 솔직한"]
    public static let interests = ["카페·맛집 탐방", "독서·영화", "음악·공연", "운동·여행", "게임·애니"]
    public static let ages = Array(18...99)
    public static let levels = ["초급", "중급", "고급"]
    public static let topics = ["일상", "여행", "비즈니스", "프리토킹"]
}

public struct Backup: Codable {
    public var version: Int
    public var personas: [Persona]
    public var phrases: [Phrase]

    public init(personas: [Persona], phrases: [Phrase]) {
        version = 2; self.personas = personas; self.phrases = phrases
    }

    public struct Invalid: Error {}

    /// version 2 객체 또는 예전의 캐릭터 배열을 읽고 검증한다.
    public static func decode(_ data: Data) throws -> Backup {
        let decoder = JSONDecoder()
        let backup: Backup
        if let list = try? decoder.decode([Persona].self, from: data) {
            backup = Backup(personas: list, phrases: [])
        } else {
            backup = try decoder.decode(Backup.self, from: data)
        }
        guard backup.version == 2, isValid(backup.personas), isValid(backup.phrases) else { throw Invalid() }
        return backup
    }

    static func isValid(_ personas: [Persona]) -> Bool {
        var ids = Set<String>()
        return personas.allSatisfy { p in
            !p.id.isEmpty && ids.insert(p.id).inserted
                && (Int(p.age).map { (18...99).contains($0) } ?? false)
                && p.messages.allSatisfy { ["user", "ai"].contains($0.role) }
        }
    }

    static func isValid(_ phrases: [Phrase]) -> Bool {
        phrases.count <= 500 && phrases.allSatisfy {
            $0.text.utf16.count <= 4000 && $0.translation.utf16.count <= 4000
                && ["ko", "en", "ja", "zh-CN"].contains($0.language)
        }
    }
}
