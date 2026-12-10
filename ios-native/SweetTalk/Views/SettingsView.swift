import SwiftUI
import UniformTypeIdentifiers

private struct BackupDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var data: Data
    init(data: Data) { self.data = data }
    init(configuration: ReadConfiguration) throws { data = configuration.file.regularFileContents ?? Data() }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper { FileWrapper(regularFileWithContents: data) }
}

struct SettingsView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    @State private var weather = Preferences.weatherEnabled
    @State private var location = Preferences.location
    @State private var checkIn = CheckIn.enabled
    @State private var permissionDenied = false
    @State private var exporting: BackupDocument?
    @State private var importing = false
    @State private var pendingImport: Data?
    @State private var importFailed = false
    @State private var exportFailed = false
    @State private var confirmClear = false
    @State private var confirmRevoke = false
    @State private var confirmDelete = false
    @AppStorage("lastExport") private var lastExport = 0.0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button(L("언어"), systemImage: "globe") {
                        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                    }
                } footer: {
                    Text(L("iOS 설정에서 앱 언어를 바꾸면 대화 언어도 함께 바뀝니다. 글자 크기는 iOS 텍스트 크기 설정을 따릅니다."))
                }
                if store.consented {
                    chatSections
                    dataSection
                }
                Section {
                    LegalLinks()
                }
                Section {
                    if store.consented {
                        Button(L("외부 데이터 전송 동의 철회")) { confirmRevoke = true }
                            .confirmationDialog(L("외부 데이터 전송 동의 철회"), isPresented: $confirmRevoke, titleVisibility: .visible) {
                                Button(L("동의 철회"), role: .destructive) { store.revokeConsent(); dismiss() }
                            }
                    }
                    Button(L("모든 기기 데이터 삭제"), role: .destructive) { confirmDelete = true }
                        .confirmationDialog(L("정말 삭제할까요? 되돌릴 수 없어요."), isPresented: $confirmDelete, titleVisibility: .visible) {
                            Button(L("삭제하기"), role: .destructive) { store.deleteAll(); lastExport = 0; dismiss() }
                        }
                }
            }
            .navigationTitle(L("환경설정"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(L("완료")) { dismiss() } }
            }
            .onDisappear { Preferences.location = String(location.prefix(200)) }
        }
    }

    @ViewBuilder private var chatSections: some View {
        Section {
            NavigationLink(L("저장한 표현 복습")) { PhraseBookView() }
            if let id = store.selection, store.persona(id) != nil {
                Button(L("대화 내용 전체 삭제"), role: .destructive) { confirmClear = true }
                    .confirmationDialog(L("정말 삭제할까요? 되돌릴 수 없어요."), isPresented: $confirmClear, titleVisibility: .visible) {
                        Button(L("삭제하기"), role: .destructive) { store.clearChat(id); dismiss() }
                    }
            }
        }
        Section {
            Toggle(L("날씨 및 위치 사용 (선택)"), isOn: $weather)
                .onChange(of: weather) { _, value in Preferences.weatherEnabled = value }
            if weather {
                TextField(L("예: 서울 강남구, 제주도..."), text: $location)
                    .textContentType(.addressCity)
                    .submitLabel(.done)
                    .onChange(of: location) { _, value in Preferences.location = String(value.prefix(200)) }
            }
        } footer: {
            Text(L("위치를 입력하면 AI가 시간과 장소에 맞는 대화를 해줘요."))
        }
        if !store.personas.isEmpty {
            Section {
                Toggle(L("4일 동안 대화가 없으면 안부 메시지 받기"), isOn: Binding(get: { checkIn }, set: setCheckIn))
                if permissionDenied {
                    Button(L("아이폰 설정에서 SweetTalk 알림을 허용해 주세요.")) {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
                    }
                }
            } footer: {
                Text(L("마지막으로 대화한 친구가 한 번만 안부를 보내요. 새 대화를 보내면 4일을 다시 계산해요."))
            }
        }
    }

    private var dataSection: some View {
        Section {
            Button(L("백업 내보내기"), systemImage: "square.and.arrow.up") {
                do { exporting = BackupDocument(data: try store.backupData()) } catch { exportFailed = true }
            }
            .disabled(store.personas.isEmpty)
            .fileExporter(isPresented: Binding(get: { exporting != nil }, set: { if !$0 { exporting = nil } }),
                          document: exporting, contentType: .json,
                          defaultFilename: "sweettalk-backup-\(Date().formatted(.iso8601.year().month().day()))") { result in
                switch result {
                case .success: lastExport = Date().timeIntervalSince1970
                case .failure: exportFailed = true
                }
            }
            .alert(L("백업을 완료하지 못했어요. 다시 시도해주세요."), isPresented: $exportFailed) {
                Button(L("확인"), role: .cancel) {}
            }
            Button(L("백업 가져오기"), systemImage: "square.and.arrow.down") { importing = true }
                .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { read($0) }
                .alert(L("백업 파일을 읽을 수 없어요. 형식을 확인해주세요."), isPresented: $importFailed) {
                    Button(L("확인"), role: .cancel) {}
                }
                .confirmationDialog(L("현재 대화와 저장한 표현을 백업 내용으로 바꿀까요?"),
                                    isPresented: Binding(get: { pendingImport != nil }, set: { if !$0 { pendingImport = nil } }),
                                    titleVisibility: .visible, presenting: pendingImport) { data in
                    Button(L("바꾸기"), role: .destructive) {
                        do { try store.restore(data); checkIn = false } catch { importFailed = true }
                    }
                }
        } footer: {
            Text(L("대화는 이 기기에만 저장돼요. 앱 삭제·기기 변경 전에 백업 내보내기로 저장해두세요.")
                 + (lastExport > 0 ? "\n\(L("마지막 백업")): \(Date(timeIntervalSince1970: lastExport).formatted(date: .abbreviated, time: .shortened))" : ""))
        }
    }

    private func read(_ result: Result<URL, Error>) {
        guard case let .success(url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), (try? Backup.decode(data)) != nil else {
            importFailed = true
            return
        }
        pendingImport = data
    }

    private func setCheckIn(_ value: Bool) {
        permissionDenied = false
        guard value else {
            CheckIn.cancel()
            checkIn = false
            return
        }
        guard let persona = store.selection.flatMap(store.persona) ?? store.personas.last else { return }
        checkIn = true
        Task {
            let granted = await CheckIn.enable(for: persona)
            checkIn = granted
            permissionDenied = !granted
        }
    }
}
