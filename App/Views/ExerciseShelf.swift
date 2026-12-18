import SwiftUI

/// The same browser serves all four libraries. Only the selected exercise is built.
struct ExerciseShelf<Content: View>: View {
  let track: Track
  let area: ExerciseArea
  let originals: [String]
  let scroll: ScrollViewProxy
  @ViewBuilder let content: (Int) -> Content
  @EnvironmentObject private var store: StudyStore
  @State private var choice: Int?
  @State private var showing = false
  @State private var archive = false
  @State private var run = UUID()
  @State private var query = ""
  @Environment(\.accessibilityReduceMotion) private var reduced

  private var resumeKey: String {
    store.owner + "/shelf/" + track.key + "/" + area.rawValue
  }
  private var titles: [String] {
    originals
      + (0..<(DailyCourse.starterCount + store.book.publication)).map {
        DailyCourse(track: track, number: $0).title
      }
  }

  var body: some View {
    let labels = titles
    let day = store.book.publication
    let indices = Array(labels.indices)
    let active = indices.filter { !store.book.archived(area, labels[$0]) }
    let learned = indices.filter { store.book.archived(area, labels[$0]) }
    let proposed = store.book.recommendsNewExercise ? labels.count - 1 : store.book.lessonIndex
    let current =
      [choice, resumedIndex(labels), proposed].compactMap { $0 }.first(where: active.contains)
      ?? active.first
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Button {
          archive = false
          showing = true
        } label: {
          Label(L("Alıştırmalar · {0}", active.count), systemImage: "list.bullet")
        }
        Spacer()
        Button {
          archive = true
          showing = true
        } label: {
          Label(L("Öğrendiklerim · {0}", learned.count), systemImage: "archivebox")
        }
      }.buttonStyle(.bordered).font(.subheadline.weight(.semibold))
        .id(area.rawValue)
      if let current, let pos = active.firstIndex(of: current) {
        let next = active[(pos + 1) % active.count]
        let label = labels[current]
        VStack(alignment: .leading, spacing: 6) {
          if day > 0 && current == labels.count - 1 {
            Label("Bugünün yeni alıştırması", systemImage: "sparkles").foregroundStyle(.teal).font(
              .caption.bold())
          }
          Text(topicTitle(label)).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
          Text(verbatim: "\(track.name)  ·  \(pos + 1) / \(active.count)").font(.subheadline)
            .foregroundStyle(.secondary)
        }
        content(current).id(run.uuidString + label)
        Divider()
        Button {
          store.book.archive(area, label, learned: true)
          open(next == current ? nil : next)
        } label: {
          Label("Öğrendim", systemImage: "checkmark.seal.fill").frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent).tint(.teal)
        HStack {
          Button("Yeniden dene") {
            if area == .writing { store.book.newDraft(label) }
            open(current)
          }
          Spacer()
          if active.count > 1 {
            Button {
              open(next)
            } label: {
              Label("Sonraki", systemImage: "arrow.right")
            }
          }
        }.buttonStyle(.bordered)
      } else {
        ContentUnavailableView("Tüm alıştırmaları öğrendin", systemImage: "checkmark.seal.fill")
        Button("Öğrendiklerimden geri al") {
          archive = true
          showing = true
        }
      }
    }
    .onChange(of: day) { _, _ in if choice == nil { run = UUID() } }
    .sheet(isPresented: $showing, onDismiss: { query = "" }) {
      browser(labels, active, learned, current, day)
    }
  }

  private func browser(
    _ labels: [String], _ active: [Int], _ learned: [Int], _ current: Int?, _ day: Int
  ) -> some View {
    NavigationStack {
      List {
        Picker("Liste", selection: $archive) {
          Text(L("Alıştırmalar · {0}", active.count)).tag(false)
          Text(L("Öğrendiklerim · {0}", learned.count)).tag(true)
        }.pickerStyle(.segmented)
        let rows = archive ? learned : active
        let sorted =
          Array(rows.filter { $0 >= originals.count + DailyCourse.starterCount }.reversed())
          + rows.filter { $0 < originals.count + DailyCourse.starterCount }
        if rows.isEmpty { Text("Bu listede henüz alıştırma yok.").foregroundStyle(.secondary) }
        ForEach(
          sorted.filter {
            query.isEmpty || labels[$0].localizedCaseInsensitiveContains(query)
              || topicTitle(labels[$0]).localizedCaseInsensitiveContains(query)
          },
          id: \.self
        ) { i in
          let name = labels[i]
          let tried = store.book.triedExercises?.contains(area.key(name)) == true
          Button {
            if archive { store.book.archive(area, name, learned: false) }
            showing = false
            open(i)
          } label: {
            HStack {
              VStack(alignment: .leading, spacing: 4) {
                Text(topicTitle(name)).foregroundStyle(.primary)
                if i == labels.count - 1 && day > 0 {
                  Label("Bugünün yeni alıştırması", systemImage: "sparkles").font(.caption)
                } else if tried {
                  Label("Daha önce çalıştın", systemImage: "clock.arrow.circlepath").font(.caption)
                    .foregroundStyle(.secondary)
                }
              }
              Spacer()
              if archive {
                Label("Geri al", systemImage: "arrow.uturn.backward")
              } else if i == current {
                Image(systemName: "checkmark.circle.fill")
              }
            }
          }
        }
      }.navigationTitle(track.name).navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query)
        .toolbar {
          ToolbarItem(placement: .cancellationAction) { Button("Kapat") { showing = false } }
        }
    }
  }

  private func resumedIndex(_ labels: [String]) -> Int? {
    guard let saved = UserDefaults.standard.dictionary(forKey: resumeKey),
      saved["day"] as? String == ProgressBook.dayID(Date()),
      saved["scenario"] as? Int == store.book.lessonIndex,
      saved["manual"] as? Bool == (store.book.manualScenario == true),
      let label = saved["label"] as? String
    else { return nil }
    return labels.firstIndex(of: label)
  }

  private func open(_ index: Int?) {
    store.stopSpeech()
    let names = titles
    if let index, names.indices.contains(index) {
      UserDefaults.standard.set(
        [
          "day": ProgressBook.dayID(Date()), "label": names[index],
          "scenario": store.book.lessonIndex, "manual": store.book.manualScenario == true,
        ], forKey: resumeKey)
    } else {
      UserDefaults.standard.removeObject(forKey: resumeKey)
    }
    choice = index
    run = UUID()
    withAnimation(reduced ? nil : .easeInOut(duration: 0.2)) {
      scroll.scrollTo(area.rawValue, anchor: .top)
    }
  }
}
