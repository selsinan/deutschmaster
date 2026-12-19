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
  @EnvironmentObject private var store: StudyStore
  private let initial: Track
  @State private var selection: Track?
  init(track: Track) { initial = track }
  private var track: Track { selection ?? initial }

  var body: some View {
    List {
      Section {
        Picker("Seviye", selection: Binding(get: { track.level }, set: { level in
          selection = Track(level: level, exam: level.exams.contains(track.exam) ? track.exam : level.exams[0])
        })) {
          ForEach(Level.allCases, id: \.self) { Text(verbatim: $0.rawValue).tag($0) }
        }
        Picker("Sınav türü", selection: Binding(get: { track.exam }, set: {
          selection = Track(level: track.level, exam: $0)
        })) {
          ForEach(track.level.exams, id: \.self) { Text(verbatim: $0).tag($0) }
        }
      } footer: {
        Text("Bu seçim çalışma planını değiştirmez.")
      }
      if track.level == .B2 && track.exam == Track.beruf {
        Section {
          ForEach(BerufExam.all) { paper in
            NavigationLink {
              BerufExamView(paper: paper, owner: store.owner).id(store.owner + paper.id)
            } label: {
              Label(paper.title, systemImage: "doc.text.clock")
            }
          }
        } header: {
          Text("Tam denemeler · DTB B2 Beruf")
        } footer: {
          Text("125 dk yazılı · 16 dk ikili konuşma. Özgün deneme, resmî sınav değildir.")
        }
      }
      Section {
        Text(verbatim: track.modules.map(\.rawValue).joined(separator: " · ")).font(.subheadline)
        if track.level == .B2 && track.exam == Track.beruf {
          ForEach(BerufPractice.sets, id: \.examTitle) { set in
            NavigationLink {
              ModuleMock(edition: set)
            } label: {
              Label(set.examTitle, systemImage: "list.number")
            }
          }
        }
        ForEach(31..<36, id: \.self) { number in
          let edition = DailyCourse(track: track, number: number)
          NavigationLink {
            ModuleMock(edition: edition)
          } label: {
            Label(edition.examTitle, systemImage: "list.number")
          }
        }
      } header: {
        Text("Tüm bölümler")
      } footer: {
        Text("Süresiz özgün alıştırmalar. Soru sayıları ve puanlar resmî sınavdan farklıdır.")
      }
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
