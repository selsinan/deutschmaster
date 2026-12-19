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
    folder.appendingPathComponent(source.cacheName)
  }
  func records(_ source: WordList) -> URL { pdf(source).appendingPathExtension("json") }
  // Never enumerate or clear the parent directory. Only retire known app-owned copies.
  func retirePublisherCache() throws {
    let manager = FileManager.default
    guard manager.fileExists(atPath: folder.path),
      try folder.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink == false
    else { return }
    for source in WordList.allCases {
      let json = records(source)
      for file in [pdf(source), json] + ["v2", "v3"].map({ json.appendingPathExtension($0) }) {
        var directory: ObjCBool = false
        if manager.fileExists(atPath: file.path, isDirectory: &directory), !directory.boolValue {
          try manager.removeItem(at: file)
        }
      }
    }
  }

  #if os(macOS)
  // Historical parser for local regression fixtures only. No iOS import path.
  private func excludeFromBackup() {
    #if os(iOS)
      var directory = folder
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      try? directory.setResourceValues(values)
    #endif
  }

  func read(progress: @Sendable (Int) -> Void = { _ in }) -> WordCollection {
    excludeFromBackup()
    var lists = [WordList: [WordEntry]]()
    for (index, source) in WordList.allCases.enumerated() {
      defer { progress(index + 1) }
      #if canImport(PDFKit)
        // Rebuild translated tables too. PDF text runs can interleave the two columns.
        if (source == .a1 || source == .b1 || source.language != "DE"),
          FileManager.default.fileExists(atPath: pdf(source).path),
          !FileManager.default.fileExists(atPath: records(source).appendingPathExtension("v3").path)
        {
          do { try ingest(pdf(source), source: source) }
          catch {
            if !Task.isCancelled {
              try? Data().write(to: records(source).appendingPathExtension("v3"), options: .atomic)
            }
          }
        }
      #endif
      guard let data = try? Data(contentsOf: records(source)),
        let entries = try? JSONDecoder().decode([WordEntry].self, from: data), !entries.isEmpty
      else { continue }
      let valid = entries.filter { WordTable.isHeadword($0.word) }
      if !valid.isEmpty { lists[source] = valid }
    }
    let collection = WordCollection(lists)
    progress(WordList.allCases.count + 1)
    return collection
  }

  func save(_ entries: [WordEntry], source: WordList) throws {
    guard !entries.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    excludeFromBackup()
    try JSONEncoder().encode(entries).write(to: records(source), options: .atomic)
  }

  #if canImport(PDFKit)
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

    // PDFKit characterBounds can drift from page.string by several letters.
    // Select the printed columns of the two landscape publisher layouts directly.
    private func translatedCells(_ page: PDFPage, box: CGRect, source: WordList) -> [WordTable.Cell] {
      guard box.width > box.height else { return tableCells(page, box: box) }
      let edges: [CGFloat] = source == .b500 ? [0.03, 0.388, 0.69] : [0.03, 0.307, 0.50, 0.768]
      var columns = [[WordTable.Cell]]()
      for (left, right) in zip(edges, edges.dropFirst()) {
        let area = CGRect(x: box.minX + box.width * left, y: box.minY + box.height * 0.055,
          width: box.width * (right - left), height: box.height * 0.81)
        let lines = page.selection(for: area)?.selectionsByLine() ?? []
        columns.append(lines.compactMap { line in
          guard let text = line.string?.trimmingCharacters(in: .whitespacesAndNewlines),
            !text.isEmpty else { return nil }
          return WordTable.Cell(x: left, y: (box.maxY - line.bounds(for: page).midY) / box.height, text: text)
        })
      }
      let plurals = columns.count == 3 ? columns[1] : []
      let translations = columns.last ?? []
      return columns[0].flatMap { word -> [WordTable.Cell] in
        guard let gloss = translations.first(where: { abs($0.y - word.y) < 0.005 }),
          WordTable.cleanGloss(gloss.text, language: source.language) else { return [] }
        let plural = plurals.first { abs($0.y - word.y) < 0.005 }
        return [.init(x: word.x, y: word.y, text: word.text + (plural.map { ", " + $0.text } ?? "")), gloss]
      }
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
          let cells: [WordTable.Cell]
          if source.language != "DE" {
            cells = translatedCells(page, box: box, source: source)
          } else {
            cells = source == .a1 || source == .b1 ? alphabeticCells(page, box: box) : tableCells(page, box: box)
          }
          entries += WordTable.parse(cells, source: source, page: i + 1)
        }
      }
      guard entries.count >= 10 else { throw CocoaError(.fileReadCorruptFile) }
      if source.language != "DE" {
        let translated = entries.filter { WordTable.cleanGloss($0.gloss, language: source.language) }.count
        guard translated > entries.count / 2 else { throw CocoaError(.fileReadCorruptFile) }
      }
      try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
      if url != pdf(source) {
        try Data(contentsOf: url).write(to: pdf(source), options: .atomic)
      }
      try save(entries, source: source)
      try? Data().write(to: records(source).appendingPathExtension("v3"), options: .atomic)
    }
  #endif
  #endif
}
