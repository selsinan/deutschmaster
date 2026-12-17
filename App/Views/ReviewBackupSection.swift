import SwiftUI
import UniformTypeIdentifiers

private struct ReviewDocument: FileDocument {
  static var readableContentTypes: [UTType] { [.json] }
  let backup: ReviewBackup
  init(_ value: ReviewBackup) { backup = value }
  init(configuration: ReadConfiguration) throws {
    guard let data = configuration.file.regularFileContents else {
      throw CocoaError(.fileReadCorruptFile)
    }
    backup = try JSONDecoder().decode(ReviewBackup.self, from: data)
  }
  func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
    FileWrapper(regularFileWithContents: try JSONEncoder().encode(backup))
  }
}

struct ReviewBackupSection: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @State private var document: ReviewDocument?
  @State private var saving = false
  @State private var loading = false
  @State private var resultText = ""
  var body: some View {
    Section {
      Button("Hata defterini yedekle") {
        document = ReviewDocument(ReviewBackup(track: track, book: store.book))
        saving = true
      }
      Button("Yedekten birleştir") { loading = true }
      if !resultText.isEmpty { Text(L(resultText)) }
    } header: {
      Text("Hata defteri")
    } footer: {
      Text(
        "Gramer tekrarlarını ve yanlış yaptığın kelimeleri içeren dosyayı iCloud Drive’a veya cihazına kaydet. Dosya, kartlara eklediğin metinleri de içerir. Birleştirme mevcut kayıtları korur."
      )
    }
    .fileExporter(
      isPresented: $saving, document: document, contentType: .json,
      defaultFilename: "MitKarte-" + track.level.rawValue
    ) { result in
      switch result {
      case .success: resultText = "Yedek kaydedildi."
      case .failure(let error): resultText = error.localizedDescription
      }
    }
    .fileImporter(isPresented: $loading, allowedContentTypes: [.json]) { result in
      do {
        let url = try result.get()
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        guard let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize, size <= 8_000_000
        else { throw Notice("Dosya çok büyük.") }
        let backup = try JSONDecoder().decode(ReviewBackup.self, from: Data(contentsOf: url))
        store.book = try backup.merged(into: store.book, for: track)
        resultText = "Hata defteri birleştirildi."
      } catch { resultText = error.localizedDescription }
    }
  }
}
