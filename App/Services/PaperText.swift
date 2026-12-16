#if canImport(PDFKit)
  import Foundation
  import PDFKit

  @MainActor
  extension ExamReading {
    // PDFKit indexes characters in UTF-16. Keep the approved page only, with no
    // extracted text persisted or sent to a service. Read once per page turn.
    func read(_ source: PDFPage) -> [Block] {
      guard let string = source.string, source.rotation == 0 else { return [] }
      let text = string as NSString
      let crop = source.bounds(for: .cropBox)
      guard text.length == source.numberOfCharacters,
        let tokens = try? NSRegularExpression(pattern: #"\S+"#)
      else { return readLines(source) }
      var words: [Word] = []
      for match in tokens.matches(in: string, range: NSRange(location: 0, length: text.length)) {
        let rect = source.characterBounds(at: match.range.location)
        guard !rect.isNull, !rect.isEmpty else { continue }
        words.append(
          Word(
            x: rect.minX - crop.minX, y: crop.maxY - rect.midY,
            text: text.substring(with: match.range)))
      }
      let output = blocks(from: words)
      if output.isEmpty
        || (exam == .dtb && page == 8 && output.compactMap(\.label) != ["1", "2", "3", "4", "5"])
      {
        return readLines(source)
      }
      return output
    }

    // Some PDFKit versions normalize whitespace in page.string, changing the
    // UTF-16 offsets. Use the actual selection geometry in that case.
    private func readLines(_ source: PDFPage) -> [Block] {
      let crop = source.bounds(for: .cropBox)
      let lines = source.selection(for: crop)?.selectionsByLine() ?? []
      var words: [Word] = []
      for line in lines {
        let rect = line.bounds(for: source)
        let pieces = (line.string ?? "").split(whereSeparator: \.isWhitespace)
        for (i, piece) in pieces.enumerated() {
          let x = rect.minX - crop.minX + rect.width * CGFloat(i) / CGFloat(pieces.count)
          words.append(Word(x: x, y: crop.maxY - rect.midY, text: String(piece)))
        }
      }
      return blocks(from: words)
    }
  }
#endif
