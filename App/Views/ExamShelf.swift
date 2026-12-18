import AVFoundation
import PDFKit
import SwiftUI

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
}

struct ExamShelf: View {
  let track: Track
  var body: some View {
    List {
      Section {
        if track.level == .B2 && ["telc Deutsch", Track.beruf, Track.plus].contains(track.exam) {
          NavigationLink {
            ShortMock(track: track)
          } label: {
            Label(track.job ? "Mobiles Arbeiten" : "Umbau in der Bibliothek", systemImage: "timer")
          }
        }
        ForEach(0..<5, id: \.self) { i in
          let set = DailyCourse(track: track, number: 31 + i)
          NavigationLink {
            ShortMock(track: track, edition: set)
          } label: {
            Label(set.examTitle, systemImage: "timer")
          }
        }
      } header: {
        Text(track.name + L(" · 8 dk"))
      } footer: {
        Text("Özgün alıştırma · Dosya gerekmez.")
      }
    }.studyList().navigationTitle("Deneme sınavları")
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
