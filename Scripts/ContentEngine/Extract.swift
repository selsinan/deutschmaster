import AppKit
import PDFKit
import Vision
import ImageIO

// One JSON record per page. Coordinates start at the top left of the visible page.
struct Line: Codable {
  let text: String
  let box: [Double]
  let confidence: Float?
  var columns: [String: String]? = nil
}
struct PageResult: Codable {
  let page: Int
  let method: String
  let lines: [Line]
  var issue: String?
}
enum Failure: String, Error {
  case invalidPDF, lockedPDF, pageLimit, invalidImage, pixelLimit, invalidPage, unreadable, person, ocr
}

func emit(_ result: PageResult) throws {
  let data = try JSONEncoder().encode(result)
  FileHandle.standardOutput.write(data + Data([10]))
}

func recognize(_ image: CGImage, page: Int) throws -> PageResult {
  let handler = VNImageRequestHandler(cgImage: image, options: [:])
  let faces = VNDetectFaceRectanglesRequest()
  let people = VNDetectHumanRectanglesRequest()
  try handler.perform([faces, people])
  guard let facesFound = faces.results, let peopleFound = people.results else { throw Failure.ocr }
  guard facesFound.isEmpty, peopleFound.isEmpty else { throw Failure.person }
  let request = VNRecognizeTextRequest()
  request.recognitionLevel = .accurate
  request.usesLanguageCorrection = true
  let supported = try request.supportedRecognitionLanguages()
  request.recognitionLanguages = ["de-DE", "tr-TR", "en-US"].filter { supported.contains($0) }
  try handler.perform([request])
  let lines = (request.results ?? []).compactMap { item -> Line? in
    guard let best = item.topCandidates(1).first else { return nil }
    let b = item.boundingBox
    return Line(text: best.string, box: [b.minX, 1-b.maxY, b.width, b.height], confidence: best.confidence)
  }
  guard !lines.isEmpty else { throw Failure.unreadable }
  return PageResult(page: page, method: "vision", lines: lines)
}

// Recognize the two known landscape layouts from their header, not their filename.
// Unpaired cells remain visible to the editor instead of guessing the nearest word.
func table(_ page: PDFPage, number: Int, bounds: CGRect) -> PageResult? {
  guard bounds.width > bounds.height, page.rotation == 0,
    let title = page.string?.prefix(450),
    title.contains("Artikel"), title.contains("Deutsch"), title.contains("Beispielsatz"),
    title.contains("Türkisch") || title.contains("Englisch") else { return nil }
  let compact = title.contains("Einfach besser") && title.contains("500")
  guard compact || (title.contains("Einfach gut") && title.contains("Plural")) else { return nil }
  let language = title.contains("Türkisch") ? "tr" : "en"
  let edges: [CGFloat] = compact ? [0.03,0.388,0.69] : [0.03,0.307,0.50,0.768]
  let fields = compact ? ["de",language] : ["de","plural",language]
  var cells: [(String,String,CGRect)] = []
  for i in fields.indices {
    let area = CGRect(x: bounds.minX + edges[i]*bounds.width, y: bounds.minY + 0.055*bounds.height,
      width: (edges[i+1]-edges[i])*bounds.width, height: 0.81*bounds.height)
    for line in page.selection(for: area)?.selectionsByLine() ?? [] {
      let rect = line.bounds(for: page).intersection(area)
      if let value = line.string?.trimmingCharacters(in: .whitespacesAndNewlines),
        !value.isEmpty, !rect.isEmpty {
        cells.append((fields[i],value,rect))
      }
    }
  }
  cells.sort { $0.2.midY > $1.2.midY }
  var lines: [Line] = []
  var start = 0
  while start < cells.count {
    var end = start+1
    while end < cells.count && cells[start].2.midY - cells[end].2.midY < bounds.height*0.005 {
      end += 1
    }
    let row = cells[start..<end].sorted { $0.2.minX < $1.2.minX }
    let rect = row.reduce(CGRect.null) { $0.union($1.2) }
    var parts = [String:String]()
    for (field, text, _) in row {
      if parts[field] != nil { parts["ambiguous"] = "true" }
      parts[field] = text
    }
    lines.append(Line(text: row.map { $0.1 }.joined(separator: "\t"),
      box: [(rect.minX-bounds.minX)/bounds.width, (bounds.maxY-rect.maxY)/bounds.height,
            rect.width/bounds.width, rect.height/bounds.height], confidence: nil, columns: parts))
    start = end
  }
  guard lines.contains(where: { $0.columns?["de"] != nil && $0.columns?[language] != nil }) else {
    return nil
  }
  return PageResult(page:number, method:"table", lines:lines)
}

