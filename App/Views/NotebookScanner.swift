import ImageIO
import PhotosUI
import SwiftUI
import Vision
import VisionKit

struct NotebookScanner: View {
  @Environment(\.dismiss) private var dismiss
  @State private var photo: PhotosPickerItem?
  @State private var camera = false
  @State private var text = ""
  @State private var issue = ""
  @State private var busy = false
  @State private var card: Card?
  var body: some View {
    NavigationStack {
      Page {
        Text("Fotoğraf cihazında okunur. Kaydetmeden önce el yazısını kontrol et.")
        PhotosPicker(selection: $photo, matching: .images) {
          Label("Fotoğraf seç", systemImage: "photo")
        }.primaryAction()
        if VNDocumentCameraViewController.isSupported {
          Button("Sayfayı tara", systemImage: "camera") { camera = true }
        }
        if busy { ProgressView() }
        if !issue.isEmpty { Text(L(issue)).foregroundStyle(.secondary) }
        if !text.isEmpty {
          TextField("Tarama", text: $text, axis: .vertical).lineLimit(2...10).textFieldStyle(
            .roundedBorder)
          StudyText(text: text).panel()
          Text("Bir kelimeye dokun veya metinden bir ifade seç.").font(.footnote)
          ForEach(
            Array(
              Set(
                text.split(whereSeparator: \.isWhitespace).map { Lexicon.clean(String($0)) }.filter
                { !$0.isEmpty })
            ).sorted().prefix(120), id: \.self
          ) { word in
            Button(word) { card = Card(word: word, tr: "") }
          }
        }
      }.navigationTitle("Defterim")
        .toolbar { Button("Kapat") { dismiss() } }
        .sheet(item: $card) { CardEditor(draft: $0) }
        .fullScreenCover(isPresented: $camera) {
          DocumentCamera { data in
            camera = false
            if let data { recognize(data) }
          }
        }
        .onChange(of: photo) { _, item in
          Task {
            if let data = try? await item?.loadTransferable(type: Data.self) {
              recognize(data)
            } else {
              issue = L("Görüntü açılamadı.")
            }
          }
        }
    }
  }
  func recognize(_ data: Data) {
    busy = true
    issue = ""
    text = ""
    Task {
      defer { busy = false }
      do {
        text = try await Task.detached(priority: .userInitiated) {
          let request = VNRecognizeTextRequest()
          request.recognitionLevel = .accurate
          request.recognitionLanguages = ["de-DE", "en-US"]
          request.usesLanguageCorrection = true
          let source = CGImageSourceCreateWithData(data as CFData, nil)
          let properties = source.flatMap {
            CGImageSourceCopyPropertiesAtIndex($0, 0, nil) as? [CFString: Any]
          }
          let orientation =
            CGImagePropertyOrientation(
              rawValue: properties?[kCGImagePropertyOrientation] as? UInt32 ?? 1) ?? .up
          try VNImageRequestHandler(data: data, orientation: orientation, options: [:]).perform([
            request
          ])
          return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(
            separator: "\n")
        }.value
        if text.isEmpty { issue = L("Yazı bulunamadı. Daha aydınlık bir fotoğraf dene.") }
      } catch { issue = error.localizedDescription }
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
