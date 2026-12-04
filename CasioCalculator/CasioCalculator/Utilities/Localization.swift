import Foundation

enum AppLanguage: String, CaseIterable {
    case en = "EN"
    case zh = "中文"

    static var defaultFromBundle: AppLanguage {
        if let lang = Bundle.main.object(forInfoDictionaryKey: "CasioDefaultLanguage") as? String,
           lang.lowercased() == "en" {
            return .en
        }
        if let lang = Bundle.main.object(forInfoDictionaryKey: "CasioDefaultLanguage") as? String,
           lang.lowercased() == "zh" {
            return .zh
        }
        return .zh
    }
}

struct L10n {
    static let appVersion = "0.1-pre-release"

    static func text(_ en: String, _ zh: String, lang: AppLanguage) -> String {
        lang == .en ? en : zh
    }
}
