import SwiftUI

struct ModuleMock: View {
  let edition: any PracticeEdition
  @AppStorage("translation") private var language = "TR"
  @EnvironmentObject private var store: StudyStore
  @StateObject private var player = DialoguePlayer()
  @State private var plays = [ExamModule: Int]()
  @State private var drafts = [ExamModule: String]()
  @State private var answers = [ExamModule: [Int: Int]]()
  @State private var done = false
  @State private var confirm = false

  private var track: Track { edition.track }
  private var modules: [ExamModule] { track.modules }

  var body: some View {
    Page {
      Text(verbatim: track.name).font(.headline)
      ForEach(modules, id: \.self) { module in
        let questions = edition.questions(for: module, language: language)
        Text(verbatim: module.rawValue).font(.title2.bold())
        if module == .read || module == .readWrite { Text(verbatim: edition.passage(for: module)).panel() }
        if module.usesAudio { listening(module) }
        ForEach(questions.indices, id: \.self) { i in
          question(questions[i], at: i, module: module)
        }
        if let prompt = edition.writing(for: module) {
          Text(verbatim: prompt).font(.headline)
          TextField(
            "Yanıtın", text: Binding(get: { drafts[module] ?? "" }, set: { drafts[module] = $0 }),
            axis: .vertical
          )
          .lineLimit(5...12).panel().disabled(done)
          if done {
            WritingFeedback(prompt: prompt, draft: drafts[module] ?? "", level: track.level)
          }
        }
        if module == .speak {
          NavigationLink {
            SpeakingPractice(track: track, topic: edition.speaking, isMock: true)
          } label: {
            Label("Konuşmayı başlat", systemImage: "mic.fill")
          }
        }
        Divider()
      }
      if done {
        let totals = modules.map { score($0) }
        Text(
          L(
            "Nesnel sorular · {0} / {1} doğru", totals.map(\.0).reduce(0, +),
            totals.map(\.1).reduce(0, +))
        ).font(.headline)
        Button("Tekrar dene") {
          answers = [:]
          drafts = [:]
          plays = [:]
          done = false
        }
      } else {
        Button("Yanıtlarını kontrol et") { confirm = true }.primaryAction()
      }
    }.navigationTitle(edition.examTitle).navigationBarTitleDisplayMode(.inline)
      .confirmationDialog("Yanıtlar kilitlensin mi?", isPresented: $confirm) {
        Button("Teslim et") {
          player.stop()
          done = true
        }
      }.onDisappear { player.stop() }
  }

  private func score(_ module: ExamModule) -> (Int, Int) {
    let list = edition.questions(for: module, language: language)
    return (list.indices.filter { answers[module]?[$0] == list[$0].correct }.count, list.count)
  }

  @ViewBuilder private func listening(_ module: ExamModule) -> some View {
    let audio = module == .listen ? edition.examAudio : edition.dialogue
    if done {
      Text(verbatim: audio.turns.joined(separator: "\n")).panel()
    } else {
      let left = ListeningFormat(track: track).repetitions - (plays[module] ?? 0)
      Text(L("Dinleme hakkı · {0}", left))
      Button("Kaydı dinle", systemImage: "waveform") {
        if store.isSilent {
          store.say(audio.turns.joined(separator: " "))
          return
        }
        player.play(audio) { plays[module, default: 0] += 1 }
      }.disabled(player.playing || left == 0)
      if player.missingVoice { Text("Almanca ses bulunamadı.") }
    }
  }

  private func question(_ item: ModuleQuestion, at index: Int, module: ExamModule) -> some View {
    let selected = answers[module]?[index]
    return VStack(alignment: .leading, spacing: 10) {
      Text(verbatim: "\(index + 1). " + item.text).font(.headline)
      ForEach(item.choices.indices, id: \.self) { i in
        Button {
          answers[module, default: [:]][index] = i
        } label: {
          Label(item.choices[i], systemImage: selected == i ? "largecircle.fill.circle" : "circle")
        }.disabled(done || (module.usesAudio && plays[module] == nil))
      }
      if done {
        Label(
          item.choices[item.correct],
          systemImage: selected == item.correct ? "checkmark.circle" : "xmark.circle")
        Text(verbatim: item.explanation).font(.subheadline)
      }
    }.panel()
  }
}
