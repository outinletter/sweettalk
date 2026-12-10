import Foundation
import Network
import Observation

enum Preferences {
    static var consented: Bool {
        get { UserDefaults.standard.bool(forKey: "consent_v3") }
        set { UserDefaults.standard.set(newValue, forKey: "consent_v3") }
    }
    static var weatherEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "weatherEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "weatherEnabled") }
    }
    static var location: String {
        get { UserDefaults.standard.string(forKey: "location") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "location") }
    }
}

@MainActor @Observable
final class AppStore {
    var personas: [Persona] = [] { didSet { scheduleSave() } }
    var phrases: [Phrase] = [] { didSet { scheduleSave() } }
    var consented = Preferences.consented
    var selection: String?
    var replying: Set<String> = []
    var isOnline = true
    var storageError = false

    @ObservationIgnored private var translationCache: [String: Translation] = [:]
    @ObservationIgnored private var limiter: RateLimiter
    @ObservationIgnored private var saveTask: Task<Void, Never>?
    @ObservationIgnored private let monitor = NWPathMonitor()
    @ObservationIgnored private var loaded = false
    /// 전체 삭제·동의 철회 이후 도착한 응답을 버리기 위한 세대 번호.
    @ObservationIgnored private var generation = 0

    private static var fileURL: URL {
        URL.applicationSupportDirectory.appending(path: "sweettalk.json")
    }

