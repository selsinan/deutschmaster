import Foundation

/// Reading order for the fingerprinted exam editions. Coordinates are PDF points
/// from the top left of the crop box, independent of screen size and zoom.
struct ExamReading {
  struct Word {
    let x: Double
    let y: Double
    let text: String
  }

  struct Block: Equatable {
    var label: String?
    var text: String
    var heading = false
    var title: String?
  }

  let exam: MockExam
  let page: Int

  // Exclude the running headers, marginal text and miniature sample answer sheets.
  // Read each article across its own columns before continuing with the next one.
  private func region(_ word: Word) -> Int? {
    let x = word.x
    let y = word.y
    guard (38...560).contains(x), (48...794).contains(y) else { return nil }
    func columns(_ start: Double, _ cuts: [Double]) -> Int {
      y < start ? 0 : 1 + cuts.filter { x >= $0 }.count
    }
    func articles(_ rows: [Double], split: Double) -> Int {
      2 * rows.filter { y >= $0 }.count + (x >= split ? 1 : 0)
    }
    switch (exam, page) {
    case (.dtb, 9): return x < 480 ? 0 : nil  // repeated "mehr …" links
    case (.dtb, 13): return [105, 195, 287, 380, 472, 550].filter { y >= Double($0) }.count
    case (.dtb, 15): return columns(400, [295])
    case (.dtb, 17): return y < 390 ? 0 : nil
    case (.dtb, 20): return columns(172, [225])
    case (.dtb, 22), (.dtb, 25): return y < 400 ? 0 : nil
    case (.dtb, 23): return columns(560, [210, 350])
    case (.dtb, 24): return columns(560, [295])
    case (.general, 8): return columns(600, [309])
    case (.general, 9): return articles([232, 432, 655], split: 304)
    case (.general, 10): return y < 130 ? 0 : 1 + articles([451], split: 302)
    case (.general, 13): return articles([260, 505], split: 302)
    case (.general, 14): return articles([268, 490], split: 297)
    case (.general, 15): return columns(545, [159, 280, 386])
    case (.general, 16): return columns(650, [220, 400])
    case (.plus, 24): return columns(540, [160, 283, 403])
    case (.plus, 25): return columns(610, [142, 242, 337, 438])
    default: return 0
    }
  }

  func blocks(from words: [Word]) -> [Block] {
    var regions: [Int: [Word]] = [:]
    for word in words {
      if let index = region(word) { regions[index, default: []].append(word) }
    }
    var result: [Block] = []
    for index in regions.keys.sorted() {
      var rows: [[Word]] = []
      for word in (regions[index] ?? []).sorted(by: { $0.y < $1.y }) {
        if let first = rows.last?.first, word.y - first.y < 5 {
          rows[rows.count - 1].append(word)
        } else {
          rows.append([word])
        }
      }
      // The letters on the forum page are vertically centred beside each post.
      if exam == .dtb, page == 13, index > 0 {
        let marker = rows.flatMap { $0 }.filter { $0.x < 115 }
        rows = rows.map { $0.filter { $0.x >= 115 } }.filter { !$0.isEmpty }
        if !rows.isEmpty { rows[0] += marker }
      }
      var lastY: Double?
      for row in rows {
        let sorted = row.sorted { $0.x < $1.x }
        guard let first = sorted.first else { continue }
        let continuesColumn =
          exam == .general
          && ((page == 8 && index == 2)
            || (page == 9 && index % 2 == 1) || (page == 10 && index % 2 == 0 && index > 0))
        let gap = lastY.map { first.y - $0 } ?? (continuesColumn ? 0 : 100)
        lastY = first.y
        let label = marker(first)
        let content = sorted.dropFirst(label == nil ? 0 : 1)
        var line = ""
        let tracked = content.count > 6 && content.allSatisfy { $0.text.count == 1 }
        var previousX: Double?
        for word in content {
          if let previousX, !tracked || word.x - previousX > 12 { line += " " }
          line += word.text.filter { $0.asciiValue.map { $0 >= 32 } ?? true }
          previousX = word.x
        }
        line = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.isEmpty || label != nil else { continue }
        let heading =
          label == nil
          && (line.hasPrefix("Teil ") || line.hasPrefix("TOP ")
            || line.hasPrefix("Text ") || line.hasPrefix("Thema ")
            || line.contains(" Teil ") && line.count < 45
            || [
              "Lesen und Schreiben", "Hören und Schreiben", "Schreiben",
              "Schriftliche Prüfung", "Mündliche Prüfung",
            ].contains(line))
        if exam == .dtb, [9, 13].contains(page), let label {
          result.append(Block(label: label, text: "", title: line))
          continue
        }
        let previous = result.last
        if label != nil || heading || previous == nil || previous?.heading == true
          || line.hasPrefix("•")
          || (gap > 19 && previous?.text.isEmpty == false)
          || (previous?.text.count ?? 0 > 380 && previous?.text.last == ".")
        {
          result.append(Block(label: label, text: line, heading: heading))
        } else {
          let i = result.count - 1
          if result[i].text.hasSuffix("\u{00ad}") {
            result[i].text.removeLast()
          } else if result[i].text.hasSuffix("-"), line.first?.isLowercase == true,
            !line.hasPrefix("und "), !line.hasPrefix("oder ")
          {
            result[i].text.removeLast()
          } else if !result[i].text.isEmpty
            && (!result[i].text.hasSuffix("-")
              || line.hasPrefix("und ") || line.hasPrefix("oder "))
          {
            result[i].text += " "
          }
          result[i].text += line
        }
      }
    }
    return result.map {
      var block = $0
      block.text = block.text.replacingOccurrences(of: "\u{00ad}", with: "")
      return block
    }
  }

  private func marker(_ first: Word) -> String? {
    let token = first.text.trimmingCharacters(in: .controlCharacters)
    if token.count == 1, ("a"..."o").contains(token) { return token }
    guard let n = Int(token), (1...60).contains(n) else { return nil }
    switch (exam, page) {
    case (.dtb, 9), (.general, 13...14): return nil
    case (.general, 8...9) where first.x > 74: return nil
    case (.dtb, 23...24) where first.y < 560: return nil
    case (.general, 15) where first.y < 545: return nil
    case (.general, 16) where first.y < 650: return nil
    case (.plus, 24) where first.y < 540: return nil
    case (.plus, 25) where first.y < 610: return nil
    default: break
    }
    return token
  }
}
