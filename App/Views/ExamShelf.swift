import AVFoundation
import CryptoKit
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

struct LocalPaper: Identifiable {
  let folder: URL
  let name: String
  let exam: MockExam?
  let hasAudio: Bool
  var id: String { folder.lastPathComponent }
  var pdf: URL { folder.appendingPathComponent("paper.pdf") }
  var audio: URL { folder.appendingPathComponent("audio.mp3") }
  var tracks: [URL] {
    let files =
      (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil))
      ?? []
    return files.filter { $0.pathExtension == "mp3" }.sorted { $0.path < $1.path }
  }
  static var root: URL {
    URL.documentsDirectory.appendingPathComponent("PracticePapers", isDirectory: true)
  }
  static func list() throws -> [LocalPaper] {
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    return try FileManager.default.contentsOfDirectory(
      at: root, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
    ).compactMap { folder in
      let digest = folder.lastPathComponent
      guard digest.count == 64,
        FileManager.default.fileExists(atPath: folder.appendingPathComponent("paper.pdf").path)
      else { return nil }
      let exam = MockExam.identify(pdfSHA256: digest)
      let name =
        (try? String(contentsOf: folder.appendingPathComponent("title.txt"), encoding: .utf8))
        ?? "PDF"
      let audio = folder.appendingPathComponent("audio.mp3")
      return LocalPaper(
        folder: folder, name: exam?.title ?? name, exam: exam,
        hasAudio: FileManager.default.fileExists(atPath: audio.path))
    }.sorted { $0.name < $1.name }
  }

  private static func digest(_ data: Data) -> String {
    SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
  }
  private static func read(_ url: URL) throws -> Data {
    let access = url.startAccessingSecurityScopedResource()
    defer { if access { url.stopAccessingSecurityScopedResource() } }
    let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
    guard size <= 180_000_000 else { throw Notice("Dosya boyutu 180 MB sınırını aşıyor.") }
    return try Data(contentsOf: url)
  }
  static func add(_ urls: [URL]) async throws {
    let pdfs = urls.filter { $0.pathExtension.lowercased() == "pdf" }
    let audio = urls.filter { $0.pathExtension.lowercased() == "mp3" }.sorted {
      $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending
    }
    guard let pdf = pdfs.first, pdfs.count == 1, audio.count <= 12 else {
      throw Notice("Tek bir sınav PDF’i ve varsa ona ait MP3’leri birlikte seç.")
    }
    let data = try read(pdf)
    guard let document = PDFDocument(data: data), !document.isLocked, document.pageCount > 0 else {
      throw Notice("PDF okunamadı veya şifreli.")
    }
    let id = digest(data)
    let exam = MockExam.identify(pdfSHA256: id)
    if exam?.audioSHA256 != nil && audio.count > 1 {
      throw Notice("Bu sınav için yalnızca bir MP3 seç.")
    }
    let sound = try audio.first.map { try read($0) }
    if let sound {
      if let expected = exam?.audioSHA256, digest(sound) != expected {
        throw Notice("Bu MP3 seçilen B2 kitapçığına ait değil.")
      }
      _ = try AVAudioPlayer(data: sound)
    }
    let folder = root.appendingPathComponent(id, isDirectory: true)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    try pdf.deletingPathExtension().lastPathComponent.write(
      to: folder.appendingPathComponent("title.txt"), atomically: true, encoding: .utf8)
    if let sound {
      try sound.write(to: folder.appendingPathComponent("audio.mp3"), options: .atomic)
    }
    for (index, url) in audio.dropFirst().enumerated() {
      let extra = try read(url)
      _ = try AVAudioPlayer(data: extra)
      try extra.write(
        to: folder.appendingPathComponent(String(format: "audio%02d.mp3", index + 2)),
        options: .atomic)
    }
    if !audio.isEmpty {
      // Replacing a multi-track import must not append stale tracks to the new recording.
      for index in (audio.count + 1)..<13 {
        let path = folder.appendingPathComponent(String(format: "audio%02d.mp3", index))
        if FileManager.default.fileExists(atPath: path.path) {
          try FileManager.default.removeItem(at: path)
        }
      }
    }
    try data.write(to: folder.appendingPathComponent("paper.pdf"), options: .atomic)
  }
}