    init() {
        limiter = RateLimiter(day: UserDefaults.standard.string(forKey: "dailyDay") ?? "",
                              count: UserDefaults.standard.integer(forKey: "dailyCount"))
        if let data = try? Data(contentsOf: Self.fileURL) {
            if let backup = try? Backup.decode(data) {
                personas = backup.personas
                phrases = backup.phrases
            } else {
                // 읽지 못한 파일은 덮어쓰지 않고 보관한다.
                try? FileManager.default.moveItem(at: Self.fileURL, to: Self.fileURL.appendingPathExtension("corrupt-\(Int(Date().timeIntervalSince1970))"))
                storageError = true
            }
        }
        loaded = true
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in self?.isOnline = path.status == .satisfied }
        }
        monitor.start(queue: .global(qos: .utility))
    }

    // MARK: 저장

    private func scheduleSave() {
        guard loaded else { return }
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled else { return }
            self?.save()
        }
    }

    func save() {
        saveTask?.cancel()
        do {
            try FileManager.default.createDirectory(at: .applicationSupportDirectory, withIntermediateDirectories: true)
            try backupData().write(to: Self.fileURL, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        } catch {
            storageError = true
        }
    }

    func backupData() throws -> Data {
        try JSONEncoder().encode(Backup(personas: personas, phrases: phrases))
    }

    func restore(_ data: Data) throws {
        let backup = try Backup.decode(data)
        generation += 1
        replying = []
        selection = nil
        CheckIn.cancel()
        personas = backup.personas
        phrases = backup.phrases
    }

    // MARK: 동의·삭제

    func agree() {
        Preferences.consented = true
        consented = true
    }

    func revokeConsent() {
        generation += 1
        replying = []
        CheckIn.cancel()
        Preferences.consented = false
        Preferences.weatherEnabled = false
        selection = nil
        consented = false
    }

    func deleteAll() {
        revokeConsent()
        personas = []
        phrases = []
        translationCache = [:]
        Preferences.location = ""
        save()
    }

    // MARK: 캐릭터·표현

    func persona(_ id: String) -> Persona? { personas.first { $0.id == id } }

    func upsert(_ persona: Persona) {
        if let index = personas.firstIndex(where: { $0.id == persona.id }) {
            personas[index] = persona
        } else {
            personas.append(persona)
        }
    }

    func delete(_ id: String) {
        CheckIn.cancel(personaId: id)
        if selection == id { selection = nil }
        personas.removeAll { $0.id == id }
    }

    func clearChat(_ id: String) {
        generation += 1
        replying.remove(id)
        update(id) { $0.messages = [] }
    }

    func isSaved(_ message: Message) -> Bool {
        phrases.contains { $0.text == message.text && $0.translation == message.translation }
    }

    func toggleSaved(_ message: Message) {
        if isSaved(message) {
            phrases.removeAll { $0.text == message.text && $0.translation == message.translation }
        } else {
            let phrase = Phrase(text: message.text, translation: message.translation, language: AppLanguage.current.rawValue)
            phrases = Array(([phrase] + phrases).prefix(500))
        }
    }

    private func update(_ id: String, _ change: (inout Persona) -> Void) {
        guard let index = personas.firstIndex(where: { $0.id == id }) else { return }
        change(&personas[index])
    }

    private func updateMessage(_ id: String, _ messageID: UUID, _ change: (inout Message) -> Void) {
        update(id) { persona in
            guard let index = persona.messages.firstIndex(where: { $0.id == messageID }) else { return }
            change(&persona.messages[index])
        }
    }

    // MARK: 대화

    /// 전송할 수 없으면 이유를 돌려준다.
    func send(_ text: String, to id: String) -> String? {
        guard !replying.contains(id), let persona = persona(id) else { return nil }
        let result = limiter.register()
        UserDefaults.standard.set(limiter.day, forKey: "dailyDay")
        UserDefaults.standard.set(limiter.count, forKey: "dailyCount")
        switch result {
        case .tooFast: return L("메시지를 너무 빠르게 보내고 있어요. 잠시 후 다시 시도해주세요.")
        case .dailyLimit: return L("오늘의 대화 한도에 도달했어요. 내일 다시 이용해주세요.")
        case .ok: break
        }
        let message = Message(role: "user", text: String(text.prefix(500)))
        update(id) { $0.messages.append(message) }
        CheckIn.schedule(for: persona)
        translate(message.id, in: id)
        reply(to: id)
        return nil
    }

    func translate(_ messageID: UUID, in id: String) {
        guard let message = persona(id)?.messages.first(where: { $0.id == messageID }) else { return }
        let started = generation
        Task {
            let result = await translation(of: message.text)
            guard started == generation else { return }
            updateMessage(id, messageID) {
                $0.translation = result.translation
                $0.alternatives = result.alternatives
            }
        }
    }

    private func translation(of text: String) async -> Translation {
        let key = AppLanguage.current.rawValue + ":" + text
        if let cached = translationCache[key] { return cached }
        let result = await AIService.translate(text)
        if result != .failed { translationCache[key] = result }
        return result
    }

    /// 대화가 비어 있으면 첫 인사를, 아니면 마지막 메시지에 대한 답을 만든다.
    func reply(to id: String) {
        guard consented, !replying.contains(id), let persona = persona(id) else { return }
        replying.insert(id)
        let started = generation
        var turns = persona.messages.filter { $0.isError != true }
            .map { ChatTurn(role: $0.isUser ? "user" : "assistant", content: $0.text) }
        if turns.isEmpty {
            turns = [ChatTurn(role: "user", content: "Introduce yourself briefly in \(AppLanguage.current.name).")]
        }
        Task {
            var answer: Message
            do {
                let location = Preferences.location
                let weather = await AIService.weather(for: location)
                let text = try await AIService.complete(
                    system: AIService.systemPrompt(for: persona, location: location, weather: weather), turns: turns)
                if text.isEmpty {
                    answer = Message(role: "ai", text: L("응답을 받지 못했어요. 다시 시도해주세요"), isError: true)
                } else {
                    let result = await translation(of: text)
                    answer = Message(role: "ai", text: text, translation: result.translation, alternatives: result.alternatives)
                }
            } catch {
                answer = Message(role: "ai", text: AIError.message(for: error), isError: true)
            }
            guard started == generation else { return }
            replying.remove(id)
            update(id) { $0.messages.append(answer) }
        }
    }

    func retry(_ messageID: UUID, in id: String) {
        update(id) { $0.messages.removeAll { $0.id == messageID } }
        reply(to: id)
    }

    func receiveCheckIn(open personaId: String? = nil) {
        guard consented else { return }
        let due = CheckIn.takeDue()
        if let due { update(due.personaId) { $0.messages.append(Message(role: "ai", text: due.text)) } }
        if let personaId, persona(personaId) != nil { selection = personaId }
    }
}