func readPage(_ page: PDFPage, number: Int) throws -> PageResult {
  let bounds = page.bounds(for: .cropBox)
  guard !bounds.isEmpty, bounds.width.isFinite, bounds.height.isFinite,
    max(bounds.width, bounds.height) < 20000 else { throw Failure.invalidPage }
  if let result = table(page, number:number, bounds:bounds) { return result }
  let lines = (page.selection(for: bounds)?.selectionsByLine() ?? []).compactMap { selection -> Line? in
    let box = selection.bounds(for: page).intersection(bounds)
    guard let text = selection.string, !box.isEmpty,
      !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
    return Line(text: text, box: [(box.minX-bounds.minX)/bounds.width,
      (bounds.maxY-box.maxY)/bounds.height,box.width/bounds.width,box.height/bounds.height], confidence: nil)
  }
  let content = lines.map(\.text).joined()
  if content.filter(\.isLetter).count >= 20 && !content.contains("�") {
    return PageResult(page: number, method: "pdfkit", lines: lines)
  }
  let scale = min(3.5, 2800 / max(bounds.width, bounds.height))
  let size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
  let raster = page.thumbnail(of: size, for: .cropBox)
  guard let image = raster.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
    throw Failure.invalidPage
  }
  return try recognize(image, page: number)
}

func run() throws {
  guard CommandLine.arguments.count == 3 else { throw Failure.unreadable }
  let url = URL(fileURLWithPath: CommandLine.arguments[1])
  if url.pathExtension.lowercased() == "pdf" {
    guard let document = PDFDocument(url: url) else { throw Failure.invalidPDF }
    guard !document.isLocked, document.allowsCopying else { throw Failure.lockedPDF }
    guard (1...500).contains(document.pageCount) else { throw Failure.pageLimit }
    let skip = Set(CommandLine.arguments[2].split(separator: ",").compactMap { Int($0) })
    for index in 0..<document.pageCount where !skip.contains(index + 1) {
      try autoreleasepool {
        let result: PageResult
        do {
          guard let page = document.page(at: index) else { throw Failure.invalidPage }
          result = try readPage(page, number: index + 1)
        } catch {
          result = PageResult(page: index + 1, method: "error", lines: [],
            issue: (error as? Failure ?? .ocr).rawValue)
        }
        try emit(result)
      }
    }
  } else {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString:Any],
      let w = props[kCGImagePropertyPixelWidth] as? Int,
      let h = props[kCGImagePropertyPixelHeight] as? Int, w > 0, h > 0 else { throw Failure.invalidImage }
    guard w <= 50000000 / h else { throw Failure.pixelLimit }
    let options: [CFString:Any] = [kCGImageSourceCreateThumbnailFromImageAlways:true,
      kCGImageSourceCreateThumbnailWithTransform:true, kCGImageSourceThumbnailMaxPixelSize:3200]
    guard let image = CGImageSourceCreateThumbnailAtIndex(source,0,options as CFDictionary) else {
      throw Failure.invalidImage
    }
    try emit(recognize(image,page:1))
  }
}

do { try run() }
catch {
  FileHandle.standardError.write(Data(((error as? Failure ?? .ocr).rawValue + "\n").utf8))
  exit(1)
}
