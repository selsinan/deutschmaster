import ImageIO
import PhotosUI
import SwiftUI
import Vision
import VisionKit

private struct NotebookPage {
  struct Word {
    let value: String
    let box: CGRect
  }
  let image: CGImage
  let text: String
  let words: [Word]
  enum Failure: Error { case person, unreadable }

  /// Correct orientation once, then use the same pixels for Vision and preview.
  static func inspect(_ data: Data) throws -> Self {
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: 2400,
    ]
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
      let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    else { throw Failure.unreadable }
    let faces = VNDetectFaceRectanglesRequest()
    let people = VNDetectHumanRectanglesRequest()
    let handler = VNImageRequestHandler(cgImage: image, options: [:])
    try handler.perform([faces, people])
    guard let faceCount = faces.results?.count, let personCount = people.results?.count else {
      throw Failure.unreadable
    }
    guard faceCount == 0 && personCount == 0 else { throw Failure.person }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = .accurate
    request.recognitionLanguages = ["de-DE", "en-US"]
    request.usesLanguageCorrection = true
    try handler.perform([request])
    var lines: [String] = []
    var words: [Word] = []
    for observation in request.results ?? [] {
      guard let result = observation.topCandidates(1).first else { continue }
      let line = result.string
      lines.append(line)
      for fragment in ScanBatch.fragments(in: line) {
        let word = String(fragment)
        let range = fragment.startIndex..<fragment.endIndex
        guard let box = try? result.boundingBox(for: range) else { continue }
        let rectangle = box.boundingBox
        words.append(
          Word(
            value: word,
            box: CGRect(
              x: rectangle.minX, y: 1 - rectangle.maxY, width: rectangle.width,
              height: rectangle.height)))
      }
    }
    let text = lines.joined(separator: "\n")
    guard ScanReview.acceptsPage(faceCount: faceCount, personCount: personCount, text: text) else {
      throw Failure.unreadable
    }
    return Self(image: image, text: text, words: words)
  }
}

struct NotebookScanner: View {
  @Environment(\.dismiss) private var dismiss
  @State private var photo: PhotosPickerItem?
  @State private var camera = false
  @State private var page: NotebookPage?
  @State private var issue = ""
  @State private var busy = false
  @State private var savedCount = 0
  @EnvironmentObject private var store: StudyStore
  @AppStorage("translation") private var language = "TR"
  @State private var editing: ScanBatch.Entry?
  @State private var batch = ScanBatch()
  @State private var reviewing = false
  var body: some View {
    NavigationStack {
      Page {
        Text("Sadece yazılı sayfa seç. Fotoğraf cihazda incelenir ve karta eklenmez.")
        Group {
          PhotosPicker(selection: $photo, matching: .images) {
            Label("Fotoğraf seç", systemImage: "photo")
          }.primaryAction()
          if VNDocumentCameraViewController.isSupported {
            Button("Sayfayı tara", systemImage: "camera") { camera = true }
            Text("Her seferinde tek sayfa tara.").font(.caption).foregroundStyle(.secondary)
          }
        }.disabled(busy)
        if busy { ProgressView() }
        if !issue.isEmpty { Text(L(issue)).foregroundStyle(.secondary) }
        if let page {
          selectable(page)
          Button("Sayfayı kaldır") {
            self.page = nil
            batch = ScanBatch()
            savedCount = 0
          }
        }
      }.navigationTitle("Defterim")
        .toolbar { Button("Kapat") { dismiss() } }
        .safeAreaInset(edge: .bottom) {
          if !batch.entries.isEmpty || savedCount > 0 {
            VStack(spacing: 8) {
              if savedCount > 0 {
                Label(L("{0} kart eklendi.", savedCount), systemImage: "checkmark.circle.fill")
                  .font(.subheadline.bold()).foregroundStyle(.teal)
              }
              if !batch.entries.isEmpty {
                Button(L("Seçilenleri kontrol et · {0}", batch.entries.count)) { reviewing = true }
                  .primaryAction()
              } else {
                Button("Kapat") { dismiss() }.primaryAction()
              }
            }.frame(maxWidth: .infinity).padding().background(.bar)
          }
        }
        .sheet(isPresented: $reviewing) { review }
        .fullScreenCover(isPresented: $camera) {
          DocumentCamera { data in
            camera = false
            if let data { scan { data } }
          }
        }
        .onChange(of: photo) { _, item in
          guard let item else { return }
          scan { try await item.loadTransferable(type: Data.self) }
        }
    }
  }

  @ViewBuilder private func selectable(_ page: NotebookPage) -> some View {
    let tokens = ScanBatch.tokens(in: page.text)
    Text("Birden çok kelime seç. Tekrar dokunarak seçimden çıkar.")
    preview(page)
    DisclosureGroup("Taranan metin") {
      Passage(text: page.text, selectionTitle: "Seçime ekle") { select($0) }.padding(.vertical, 8)
    }
    Button("Tüm kelimeleri seç") { batch.select(tokens, toggle: false) }
    LazyVGrid(columns: [GridItem(.adaptive(minimum: 112))], spacing: 8) {
      ForEach(tokens, id: \.self) { token in
        let picked = batch.contains(token)
        Button {
          select(token)
        } label: {
          HStack {
            Image(systemName: picked ? "checkmark.circle.fill" : "circle")
            Text(verbatim: token).fixedSize(horizontal: false, vertical: true)
          }.frame(maxWidth: .infinity, minHeight: 44)
        }.buttonStyle(.bordered).tint(picked ? Color.indigo : Color.secondary)
          .accessibilityAddTraits(picked ? .isSelected : [])
      }
    }
    if !batch.entries.isEmpty {
      Button("Seçimi temizle") { batch = ScanBatch() }
    }
  }

