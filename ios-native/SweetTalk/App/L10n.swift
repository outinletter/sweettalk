import Foundation

/// 문자열 카탈로그(Localizable.xcstrings)의 키는 한국어 원문이다.
func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }

/// 대화 언어는 iOS의 앱별 언어 설정을 따른다.
enum AppLanguage: String {
    case ko, en, ja, zhCN = "zh-CN"

    static var current: AppLanguage {
        let code = Bundle.main.preferredLocalizations.first ?? "en"
        if code.hasPrefix("zh") { return .zhCN }
        return AppLanguage(rawValue: String(code.prefix(2))) ?? .en
    }
    var name: String {
        switch self {
        case .ko: "Korean"
        case .en: "English"
        case .ja: "Japanese"
        case .zhCN: "Simplified Chinese"
        }
    }
    var translationName: String { self == .en ? "Korean" : "English" }
    var locale: Locale { Locale(identifier: self == .zhCN ? "zh-Hans" : rawValue) }
}
