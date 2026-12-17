import SwiftUI

struct ChatView: View {
    @Environment(AppStore.self) private var store
    var personaID: String
    @State private var input = ""
    @State private var notice = ""
    @State private var hidden: Set<UUID> = []
    @State private var report: ReportTarget?
    @State private var showEditor = false
    @State private var showPractice = false
    @State private var confirmClear = false
    @State private var enteredAt: Date?
    @Environment(\.scenePhase) private var scenePhase
    @State private var sent = 0
    @FocusState private var inputFocused: Bool

    private var messages: [Message] { store.persona(personaID)?.messages ?? [] }
    private var replying: Bool { store.replying.contains(personaID) }
    private var canSend: Bool { !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !replying }

    var body: some View {
        let persona = store.persona(personaID)
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages) { message in
                        if hidden.contains(message.id) {
                            HStack {
                                Text(L("숨긴 AI 응답")).foregroundStyle(.secondary)
                                Button(L("다시 표시")) { hidden.remove(message.id) }.frame(minHeight: 44)
                                Spacer()
                            }
                        } else {
                            MessageBubble(message: message, personaID: personaID,
                                          onReport: { report = ReportTarget(text: message.text) },
                                          onHide: { hidden.insert(message.id) })
                        }
                    }
                    if replying { TypingBubble() }
                    Color.clear.frame(height: 1).id("bottom")
                }
                .padding()
            }
            .defaultScrollAnchor(.bottom)
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: messages.count) { withAnimation { proxy.scrollTo("bottom", anchor: .bottom) } }
            .onChange(of: replying) { withAnimation { proxy.scrollTo("bottom", anchor: .bottom) } }
        }
        .background { SkyBackground() }
        .safeAreaInset(edge: .top, spacing: 0) {
            if !store.isOnline {
                Label(L("오프라인 상태입니다. 네트워크 연결을 확인해주세요."), systemImage: "wifi.slash")
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(.bar)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { inputBar(persona?.name ?? "") }
        .navigationTitle("\(persona?.name ?? "") · AI")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(L("편집"), systemImage: "person.crop.circle") { showEditor = true }
                    Button(L("대화 내용 전체 삭제"), systemImage: "trash", role: .destructive) { confirmClear = true }
                } label: {
                    // 시스템이 원형 배경을 그리므로 원 없는 기호를 쓴다.
                    Label(L("더 보기"), systemImage: "ellipsis")
                }
            }
        }
        .sheet(isPresented: $showEditor) {
            if let persona {
                PersonaEditorView(persona: persona) { edited in
                    var latest = edited
                    latest.messages = store.persona(personaID)?.messages ?? edited.messages
                    store.upsert(latest)
                }
            }
        }
        .sheet(isPresented: $showPractice) {
            PracticeView(showsScenarios: false) { input = String($0.prefix(500)); inputFocused = true }
                .presentationDetents([.medium, .large])
        }
        .sheet(item: $report) { ReportView(text: String($0.text.prefix(2000))) }
        .sensoryFeedback(.impact(weight: .light), trigger: sent)
        .sensoryFeedback(.warning, trigger: notice) { _, new in !new.isEmpty }
        .confirmationDialog(L("정말 삭제할까요? 되돌릴 수 없어요."), isPresented: $confirmClear, titleVisibility: .visible) {
            Button(L("삭제하기"), role: .destructive) { store.clearChat(personaID); store.reply(to: personaID) }
        }
        .task {
            if messages.isEmpty { store.reply(to: personaID) }
        }
        .onAppear {
            enteredAt = Date()
            if let draft = store.draft {
                input = String(draft.prefix(500))
                store.draft = nil
                inputFocused = true
            }
        }
        .onDisappear { recordTime() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { enteredAt = Date() } else { recordTime() }
        }
    }

    private func inputBar(_ name: String) -> some View {
        VStack(alignment: .trailing, spacing: 4) {
            if !notice.isEmpty {
                Text(notice).font(.footnote).foregroundStyle(.red).frame(maxWidth: .infinity)
            }
            HStack(alignment: .bottom, spacing: 8) {
                // 연습 문장은 입력창에 채워지므로 입력창 옆에 둔다.
                Menu {
                    ForEach(PracticeView.scenarios, id: \.text) { scenario in
                        Button(L(scenario.title), systemImage: scenario.icon) {
                            input = String(L(scenario.text).prefix(500))
                            inputFocused = true
                        }
                    }
                    Divider()
                    Button(L("저장한 표현 복습…"), systemImage: "star") { showPractice = true }
                } label: {
                    Image(systemName: "text.bubble")
                        .font(.system(size: 22))
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .menuOrder(.fixed)
                .foregroundStyle(Color("AccentColor"))
                .accessibilityLabel(L("연습"))
                TextField("\(name) · \(L("메시지"))", text: $input, axis: .vertical)
                    .lineLimit(1...5)
                    .focused($inputFocused)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 20))
                    .onChange(of: input) { _, value in
                        notice = ""
                        if value.count > 500 { input = String(value.prefix(500)) }
                    }
                if inputFocused {
                    Button { inputFocused = false } label: {
                        Image(systemName: "keyboard.chevron.compact.down")
                            .font(.system(size: 20))
                            .frame(width: 44, height: 44)
                            .contentShape(.rect)
                    }
                    .foregroundStyle(.secondary)
                    .accessibilityLabel(L("키보드 닫기"))
                }
                Button(action: send) {
                    Image(systemName: "arrow.up.circle.fill").font(.system(size: 32))
                }
                .frame(minWidth: 44, minHeight: 44)
                .disabled(!canSend)
                .keyboardShortcut(.return, modifiers: .command)
                .accessibilityLabel(L("전송"))
            }
            if input.count > 400 {
                Text("\(input.count)/500").font(.caption).foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    /// 대화 화면에 머문 시간을 학습 시간으로 기록한다(한 번에 최대 30분).
    private func recordTime() {
        guard let start = enteredAt else { return }
        enteredAt = nil
        store.study.add(seconds: min(Int(Date().timeIntervalSince(start)), 1800))
    }

    private func send() {
        guard canSend else { return }
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if let problem = store.send(text, to: personaID) {
            notice = problem
        } else {
            input = ""
            sent += 1
        }
    }
}

struct ReportTarget: Identifiable {
    let id = UUID()
    var text: String
}

/// 상대가 입력 중일 때 보이는 말풍선(점 세 개가 차례로 움직인다).
private struct TypingBubble: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack {
            TimelineView(.animation(minimumInterval: 0.1, paused: reduceMotion)) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { index in
                        let phase = reduceMotion ? 0.5 : (sin((t - Double(index) * 0.2) * 5) + 1) / 2
                        Circle()
                            .fill(Color.secondary)
                            .frame(width: 8, height: 8)
                            .opacity(0.35 + 0.65 * phase)
                            .offset(y: reduceMotion ? 0 : -3 * phase)
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: 40)
            .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 18))
            Spacer(minLength: 48)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L("답장을 쓰는 중…"))
    }
}

