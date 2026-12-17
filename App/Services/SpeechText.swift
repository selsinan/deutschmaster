import Foundation

enum SpeechText {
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
