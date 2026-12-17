import SwiftUI

struct PhraseLibrary: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @AppStorage("translation") private var language = "TR"
  @State private var search = ""
  @State private var scene = ""
  var body: some View {
    let initial = Phrase.starter[track.level] ?? []
    let day = store.book.publication
    let history = day > 1 ? (1..<day).reversed().flatMap { Phrase.newPair(track, day: $0) } : []
    let today = day == 0 ? Array(initial.prefix(2)) : Phrase.newPair(track, day: day)
    let scenes = Set((initial + today + history).map(\.scene))
    List {
      Section {
        Picker("Durum", selection: $scene) {
          Text("Tümü").tag("")
          ForEach(scenes.sorted(), id: \.self) { value in Text(L(value)).tag(value) }
        }
        LanguagePicker()
      }
      Section(L("Bugünün kalıpları · {0}", track.level.rawValue)) { rows(today) }
      Section("Başlangıç kalıpları") { rows(day == 0 ? Array(initial.dropFirst(2)) : initial) }
      if !history.isEmpty { Section("Önceki günler") { rows(history) } }
    }
    .studyList().navigationTitle("Kalıp cümleler").searchable(text: $search)
    .onDisappear { store.stopSpeech() }
  }
  private func rows(_ values: [Phrase]) -> some View {
    let matches = values.filter { item in
      (scene.isEmpty || scene == item.scene)
        && (search.isEmpty
          || [item.german, item.turkish, item.english].contains {
            $0.localizedCaseInsensitiveContains(search)
          })
    }
    return ForEach(matches.indices, id: \.self) { index in
      let item = matches[index]
      VStack(alignment: .leading, spacing: 8) {
        HStack {
          Text(L(item.scene)).font(.caption.bold()).foregroundStyle(.indigo)
          Spacer()
          Button {
            store.say(item.german)
          } label: {
            Image(systemName: "speaker.wave.2.fill").frame(width: 44, height: 44)
          }.buttonStyle(.borderless).accessibilityLabel("Almanca dinle")
        }
        StudyText(text: item.german, bold: true)
        if language != "DE" { Text(item.translation(language)).foregroundStyle(.secondary) }
      }.padding(.vertical, 4)
    }
  }
}
