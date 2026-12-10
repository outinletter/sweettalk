import Foundation
import Observation

/// 문자열 카탈로그(Localizable.xcstrings)의 키는 한국어 원문이다.
/// 선택한 언어의 lproj에서 읽으므로 앱을 다시 켜지 않아도 바뀐다.
func L(_ key: String) -> String {
    LanguageSettings.shared.bundle.localizedString(forKey: key, value: key, table: nil)
}

/// 앱에서 고른 언어. iOS의 앱별 언어 설정과 같은 값(AppleLanguages)을 쓴다.
@Observable
final class LanguageSettings {
    static let shared = LanguageSettings()
    private(set) var current: AppLanguage
    private(set) var bundle: Bundle

    private init() {
        let preferred = Bundle.preferredLocalizations(
            from: AppLanguage.allCases.map(\.localization),
            forPreferences: UserDefaults.standard.stringArray(forKey: "AppleLanguages") ?? Locale.preferredLanguages
        ).first
        let language = AppLanguage.allCases.first { $0.localization == preferred } ?? .en
        current = language
        bundle = Self.bundle(for: language)
    }

    func select(_ language: AppLanguage) {
        UserDefaults.standard.set([language.localization], forKey: "AppleLanguages")
        bundle = Self.bundle(for: language)
        current = language
    }

    private static func bundle(for language: AppLanguage) -> Bundle {
        Bundle.main.path(forResource: language.localization, ofType: "lproj").flatMap(Bundle.init(path:)) ?? .main
    }
}

enum AppLanguage: String, CaseIterable {
    case ko, en, ja, zhCN = "zh-CN"

    static var current: AppLanguage { LanguageSettings.shared.current }
    var localization: String { self == .zhCN ? "zh-Hans" : rawValue }
    /// 언어 목록에는 각 언어의 자체 이름을 보여준다.
    var displayName: String {
        switch self {
        case .ko: "한국어"
        case .en: "English"
        case .ja: "日本語"
        case .zhCN: "简体中文"
        }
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
    var locale: Locale { Locale(identifier: localization) }
}
