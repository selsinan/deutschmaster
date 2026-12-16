#if canImport(PDFKit)
  import Foundation
  import PDFKit

  @MainActor
  extension ExamReading {
    func read(_ source: PDFPage) -> [Block] {
      guard source.rotation == 0 else { return [] }
      let crop = source.bounds(for: .cropBox)
      if exam == .dtb && page == 9 {
        return articleBlocks { center, count in
          // The article text starts at x=80. Keep the letter and the link out.
          let y = crop.maxY - center
          let rect = CGRect(x: crop.minX + 74, y: y - 4, width: 404, height: 8)
          let line = source.selection(for: rect)?.string ?? ""
          if Self.letterCount(line) == count { return line }
          return source.selection(from: CGPoint(x: rect.minX, y: y),
                                  to: CGPoint(x: rect.maxX, y: y))?.string
        }
      }

      // Never associate offsets of page.string with PDF glyph indices. PDFKit
      // can insert whitespace or expand ligatures independently of those indices.
      let area = crop.insetBy(dx: 37, dy: 45)
      let lines = source.selection(for: area)?.selectionsByLine() ?? []
      var words: [Word] = []
      for line in lines {
        let bounds = line.bounds(for: source)
        guard !bounds.isEmpty, !bounds.isNull, let raw = line.string else { continue }
        let pieces = raw.split(whereSeparator: \.isWhitespace)
        // Keep the entire run in the same column at the selection's true origin.
        for (i, piece) in pieces.enumerated() {
          words.append(Word(x: bounds.minX - crop.minX + Double(i) * 0.001,
                            y: crop.maxY - bounds.midY, text: String(piece)))
        }
      }
      let output = blocks(from: words)
      if exam == .dtb && page == 8 && output.compactMap(\.label) != ["1","2","3","4","5"] {
        return []
      }
      return output
    }
  }
#endif
