import Foundation

// SwiftUI resolves literal labels through the environment locale. Resolve runtime
// keys (including alerts, UIKit actions and exam labels) against the same bundle.
func L(_ key: String, _ values: Any...) -> String {
  let language = (UserDefaults.standard.string(forKey: "translation") ?? "TR").lowercased()
  let bundle = Bundle.main.path(forResource: language, ofType: "lproj").flatMap { Bundle(path: $0) }
  let text = bundle?.localizedString(forKey: key, value: key, table: nil) ?? key
  guard !values.isEmpty else { return text }
  // Substitute only in the template. Values, including users' text, are literal.
  return text.split(separator: "{", omittingEmptySubsequences: false).enumerated().map { n, part in
    guard n > 0 else { return String(part) }
    guard let end = part.firstIndex(of: "}"), let i = Int(part[..<end]), values.indices.contains(i)
    else { return "{" + part }
    return String(describing: values[i]) + String(part[part.index(after: end)...])
  }.joined()
}

/// Only localize the display label. German titles still identify drafts, archives and daily items.
func topicTitle(_ original: String) -> String {
  let parts = original.components(separatedBy: " · ")
  let numbered = parts.count == 2 && Int(parts[1]) != nil
  let key = "topic." + (numbered ? parts[0] : original)
  let title = L(key)
  guard title != key else { return original }
  return numbered ? title + " · " + parts[1] : title
}

func welcomeName(_ nickname: String, language: String) -> String {
  let locale = Locale(identifier: language.lowercased())
  return String(nickname.prefix(1)).uppercased(with: locale) + nickname.dropFirst()
}
