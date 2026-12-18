import Foundation

#if canImport(PDFKit)
  import PDFKit
#endif

struct WordListFiles {
  let folder: URL
  static let shared = WordListFiles(
    folder: FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
      .appendingPathComponent("WordLists"))
  func pdf(_ source: WordList) -> URL {
    folder.appendingPathComponent(source.url.lastPathComponent)
  }
  func records(_ source: WordList) -> URL { pdf(source).appendingPathExtension("json") }
  private func excludeFromBackup() {
    #if os(iOS)
      var directory = folder
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try? directory.setResourceValues(values)
    #endif
  }

  func read() -> WordCollection {
    excludeFromBackup()
    var lists = [WordList: [WordEntry]]()
    for source in WordList.allCases {
      #if canImport(PDFKit)
        // Rebuild older alphabetic tables once from the original on-device PDF.
        if (source == .a1 || source == .b1),
          FileManager.default.fileExists(atPath: pdf(source).path),
          !FileManager.default.fileExists(atPath: records(source).appendingPathExtension("v2").path)
        {
          try? ingest(pdf(source), source: source)
        }
      #endif
      guard let data = try? Data(contentsOf: records(source)),
        let entries = try? JSONDecoder().decode([WordEntry].self, from: data), !entries.isEmpty
      else { continue }
      let valid = entries.filter { WordTable.isHeadword($0.word) }
      if !valid.isEmpty { lists[source] = valid }
    }
    return WordCollection(lists)
  }

  func save(_ entries: [WordEntry], source: WordList) throws {
    guard !entries.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    excludeFromBackup()
    try JSONEncoder().encode(entries).write(to: records(source), options: .atomic)
  }

  #if canImport(PDFKit)
    func download(_ source: WordList) async throws {
      let (url, response) = try await URLSession.shared.download(from: source.url)
      defer { try? FileManager.default.removeItem(at: url) }
      guard (response as? HTTPURLResponse)?.statusCode == 200 else {
        throw URLError(.badServerResponse)
      }
      try ingest(url, source: source)
    }

    // PDFKit can return a whole row as one line. Split at the physical column gap
    // only if PDF character offsets agree with the extracted UTF-16 text.
    private func tableCells(_ page: PDFPage, box: CGRect) -> [WordTable.Cell] {
      guard let string = page.string else { return [] }
      let text = string as NSString
      var cells = [WordTable.Cell]()
      if text.length == page.numberOfCharacters {
        var start: Int?
        var last = 0
        var bounds = CGRect.null
        func flush() {
          guard let first = start else { return }
          let value = text.substring(with: NSRange(location: first, length: last - first + 1))
          cells.append(
            .init(
              x: (bounds.minX - box.minX) / box.width, y: (box.maxY - bounds.midY) / box.height,
              text: value))
          start = nil
          bounds = .null
        }
        for i in 0..<text.length {
          let c = text.character(at: i)
          if c == 10 || c == 13 || c == 9 {
            flush()
            continue
          }
          if c == 32 || c == 160 { continue }
          let rect = page.characterBounds(at: i)
          guard !rect.isEmpty, rect.intersects(box) else { continue }
          if start != nil
            && (abs(bounds.midY - rect.midY) > 4 || rect.minX - bounds.maxX > 10
              || rect.maxX < bounds.maxX - 2)
          {
            flush()
          }
          if start == nil { start = i }
          bounds = bounds.union(rect)
          last = i
        }
        flush()
      }
      if !cells.isEmpty { return cells }
      return (page.selection(for: box)?.selectionsByLine() ?? []).compactMap { line in
        let rect = line.bounds(for: page)
        guard let text = line.string, !rect.isEmpty else { return nil }
        return WordTable.Cell(
          x: (rect.minX - box.minX) / box.width, y: (box.maxY - rect.midY) / box.height, text: text)
      }
    }

    // PDFKit can interleave the text runs of adjacent columns. Read glyphs
    // in physical order and split only at a visible gap between columns.
    private func alphabeticCells(_ page: PDFPage, box: CGRect) -> [WordTable.Cell] {
      guard let string = page.string, string.utf16.count == page.numberOfCharacters else {
        return tableCells(page, box: box)
      }
      let text = string as NSString
      var glyphs: [(rect: CGRect, value: String)] = []
      for i in 0..<text.length {
        let rect = page.characterBounds(at: i)
        guard !rect.isEmpty, rect.intersects(box) else { continue }
        let value = text.substring(with: NSRange(location: i, length: 1))
        if !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
          glyphs.append((rect, value))
        }
      }
      var cells = [WordTable.Cell]()
      let ordered = glyphs.sorted { $0.rect.midY > $1.rect.midY }
      var start = 0
      while start < ordered.count {
        let y = ordered[start].rect.midY
        var end = start + 1
        while end < ordered.count && y - ordered[end].rect.midY < 3 { end += 1 }
        var bounds = CGRect.null
        var word = ""
        func flush() {
          guard !word.isEmpty else { return }
          cells.append(.init(x: (bounds.minX - box.minX) / box.width,
            y: (box.maxY - y) / box.height, text: word))
          word = ""
          bounds = .null
        }
        for glyph in ordered[start..<end].sorted(by: { $0.rect.minX < $1.rect.minX }) {
          if !bounds.isNull {
            let gap = glyph.rect.minX - bounds.maxX
            if gap > 8 { flush() }
            else if gap > 1.4 { word += " " }
          }
          word += glyph.value
          bounds = bounds.union(glyph.rect)
        }
        flush()
        start = end
      }
      return cells
    }

    func ingest(_ url: URL, source: WordList) throws {
      let access = url.startAccessingSecurityScopedResource()
      defer { if access { url.stopAccessingSecurityScopedResource() } }
      guard let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size < 32_000_000,
        let doc = PDFDocument(url: url), !doc.isLocked, (1...200).contains(doc.pageCount)
      else { throw CocoaError(.fileReadCorruptFile) }
      var entries = [WordEntry]()
      for i in 0..<doc.pageCount {
        try Task.checkCancellation()
        autoreleasepool {
          guard let page = doc.page(at: i) else { return }
          let box = page.bounds(for: .cropBox)
          guard !box.isEmpty else { return }
          let cells = (source == .a1 || source == .b1)
            ? alphabeticCells(page, box: box) : tableCells(page, box: box)
          entries += WordTable.parse(cells, source: source, page: i + 1)
        }
      }
      guard entries.count >= 10 else { throw CocoaError(.fileReadCorruptFile) }
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      if url != pdf(source) {
        try Data(contentsOf: url).write(to: pdf(source), options: .atomic)
      }
      try save(entries, source: source)
      try? Data().write(to: records(source).appendingPathExtension("v2"), options: .atomic)
    }
  #endif
}