private struct MessageBubble: View {
    @Environment(AppStore.self) private var store
    var message: Message
    var personaID: String
    var onReport: () -> Void
    var onHide: () -> Void
    @State private var showTranslation = true
    @State private var confirmDelete = false

    private var mine: Bool { message.isUser }
    private var secondary: Color { mine ? .white.opacity(0.85) : .secondary }

    var body: some View {
        HStack {
            if mine { Spacer(minLength: 48) }
            VStack(alignment: .leading, spacing: 8) {
                Text(message.text).textSelection(.enabled)
                if message.isError == true {
                    Button(L("다시 시도"), systemImage: "arrow.clockwise") { store.retry(message.id, in: personaID) }
                        .buttonStyle(.bordered)
                        .disabled(store.replying.contains(personaID))
                }
                if !message.translation.isEmpty || !mine { actions }
                if !message.translation.isEmpty, showTranslation { translation }
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, mine && message.translation.isEmpty || showTranslation && !message.translation.isEmpty ? 10 : 0)
            .foregroundStyle(mine ? Color.white : Color.primary)
            .background(mine ? Color("Teal") : Color(.secondarySystemGroupedBackground),
                        in: .rect(cornerRadius: 18))
            .contextMenu {
                Button(L("복사"), systemImage: "doc.on.doc") { UIPasteboard.general.string = message.text }
                Button(L("메시지 삭제"), systemImage: "trash", role: .destructive) { confirmDelete = true }
            }
            .confirmationDialog(L("이 메시지를 삭제할까요? 되돌릴 수 없어요."), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(L("삭제하기"), role: .destructive) { store.deleteMessage(message.id, in: personaID) }
            }
            if !mine { Spacer(minLength: 48) }
        }
    }

    private var translationCode: String {
        (TextLanguage.code(of: message.translation) ?? (AppLanguage.current == .en ? "ko" : "en")).uppercased()
    }

    /// 번역 접기·저장·더 보기를 한 줄에 둔다.
    private var actions: some View {
        HStack(spacing: 8) {
            if !message.translation.isEmpty {
                Button {
                    showTranslation.toggle()
                } label: {
                    Label(message.translationFailed ? L("번역") : translationCode,
                          systemImage: showTranslation ? "chevron.down" : "chevron.right")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel(L(showTranslation ? "번역 접기" : "번역 펼치기"))
                if !message.translationFailed {
                    Button {
                        store.toggleSaved(message)
                    } label: {
                        Image(systemName: store.isSaved(message) ? "star.fill" : "star")
                            .foregroundStyle(store.isSaved(message) ? (mine ? Color("Sunny") : Color("Pink")) : secondary)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(L("표현 저장"))
                    .accessibilityAddTraits(store.isSaved(message) ? .isSelected : [])
                    .sensoryFeedback(.success, trigger: store.isSaved(message)) { _, saved in saved }
                }
            }
            if !mine {
                Menu {
                    Button(L("복사"), systemImage: "doc.on.doc") { UIPasteboard.general.string = message.text }
                    Button(L("숨기기"), systemImage: "eye.slash", action: onHide)
                    Button(L("메시지 삭제"), systemImage: "trash", role: .destructive) { confirmDelete = true }
                    Button(L("응답 신고"), systemImage: "exclamationmark.bubble", role: .destructive, action: onReport)
                } label: {
                    Image(systemName: "ellipsis")
                        .frame(width: 44, height: 44)
                        .contentShape(.rect)
                }
                .accessibilityLabel(L("응답 신고 및 더 보기"))
            }
        }
        .buttonStyle(.borderless)
        .font(.subheadline.weight(.semibold))
        .tint(secondary)
        .foregroundStyle(secondary)
    }

    @ViewBuilder private var translation: some View {
            if message.translationFailed {
                Text(L("번역에 실패했어요")).font(.subheadline)
                Button(L("다시 시도")) { store.translate(message.id, in: personaID) }
                    .buttonStyle(.bordered)
            } else {
                Text(message.translation).textSelection(.enabled)
                if let alternative = message.alternatives.first {
                    Text(L("다른 표현:")).font(.caption).foregroundStyle(secondary)
                    Text(alternative).italic().foregroundStyle(secondary).textSelection(.enabled)
                }
            }
    }
}
