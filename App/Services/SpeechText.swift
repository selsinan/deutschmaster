import Foundation

enum SpeechText {
  static func german(_ source: String) -> String {
    prose(source)
      .replacingOccurrences(of: #"\bz\.\s*B\."#, with: "zum Beispiel", options: .regularExpression)
      .replacingOccurrences(of: #"\bd\.\s*h\."#, with: "das heißt", options: .regularExpression)
      .replacingOccurrences(of: #"\bbzw\."#, with: "beziehungsweise", options: .regularExpression)
      .replacingOccurrences(of: #"\b(\d{1,2}):00 Uhr\b"#, with: "$1 Uhr", options: .regularExpression)
      .replacingOccurrences(of: #"\b(\d{1,2}):(\d{2}) Uhr\b"#, with: "$1 Uhr $2", options: .regularExpression)
  }

  static func pause(after text: String) -> TimeInterval {
    switch text.last {
    case "?": return 0.48
    case "!": return 0.38
    default: return 0.32
    }
  }

  /// Undo PDF line wrapping without removing intentional hyphens or sentence boundaries.
  static func prose(_ source: String) -> String {
    source.replacingOccurrences(
      of: #"(?<=\p{L})[-\u00AD][ \t]*\r?\n[ \t]*(?=\p{Ll})"#,
      with: "", options: .regularExpression
    )
    .replacingOccurrences(of: "\u{00AD}", with: "")
    .replacingOccurrences(of: " · ", with: ", ")
    .split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
  }
}
