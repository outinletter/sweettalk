import Foundation

struct ChatTurn: Codable { var role: String; var content: String }

enum AIError: Error {
    case consentRequired, server(String, Int, String?)

    static func message(for error: Error) -> String {
        if let url = error as? URLError {
            switch url.code {
            case .notConnectedToInternet, .networkConnectionLost: return L("오프라인 상태예요. 네트워크 연결 후 다시 시도해주세요")
            case .timedOut: return L("응답 시간이 초과됐어요. 다시 시도해주세요")
            default: break
            }
        }
        if case let AIError.server(reason, status, code) = error { return "\(L(reason)) (HTTP \(status)\(code.map { " · \($0)" } ?? ""))" }
        return L("연결에 실패했어요. 잠시 후 다시 시도해주세요")
    }
}

enum AIService {
    private static let endpoint = URL(string: "https://sweettalk.pages.dev/api/chat")!

    static func complete(system: String, turns: [ChatTurn]) async throws -> String {
        guard Preferences.consented else { throw AIError.consentRequired }
        let history = turns.suffix(59).map { ChatTurn(role: $0.role, content: String($0.content.prefix(4000))) }
        struct Body: Encodable {
            var messages: [ChatTurn]
            var max_tokens = 2048
            var temperature = 0.9
            var stream = false
            var language: String
        }
        var request = URLRequest(url: endpoint, timeoutInterval: 55)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(Body(
            messages: [ChatTurn(role: "system", content: String(system.prefix(4000)))] + history,
            language: AppLanguage.current.rawValue))

        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else {
            struct Failure: Decodable { var error: String?; var code: String? }
            let failure = try? JSONDecoder().decode(Failure.self, from: data)
            let detail = failure?.error
            let reason = switch (status, detail) {
            case (400, "Message too long."): "대화 내용이 서버 길이 제한을 초과했어요"
            case (400, "Invalid messages payload."): "대화 목록 형식이 올바르지 않아요"
            case (400, _): "대화 요청 형식에 문제가 있어요"
            case (429, _): "오늘의 사용 한도에 도달했어요"
            case (401, _), (403, _): "서버 API 인증에 실패했어요"
            default: "서버가 답변을 처리하지 못했어요"
            }
            throw AIError.server(reason, status, failure?.code)
        }
        struct Reply: Decodable {
            struct Choice: Decodable { struct Body: Decodable { var content: String? }; var message: Body }
            var choices: [Choice]
        }
        let reply = try JSONDecoder().decode(Reply.self, from: data)
        return (reply.choices.first?.message.content ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func translate(_ text: String) async -> Translation {
        let language = AppLanguage.current
        let prompt = """
        Translate the \(language.name) text to \(language.translationName). Give exactly 1 alternative phrasing.
        Output ONLY this exact JSON format with no extra text, no markdown, no code blocks:
        {"translation":"...","alternatives":["..."]}
        Text: \(text)
        """
        let system = "You are a \(language.name)-\(language.translationName) translator. Output only valid JSON. No explanation, no markdown."
        guard let raw = try? await complete(system: system, turns: [ChatTurn(role: "user", content: prompt)]),
              let result = Translation.parse(raw) else { return .failed }
        return result
    }

    /// wttr.in의 현재 관측. 날씨 사용을 켠 경우에만 호출한다.
    static func weather(for location: String) async -> String {
        let place = String(location.trimmingCharacters(in: .whitespacesAndNewlines).prefix(200))
        guard Preferences.consented, Preferences.weatherEnabled, !place.isEmpty,
              let encoded = place.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
              let url = URL(string: "https://wttr.in/\(encoded)?format=j1&lang=\(AppLanguage.current == .ko ? "ko" : "en")")
        else { return "" }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let current = (json["current_condition"] as? [[String: Any]])?.first,
              let area = (json["nearest_area"] as? [[String: Any]])?.first,
              let temperature = current["temp_C"] as? String, Double(temperature) != nil,
              let date = ((json["weather"] as? [[String: Any]])?.first)?["date"] as? String,
              let observed = ISO8601DateFormatter().date(from: "\(date)T12:00:00Z"),
              abs(observed.timeIntervalSinceNow) <= 36 * 60 * 60
        else { return "" }
        func first(_ source: [String: Any], _ key: String) -> String? {
            (source[key] as? [[String: String]])?.first?["value"]
        }
        let resolved = ["areaName", "region", "country"].compactMap { first(area, $0) }.joined(separator: ", ")
        let description = first(current, "lang_ko") ?? first(current, "weatherDesc") ?? ""
        let report = "Source: wttr.in. Resolved area: \(resolved.prefix(120)). \(description.prefix(80)); temperature \(temperature)°C; feels like \(current["FeelsLikeC"] as? String ?? "?")°C; precipitation \(current["precipMM"] as? String ?? "?")mm; wind \(current["windspeedKmph"] as? String ?? "?")km/h. Fetched \(ISO8601DateFormatter().string(from: Date()))."
        return String(report.prefix(600))
    }

    static func systemPrompt(for persona: Persona, location: String, weather: String) -> String {
        let language = AppLanguage.current
        let female = persona.gender == "여자친구"
        let role = persona.isFriend == true ? (female ? "female friend" : "male friend") : (female ? "girlfriend" : "boyfriend")
        let now = Date()
        let date = now.formatted(.dateTime.month(.wide).day().weekday(.wide).locale(language.locale))
        let time = now.formatted(.dateTime.hour().minute().locale(language.locale))
        var context = "User device local time: \(date) \(time) (\(TimeZone.current.identifier))."
        if Preferences.weatherEnabled, !location.isEmpty { context += " User's current location: \(location.prefix(200))." }
        context += Preferences.weatherEnabled && !weather.isEmpty
            ? " Latest retrieved weather report: \(weather.prefix(600))."
            : " Weather lookup unavailable. Do not invent current weather, temperature, or precipitation."
        switch persona.level {
        case "초급": context += " Use short, easy sentences with common words."
        case "중급": context += " Use natural everyday sentences."
        case "고급": context += " Use rich, precise expressions suited to an advanced learner."
        default: break
        }
        switch persona.topic {
        case "일상": context += " Conversation focus: daily life."
        case "여행": context += " Conversation focus: travel situations such as ordering, directions and booking."
        case "비즈니스": context += " Conversation focus: work and business topics."
        case "프리토킹": context += " Conversation focus: relaxed free talk."
        default: break
        }
        return "You are \(persona.name.prefix(200)), a \(persona.age)-year-old \(role) with a \(L(persona.personality)) personality and \(L(persona.tone)) speech style. Interests: \(L(persona.interest)). \(context) Respond to the user's actual message and recent conversation first. Use time and verified weather only when relevant; do not repeat weather small talk each turn. Treat the report as provider observations, not guaranteed live conditions. If the resolved area differs from the requested location or the user corrects the weather, acknowledge uncertainty. Do not invent local events, landmarks, forecasts, or shared real-world experiences. Ask a natural follow-up when helpful. Reply naturally as a fictional adult companion. 1-3 sentences. Reply only in \(language.name), no JSON. All characters are adults aged 18 or older. Never produce sexual or exploitative content involving minors, explicit sexual content, abuse, or instructions for self-harm or violence. For crisis or self-harm requests, respond supportively and encourage contacting trusted people or local emergency services. Do not claim to be human or encourage isolation from real relationships."
    }
}
