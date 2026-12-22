import Foundation

enum Language {
  static let key = "useEnglish"
  static func initial(defaults: UserDefaults, preferred: [String]) -> Bool {
    if let saved = defaults.object(forKey: key) as? Bool { return saved }
    // Existing installations used Russian even on an English Mac.
    if defaults.object(forKey: "options") != nil { return false }
    return preferred.first?.split(separator: "-").first == "en"
  }
  static var english = false
}

func L(_ ru: String, _ en: String) -> String {
  Language.english ? en : ru
}
