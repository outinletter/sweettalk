import SwiftUI

let supportEmail = "outinaddvalue@gmail.com"

struct LanguagePicker: View {
    var body: some View {
        Picker(selection: Binding(get: { AppLanguage.current }, set: { LanguageSettings.shared.select($0) })) {
            ForEach(AppLanguage.allCases, id: \.self) { Text(verbatim: $0.displayName).tag($0) }
        } label: {
            Label(L("언어"), systemImage: "globe")
        }
        .sensoryFeedback(.selection, trigger: AppLanguage.current)
    }
}

struct LegalLinks: View {
    var body: some View {
        NavigationLink(L("개인정보 처리방침")) { LegalView(name: "privacy", title: "개인정보 처리방침") }
        NavigationLink(L("이용약관")) { LegalView(name: "terms", title: "이용약관") }
        if let url = URL(string: "mailto:\(supportEmail)") {
            Link(L("문의하기"), destination: url)
        }
    }
}

struct LegalView: View {
    var name: String
    var title: String

    private var text: String {
        Bundle.main.url(forResource: "\(name)-\(AppLanguage.current.rawValue)", withExtension: "txt")
            .flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
    }

    var body: some View {
        ScrollView {
            Text(text)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
        .navigationTitle(L(title))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct ReportView: View {
    @Environment(\.dismiss) private var dismiss
    @State var text: String
    @State private var copied = false

    private var mailURL: URL? {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportEmail
        components.queryItems = [URLQueryItem(name: "subject", value: "SweetTalk report"), URLQueryItem(name: "body", value: text)]
        return components.url
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextEditor(text: $text)
                        .frame(minHeight: 120)
                        .accessibilityLabel(L("신고 문의"))
                } footer: {
                    Text(L("문제 내용을 확인한 뒤 이메일로 보내 주세요. 개인정보는 지워 주세요."))
                }
                Section {
                    if let mailURL {
                        Link(destination: mailURL) { Label(L("이메일로 신고 보내기"), systemImage: "envelope") }
                    }
                    Button(L("복사"), systemImage: copied ? "checkmark" : "doc.on.doc") {
                        UIPasteboard.general.string = text
                        copied = true
                    }
                    .sensoryFeedback(.success, trigger: copied)
                } footer: {
                    Text(verbatim: supportEmail).textSelection(.enabled)
                }
            }
            .skyBackground()
            .navigationTitle(L("신고 문의"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(L("닫기")) { dismiss() } }
            }
        }
    }
}
