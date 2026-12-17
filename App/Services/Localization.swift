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