struct ExamShelf: View {
  let track: Track
  @EnvironmentObject var store: StudyStore
  @State private var papers: [LocalPaper] = []
  @State private var picking = false
  @State private var loading = false
  @State private var problem = ""
  var body: some View {
    List {
      if track.level == .B2 && ["telc Deutsch", Track.beruf, Track.plus].contains(track.exam) {
        Section("Kısa deneme") {
          NavigationLink {
            ShortMock(track: track)
          } label: {
            Label(track.name + " · 8 dk", systemImage: "timer")
          }
          Text("Özgün alıştırma · Dosya gerekmez.").font(.footnote)
        }
      }
      Section("Cihazdaki kitapçıklar") {
        if track.exam == Track.beruf {
          Text(
            "DTB için b2-modelltest-bsk.pdf ekle. B2+ Beruf farklı bir sınavdır."
          ).font(.footnote)
        }
        if papers.isEmpty { Text("Henüz kitapçık eklenmedi.").foregroundStyle(.secondary) }
        ForEach(orderedPapers) { paper in
          NavigationLink {
            if let exam = paper.exam {
              TimedMock(paper: paper, exam: exam, owner: store.person?.id.uuidString ?? "guest")
            } else {
              PaperReader(paper: paper, owner: store.person?.id.uuidString ?? "guest")
            }
          } label: {
            VStack(alignment: .leading, spacing: 4) {
              Text(paper.name).font(.headline)
              let details =
                paper.exam.map { "\($0.numbers.count) soru · Otomatik kontrol" } ?? "Serbest deneme"
              Text(details + (paper.hasAudio ? " · MP3" : " · Ses yok")).font(.caption)
            }
          }
        }
      }
      Section {
        Button {
          picking = true
        } label: {
          Label("PDF ve MP3 ekle", systemImage: "folder.badge.plus")
        }.disabled(loading)
        if loading { ProgressView() }
        if !problem.isEmpty { Text(problem).foregroundStyle(.red) }
      } footer: {
        Text(
          "Önce Dosyalar’da ZIP’e dokunarak aç. Aynı klasörden bir sınav PDF’i ve varsa MP3’ü birlikte seç. Ses eklemek için iki dosyayı tekrar seçebilirsin. Kitapçıklar cihazda ortak, yanıtlar hesaba özeldir."
        )
      }
    }.navigationTitle("Deneme sınavları").navigationBarTitleDisplayMode(.inline)
      .task { reload() }.refreshable { reload() }
      .fileImporter(
        isPresented: $picking, allowedContentTypes: [.pdf, .mp3], allowsMultipleSelection: true
      ) { result in
        Task { @MainActor in
          loading = true
          defer { loading = false }
          do {
            try await LocalPaper.add(result.get())
            reload()
          } catch { problem = error.localizedDescription }
        }
      }
  }
  var orderedPapers: [LocalPaper] {
    guard track.exam == Track.beruf else { return papers }
    return papers.filter { $0.exam == .dtb } + papers.filter { $0.exam != .dtb }
  }
  func reload() {
    do {
      papers = try LocalPaper.list()
      problem = ""
    } catch { problem = error.localizedDescription }
  }
}

// Show only the requested page. The answer key must not be reachable by scrolling.
struct PaperPage: UIViewRepresentable {
  let document: PDFDocument
  let page: Int
  func makeUIView(context: Context) -> PDFView {
    let view = PDFView()
    view.displayMode = .singlePage
    view.autoScales = true
    if let source = document.page(at: page - 1), let copy = source.copy() as? PDFPage {
      let one = PDFDocument()
      one.insert(copy, at: 0)
      view.document = one
    }
    return view
  }
  func updateUIView(_ uiView: PDFView, context: Context) {}
}

struct Booklet: View {
  let document: PDFDocument
  let pages: ClosedRange<Int>
  @Binding var page: Int
  @State private var expanded = false
  var controls: some View {
    HStack {
      Button {
        page -= 1
      } label: {
        Label("Önceki", systemImage: "chevron.left").labelStyle(.iconOnly)
      }.disabled(page <= pages.lowerBound)
      Spacer()
      Picker("PDF", selection: $page) {
        ForEach(Array(pages), id: \.self) { Text("Sayfa \($0)").tag($0) }
      }
      Spacer()
      Button {
        page += 1
      } label: {
        Label("Sonraki", systemImage: "chevron.right").labelStyle(.iconOnly)
      }.disabled(page >= pages.upperBound)
    }.buttonStyle(.bordered)
  }
  var body: some View {
    controls
    PaperPage(document: document, page: page).id(page).frame(height: 410)
    Button("Tam ekran", systemImage: "arrow.up.left.and.arrow.down.right") { expanded = true }
      .fullScreenCover(isPresented: $expanded) {
        VStack {
          Button("Kapat") { expanded = false }
          PaperPage(document: document, page: page).id(page)
          controls
        }.padding()
      }
  }
}

struct PaperReader: View {
  let paper: LocalPaper
  let owner: String
  @State private var page = 1
  @State private var document: PDFDocument?
  @State private var player: AVAudioPlayer?
  @State private var tracks: [URL] = []
  @State private var started = Date()
  @State private var notes = ""
  @State private var problem = ""
  var key: String { owner + "/paper/" + paper.id }
  var body: some View {
    Page {
      Text(paper.name).font(.headline)
      Text("Serbest çalışma · Cevaplarını kitapçığın anahtarıyla kendin karşılaştır.")
      Text(started, style: .timer).font(.title2.monospacedDigit())
      if paper.hasAudio {
        if tracks.count > 1 {
          Menu("Ses kaydı seç") {
            ForEach(tracks.indices, id: \.self) { i in
              Button("Kayıt \(i+1)") {
                do {
                  player = try AVAudioPlayer(contentsOf: tracks[i])
                  player?.play()
                } catch { problem = error.localizedDescription }
              }
            }
          }
        }
        HStack {
          Button("Dinle") { player?.play() }
          Button("Duraklat") { player?.pause() }
          Button("Başa al") { player?.currentTime = 0 }
        }.buttonStyle(.bordered)
      }
      if !problem.isEmpty { Text(problem).foregroundStyle(.red) }
      if let document, document.pageCount > 0 {
        Booklet(document: document, pages: 1...document.pageCount, page: $page)
      }
      TextField("Cevaplarım ve notlarım", text: $notes, axis: .vertical).lineLimit(5...30).panel()
    }.navigationTitle("Serbest deneme").navigationBarTitleDisplayMode(.inline)
      .task {
        notes = UserDefaults.standard.string(forKey: key) ?? ""
        tracks = paper.tracks
        document = PDFDocument(url: paper.pdf)
        if document == nil { problem = "PDF açılamadı." }
        if paper.hasAudio {
          do { player = try AVAudioPlayer(contentsOf: paper.audio) } catch {
            problem = error.localizedDescription
          }
        }
      }.onChange(of: notes) { _, value in UserDefaults.standard.set(value, forKey: key) }
      .onDisappear { player?.stop() }
  }
}
