import SwiftUI

struct MissionView: View {
  let mission: Mission
  @EnvironmentObject private var store: StudyStore
  @EnvironmentObject private var weather: LocalWeather
  @State private var issue: String?
  @FocusState private var composing: Bool
  @State private var turn = -1
  @State private var answers: [String] = []
  @State private var questions: [String] = []
  @State private var typed = ""
  @State private var started = Date()
  @State private var busy = false
  @State private var pending: Task<Void, Never>?
  @State private var token = UUID()
  @State private var image: Image?
  @State private var useAI = true
  @State private var finished = false
  var body: some View {
    Page {
      if turn < 0 {
        Label("Hazırlık · 5 kalıp", systemImage: mission.icon).font(.title2.bold())
        ForEach(mission.phrases, id: \.self) { phrase in
          HStack {
            StudyText(text: phrase)
            Button {
              store.say(phrase)
            } label: {
              Image(systemName: "speaker.wave.2").frame(width: 44, height: 44)
            }.accessibilityLabel("Dinle")
          }.panel()
        }
        ForEach(mission.goals, id: \.self) { Text("• " + L($0)) }
        if LumiAssistant.unavailable == nil { Toggle("Lumi ile pratik", isOn: $useAI) }
        Button("Başla · 60–90 sn") {
          started = Date()
          turn = 0
          ask(mission.questions[0])
        }.primaryAction()
      } else if turn < 3 {
        HStack {
          Text(started, style: .timer).monospacedDigit()
          Spacer()
          QuietButton()
        }
        ForEach(mission.goals.indices, id: \.self) { i in
          Label(L(mission.goals[i]), systemImage: i < turn ? "checkmark.circle.fill" : "circle")
            .fontWeight(i == turn ? .bold : .regular)
        }
        if busy {
          ProgressView()
          Button("Hazır soruyla devam et") {
            token = UUID()
            pending?.cancel()
            busy = false
            if questions.count == turn { ask(mission.questions[turn]) }
          }
        } else if questions.indices.contains(turn) {
          StudyText(text: questions[turn], size: 21, bold: true).panel()
          Button("Tekrar dinle") { store.say(questions[turn]) }
          TextField("Almanca yaz veya klavyeden dikte et", text: $typed, axis: .vertical)
            .autocorrectionDisabled().textFieldStyle(.roundedBorder)
            .focused($composing)
            .onTapGesture { store.stopSpeech() }
            .onChange(of: typed) { _, _ in issue = nil }
          if let issue {
            Label(issue, systemImage: "exclamationmark.circle").foregroundStyle(.orange)
              .fixedSize(horizontal: false, vertical: true)
          }
          DisclosureGroup("Örnek gör") { StudyText(text: mission.models[turn]) }
          Button(turn == mission.goals.count - 1 ? L("Yanıtla ve bitir") : L("Yanıtla")) { send() }.primaryAction().disabled(
            typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
      } else {
        Stamp(title: topicTitle(mission.title))
        ForEach(answers.indices, id: \.self) { i in
          VStack(alignment: .leading, spacing: 8) {
            Text(questions[i]).bold()
            Text(answers[i])
            Text("Doğal bir alternatif").font(.caption).foregroundStyle(.secondary)
            StudyText(text: mission.models[i])
          }.panel()
        }
        ShareLink(item: transcript) { Label("Diyaloğu paylaş", systemImage: "square.and.arrow.up") }
        if let image {
          ShareLink(item: image, preview: SharePreview(topicTitle(mission.title), image: image)) {
            Text("Damgayı paylaş")
          }
        }
      }
    }.navigationTitle(topicTitle(mission.title))
      .sensoryFeedback(.success, trigger: finished)
      .onDisappear {
        token = UUID()
        pending?.cancel()
        store.stopSpeech()
      }
  }
  var transcript: String {
    answers.indices.map { "\(questions[$0])\n→ \(answers[$0])\n✓ \(mission.models[$0])" }.joined(
      separator: "\n\n")
  }
  func ask(_ prompt: String) {
    questions.append(prompt)
    if !store.isSilent { store.say(prompt) }
  }
  func send() {
    guard !busy, questions.indices.contains(turn), !typed.isEmpty else { return }
    store.stopSpeech()
    let last = typed.trimmingCharacters(in: .whitespacesAndNewlines)
    composing = false
    if let problem = mission.issue(last, turn: turn) {
      issue = problem
      return
    }
    issue = nil
    answers.append(last)
    typed = ""
    turn += 1
    if turn == 3 {
      var book = store.book
      var history = book.dialogues ?? [:]
      history[mission.id] = transcript
      book.dialogues = history
      var stamps = book.stamps ?? [:]
      stamps[mission.id] = Date()
      book.stamps = stamps
      store.book = book
      let view = Stamp(title: topicTitle(mission.title)).frame(width: 320, height: 540).background(
        Color(uiColor: .systemBackground))
      let renderer = ImageRenderer(content: view.environmentObject(weather))
      renderer.scale = 3
      if let bitmap = renderer.uiImage { image = Image(uiImage: bitmap) }
      finished = true
      return
    }
    let next = mission.questions[turn]
    guard useAI, LumiAssistant.unavailable == nil else {
      ask(next)
      return
    }
    let vocabulary =
      (mission.phrases + mission.questions + mission.models + store.today.map(\.word)).joined(
        separator: " ")
    busy = true
    let request = UUID()
    token = request
    pending = Task {
      let result = try? await LumiAssistant.respond(
        "You are a German roleplay partner, CEFR \(store.track?.level.rawValue ?? "A1"). Reply briefly then ask exactly this: \(next) Use only words from: \(vocabulary). At most 2 sentences and 22 words.",
        input: String(last.prefix(300)))
      guard !Task.isCancelled, token == request else { return }
      busy = false
      if let result, result.contains(next), Mission.boundedReply(result, permitted: vocabulary) {
        ask(result)
      } else {
        ask(next)
      }
    }
  }
}

struct Stamp: View {
  let title: String
  var body: some View {
    VStack(spacing: 18) {
      Lumi(mood: .happy).frame(width: 108, height: 108)
      Text(title).font(.title2.bold())
      Text("ABGESTEMPELT").font(.headline.monospaced()).tracking(2).padding(10)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(lineWidth: 2))
        .foregroundStyle(.teal).rotationEffect(.degrees(-6))
      Text("@mitkartebitte_deutsch").font(.caption)
    }.frame(maxWidth: .infinity).padding().transition(.scale.combined(with: .opacity))
  }
}

struct QuietButton: View {
  @EnvironmentObject private var store: StudyStore
  var body: some View {
    TimelineView(.periodic(from: .now, by: 10)) { _ in
      Button(
        LocalizedStringKey(store.isSilent ? "Sesi aç" : "Sessiz · 15 dk"),
        systemImage: store.isSilent ? "speaker.slash" : "tram.fill"
      ) { store.silentMode() }
    }
  }
}