  private var review: some View {
    NavigationStack {
      List {
        Section {
          Text(
            "Her yazımı kontrol et. Onaylanmayan kelimeler seçili kalır. Aynı kart iki kez eklenmez."
          ).font(.footnote)
          ForEach(batch.entries) { entry in
            row(entry)
          }
        }
      }.navigationTitle("Yazımları kontrol et").navigationBarTitleDisplayMode(.inline)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("Geri") { reviewing = false } }
        }
        .sheet(item: $editing) { entry in
          CardEditor(
            draft: entry.confirmed ?? Card(word: entry.source, tr: ""), scanned: entry.source
          ) { value in
            batch.approve(value, for: entry.source)
          }
        }
        .safeAreaInset(edge: .bottom) {
          let count = batch.ready(excluding: store.book.personal).count
          Button(L("Onaylananları ekle · {0}", count)) {
            let level = store.track?.level ?? .A1
            savedCount = batch.commit(into: &store.book, level: level)
            reviewing = false
            store.react(.happy, L("{0} kart eklendi.", savedCount))
          }.primaryAction().disabled(count == 0).padding().background(.bar)
        }
    }
  }

  private func row(_ entry: ScanBatch.Entry) -> some View {
    let candidate = entry.confirmed ?? Lexicon.canonical(entry.source)
    let exists =
      candidate.map { value in store.book.personal.contains(where: { $0.id == value.id }) } ?? false
    return VStack(alignment: .leading, spacing: 10) {
      HStack {
        Text(verbatim: entry.source).font(.headline)
        Spacer()
        Button {
          batch.select([entry.source])
          if batch.entries.isEmpty { reviewing = false }
        } label: {
          Image(systemName: "xmark.circle").frame(width: 44, height: 44)
        }.accessibilityLabel("Seçimden çıkar")
      }
      if let candidate {
        Text(verbatim: candidate.word).font(.title3.bold())
        Text(candidate.meaning(language)).foregroundStyle(.secondary)
        if exists {
          Label("Zaten destende", systemImage: "rectangle.stack.fill")
        } else if entry.confirmed != nil {
          Label("Yazım onaylandı", systemImage: "checkmark.seal.fill").foregroundStyle(.teal)
        } else {
          Button("Yazımı onayla") { batch.approve(candidate, for: entry.source) }
        }
      }
      Button(candidate == nil ? L("Yazımı doğrula") : L("Düzenle")) { editing = entry }
    }.buttonStyle(.borderless)
  }

  private func preview(_ page: NotebookPage) -> some View {
    Image(decorative: page.image, scale: 1).resizable().scaledToFit()
      .overlay {
        GeometryReader { geo in
          let w = geo.size.width
          let h = geo.size.height
          let selected = Set(batch.entries.map(\.id))
          Canvas { context, _ in
            for word in page.words {
              let box = word.box.applying(CGAffineTransform(scaleX: w, y: h))
              let chosen = selected.contains(word.value)
              let outline = Path(roundedRect: box, cornerRadius: 3)
              context.fill(
                outline,
                with: .color(chosen ? Color.yellow.opacity(0.55) : Color.indigo.opacity(0.13)))
              if chosen { context.stroke(outline, with: .color(.indigo), lineWidth: 1) }
            }
          }.contentShape(Rectangle()).onTapGesture { point in
            guard w > 0, h > 0 else { return }
            let hit = CGPoint(x: point.x / w, y: point.y / h)
            if let word = page.words.first(where: { $0.box.contains(hit) }) { select(word.value) }
          }
        }
      }.clipShape(RoundedRectangle(cornerRadius: 12)).accessibilityHidden(true)
  }
  private func select(_ word: String) {
    batch.select(ScanBatch.tokens(in: word))
  }
  private func scan(_ load: @escaping () async throws -> Data?) {
    guard !busy else { return }
    page = nil
    batch = ScanBatch()
    busy = true
    savedCount = 0
    issue = ""
    Task {
      defer {
        busy = false
        photo = nil
      }
      do {
        guard let data = try await load() else { throw NotebookPage.Failure.unreadable }
        page = try await Task.detached(priority: .userInitiated) { try NotebookPage.inspect(data) }
          .value
      } catch NotebookPage.Failure.person {
        issue = "Fotoğrafta insan veya yüz algılandı. Yalnızca defter sayfasını tara."
      } catch {
        issue = "Sayfa okunamadı. Yazıyı iyi ışıkta ve yakından tekrar tara."
      }
    }
  }
}

private struct DocumentCamera: UIViewControllerRepresentable {
  let finish: (Data?) -> Void
  func makeCoordinator() -> Coordinator { Coordinator(finish) }
  func makeUIViewController(context: Context) -> VNDocumentCameraViewController {
    let vc = VNDocumentCameraViewController()
    vc.delegate = context.coordinator
    return vc
  }
  func updateUIViewController(_ controller: VNDocumentCameraViewController, context: Context) {}
  class Coordinator: NSObject, VNDocumentCameraViewControllerDelegate {
    let finish: (Data?) -> Void
    init(_ finish: @escaping (Data?) -> Void) { self.finish = finish }
    func documentCameraViewController(
      _ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan
    ) {
      finish(scan.pageCount > 0 ? scan.imageOfPage(at: 0).jpegData(compressionQuality: 0.94) : nil)
    }
    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
      finish(nil)
    }
    func documentCameraViewController(
      _ controller: VNDocumentCameraViewController, didFailWithError error: Error
    ) { finish(nil) }
  }
}
