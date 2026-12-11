import Foundation

/// 처음 실행하면 바로 대화할 수 있는 기본 친구. 첫 인사는 앱에 담긴 고정 문장이다.
enum Presets {
    private static let greetings: [String: [AppLanguage: String]] = [
        "preset-seoyun": [
            .en: "Good morning! Welcome in — what can I get started for you today?",
            .ko: "좋은 아침이에요! 어서 오세요. 오늘은 무엇을 드릴까요?",
            .ja: "おはようございます！いらっしゃいませ。今日は何になさいますか？",
            .zhCN: "早上好！欢迎光临，今天想点些什么？",
        ],
        "preset-minwoo": [
            .en: "Hey there! Ready to chat about your favorite movies today?",
            .ko: "안녕! 오늘은 좋아하는 영화 얘기 해볼까?",
            .ja: "やあ！今日は好きな映画の話をしない？",
            .zhCN: "嗨！今天聊聊你最喜欢的电影吧？",
        ],
        "preset-emma": [
            .en: "Hi! Let’s practice ordering coffee at a café together!",
            .ko: "안녕! 카페에서 커피 주문하는 연습을 같이 해봐요!",
            .ja: "こんにちは！カフェでコーヒーを注文する練習を一緒にしましょう！",
            .zhCN: "你好！我们一起练习在咖啡店点咖啡吧！",
        ],
        "preset-david": [
            .en: "Good afternoon. Let’s discuss today’s business news.",
            .ko: "안녕하세요. 오늘의 비즈니스 뉴스를 함께 이야기해 봅시다.",
            .ja: "こんにちは。今日のビジネスニュースについて話し合いましょう。",
            .zhCN: "下午好。我们来聊聊今天的商业新闻吧。",
        ],
    ]

    static let names: [String: [String]] = [
        "preset-seoyun": ["서윤", "Seoyun"], "preset-minwoo": ["민우", "Minwoo"],
        "preset-emma": ["Emma"], "preset-david": ["David"],
    ]

    static func isPreset(_ id: String) -> Bool { greetings[id] != nil }

    static func greeting(for id: String, language: AppLanguage = AppLanguage.current) -> Message? {
        guard let lines = greetings[id], let text = lines[language],
              let translation = lines[language == .en ? .ko : .en] else { return nil }
        return Message(role: "ai", text: text, translation: translation)
    }

    static var all: [Persona] {
        let korean = AppLanguage.current == .ko
        return [
            make("preset-seoyun", "여자친구", korean ? "서윤" : "Seoyun", "24", "밝고 활발한", "존댓말로 다정하게", "카페·맛집 탐방", "초급", "일상", "AvatarSeoyun"),
            make("preset-minwoo", "남자친구", korean ? "민우" : "Minwoo", "26", "장난기 많은", "반말로 편하게", "독서·영화", "중급", "프리토킹", "AvatarMinwoo"),
            make("preset-emma", "여자친구", "Emma", "25", "다정하고 따뜻한", "존댓말로 다정하게", "운동·여행", "초급", "여행", "AvatarEmma"),
            make("preset-david", "남자친구", "David", "32", "조용하고 지적인", "직설적이고 솔직한", "독서·영화", "고급", "비즈니스", "AvatarDavid"),
        ]
    }

    private static func make(_ id: String, _ gender: String, _ name: String, _ age: String, _ personality: String,
                             _ tone: String, _ interest: String, _ level: String, _ topic: String, _ avatar: String) -> Persona {
        Persona(id: id, gender: gender, name: name, age: age, personality: personality, tone: tone, interest: interest,
                messages: greeting(for: id).map { [$0] } ?? [], level: level, topic: topic, avatar: avatar, isFriend: true)
    }
}
