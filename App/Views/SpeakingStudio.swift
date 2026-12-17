import SwiftUI

struct SpeakingStudio: View {
  let track: Track
  var body: some View {
    let topics = SpeakingTopic.list(for: track)
    let parts = topics.map(\.part).reduce(into: [String]()) { list, part in
      if !list.contains(part) { list.append(part) }
    }
    List {
      Section {
        HStack(spacing: 14) {
          Lumi(mood: .playful).frame(width: 76, height: 76)
          VStack(alignment: .leading, spacing: 6) {
            Text(track.name).font(.headline)
            Text("Bir konu seç, Almanca konuş ve iki takip sorusunu yanıtla.").font(.subheadline)
          }
        }
      } footer: {
        Text(
          "Süre ilk yanıtın çalışma hedefidir. İki soru ek pratiktir. Bu tur resmî sınav puanı vermez."
        )
      }
      ForEach(parts, id: \.self) { part in
        Section {
          ForEach(topics.filter { $0.part == part }) { topic in
            NavigationLink {
              SpeakingPractice(track: track, topic: topic)
            } label: {
              HStack {
                Text(topic.title).font(.body.weight(.medium))
                Spacer()
                Label(SpeakingRound.clock(Double(topic.seconds)), systemImage: "timer")
                  .font(.subheadline.monospacedDigit()).foregroundStyle(.secondary)
              }.padding(.vertical, 5)
            }
          }
        } header: {
          Text(part).textCase(nil).font(.headline)
        }
      }
    }.studyList().navigationTitle("Sprechen")
  }
}

private struct SpeakingPractice: View {
  let track: Track
  @EnvironmentObject private var store: StudyStore
  @Environment(\.scenePhase) private var phase
  @AppStorage("translation") private var language = "TR"
  @StateObject private var mic = SpeakingRecorder()
  @State private var round: SpeakingRound
  @State private var feedback: SpeakingFeedback?
  @State private var job: Task<Void, Never>?
  @State private var busy: String?
  @State private var problem = ""
  @State private var typing = false
  @State private var draft = ""
  @State private var showAppleConsent = false
  @State private var originalDuration: TimeInterval?
  @FocusState private var writing: Bool

  init(track: Track, topic: SpeakingTopic) {
    self.track = track
    _round = State(initialValue: SpeakingRound(topic: topic))
  }
  var body: some View {
    ScrollViewReader { reader in
      Page {
        VStack(alignment: .leading, spacing: 8) {
          Text(track.name + " · " + round.topic.part).font(.subheadline).foregroundStyle(.secondary)
          HStack {
            Text(round.topic.title).font(.title2.bold())
            Spacer()
            Text("\(round.answers.count) / 3").font(.headline.monospacedDigit())
          }
          ProgressView(value: Double(round.answers.count), total: 3).tint(.indigo)
        }.id("top")
        if let feedback {
          SpeakingResult(round: round, feedback: feedback)
          Button("Son yanıtı düzelt") { editPrevious() }
          Button("Yeniden çalış") { reset() }.primaryAction()
        } else if let prompt = round.prompt {
          promptCard(prompt)
          if busy == nil {
            if typing { textEntry } else { voiceEntry }
            if !problem.isEmpty {
              Text(problem).foregroundStyle(.red)
              if !typing, let url = URL(string: UIApplication.openSettingsURLString) {
                Link("Ayarları aç", destination: url)
              }
            }
            if !mic.recording && !typing && !round.answers.isEmpty {
              Button("Son yanıtı düzelt") { editPrevious() }
            }
          }
        }
        if let busy {
          HStack {
            ProgressView()
            Text(L(busy)).font(.callout)
            if mic.processing > 1 { Text("· \(mic.processing)") }
          }
          Button("İptal") { cancelWork() }
        }
        if !round.answers.isEmpty { transcript }
        if feedback == nil && !mic.recording && busy == nil {
          if let reason = LumiAssistant.unavailable {
            Text(L(reason) + " " + L("Hazır sorular ve sınırlı kural kontrolü kullanılacak."))
              .font(.footnote).foregroundStyle(.secondary)
          }
          Text(
            "Kayıt geçicidir. Sesin yalnızca bu kayıt için onay verirsen Apple’a gönderilebilir."
          )
          .font(.footnote).foregroundStyle(.secondary)
        }
      }
      .onChange(of: round.answers.count) { _, _ in reader.scrollTo("top", anchor: .top) }
    }
    .navigationTitle("Sprechen").navigationBarTitleDisplayMode(.inline)
    .toolbar { ToolbarItem(placement: .topBarTrailing) { QuietButton() } }
    .onDisappear { cancelWork() }
    .onChange(of: phase) { _, next in
      if next == .background {
        let wasRecording = mic.recording
        cancelWork()
        if wasRecording { problem = L("Kayıt kesildi. Yanıtı tekrar kaydet.") }
      }
    }
  }

  private func promptCard(_ prompt: String) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      HStack {
        Label(
          round.answers.isEmpty ? L("İlk anlatım") : L("Takip sorusu {0} / 2", round.answers.count),
          systemImage: round.answers.isEmpty ? "text.bubble" : "questionmark.bubble"
        )
        .font(.headline).foregroundStyle(.indigo)
        Spacer()
        if !mic.recording && busy == nil {
          Button {
            mic.stopPlayback()
            store.say(prompt)
          } label: {
            Image(systemName: "speaker.wave.2.fill").frame(width: 44, height: 44)
          }.accessibilityLabel("Dinle")
        }
      }
      Text(prompt).font(.title3).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
      if round.answers.isEmpty {
        Label(round.topic.move.focus, systemImage: "scope").font(.subheadline)
        Text(L("Hedef süre · {0}", SpeakingRound.clock(Double(round.topic.seconds))))
          .font(.subheadline.monospacedDigit())
      } else {
        Text(round.questions?.generated == true ? L("Lumi · Yapay zekâ") : L("Hazır soru"))
          .font(.caption).foregroundStyle(.secondary)
      }
    }.panel()
  }

  @ViewBuilder private var voiceEntry: some View {
    if let start = mic.started {
      TimelineView(.periodic(from: start, by: 1)) { context in
        let elapsed = max(0, context.date.timeIntervalSince(start))
        let goal = Double(round.topic.seconds)
        VStack(spacing: 8) {
          Text(SpeakingRound.clock(elapsed)).font(.largeTitle.bold().monospacedDigit())
          if round.answers.isEmpty {
            ProgressView(value: min(goal, elapsed), total: goal).tint(
              elapsed > goal ? .orange : .indigo)
          }
        }.frame(maxWidth: .infinity)
      }
      if !mic.automatic {
        Text("Süre ölçülüyor. Kaydı durdurduğunda dinleyip metni ekleyebilirsin.")
          .font(.subheadline).foregroundStyle(.secondary)
      }
      Button {
        finish()
      } label: {
        Label(
          mic.automatic ? L("Durdur ve gönder") : L("Kaydı durdur"), systemImage: "stop.circle.fill"
        ).frame(maxWidth: .infinity)
      }.primaryAction().tint(.red)
        .task {
          while !Task.isCancelled, mic.recording {
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled, mic.recording else { return }
            if mic.interrupted {
              cancelWork()
              problem = L("Kayıt kesildi. Yanıtı tekrar kaydet.")
              return
            }
            if Date().timeIntervalSince(start) >= 360 {
              finish()
              return
            }
          }
        }
      Button("Kaydı sil") { cancelWork() }
    } else {
      Button {
        startRecording()
      } label: {
        Label("Konuşmaya başla", systemImage: "mic.fill").frame(maxWidth: .infinity)
      }.primaryAction()
      Button("Yanıtımı yazacağım") {
        store.stopSpeech()
        problem = ""
        typing = true
        writing = true
      }
    }
  }
  private func reviewControls(_ seconds: TimeInterval) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      Label(L("Kaydın · {0}", SpeakingRound.clock(seconds)), systemImage: "waveform").font(
        .headline)
      if draft.isEmpty {
        Text("Kaydını dinle ve söylediğini Almanca yaz. Süren korunur.")
          .font(.subheadline)
      }
      HStack {
        Button {
          store.stopSpeech()
          do { try mic.play() } catch { problem = L("Kayıt okunamadı. Tekrar dene.") }
        } label: {
          Label("Kaydı dinle", systemImage: "play.fill")
        }
        Button {
          mic.stopPlayback()
        } label: {
          Image(systemName: "stop.fill").frame(minWidth: 44, minHeight: 44)
        }.accessibilityLabel("Durdur")
      }.buttonStyle(.bordered)
      if mic.canAskApple && draft.isEmpty {
        Button("Apple ile yazıya çevir") {
          mic.stopPlayback()
          showAppleConsent = true
        }.confirmationDialog(
          "Bu kaydı Apple ile yazıya çevir?", isPresented: $showAppleConsent,
          titleVisibility: .visible
        ) {
          Button("Yalnız bu kayda izin ver") { finish(useApple: true) }
          Button("İptal", role: .cancel) {}
        } message: {
          Text(
            "Konuşma tanıma için bu ses kaydı Apple sunucularına gönderilebilir. İzin vermeden de metni kendin yazabilirsin."
          )
        }
      }
    }.panel()
  }

  @ViewBuilder private var textEntry: some View {
    if mic.reviewing, let originalDuration { reviewControls(originalDuration) }
    TextField("Almanca yanıtın", text: $draft, axis: .vertical)
      .lineLimit(3...10).textFieldStyle(.roundedBorder).autocorrectionDisabled().focused($writing)
    if originalDuration == nil { Text("Yazılı yanıtta süre ölçülmez.").font(.footnote) }
    Button("Yanıtı gönder") {
      guard let answer = SpokenAnswer(draft, seconds: originalDuration) else { return }
      writing = false
      store.stopSpeech()
      busy = "Yanıt işleniyor…"
      job = Task { await submit(answer) }
    }.primaryAction().disabled(SpokenAnswer(draft, seconds: originalDuration) == nil)
    Button(mic.reviewing ? L("Kaydı sil ve yeniden dene") : L("Mikrofona dön")) {
      mic.cancel()
      typing = false
      problem = ""
      originalDuration = nil
      draft = ""
    }
  }
  private var transcript: some View {
    let snapshot = round
    return DisclosureGroup("Konuşma dökümü") {
      ForEach(snapshot.answers.indices, id: \.self) { i in
        VStack(alignment: .leading, spacing: 6) {
          Text(snapshot.prompts[i]).font(.subheadline.bold())
          Text(snapshot.answers[i].text).textSelection(.enabled)
          if let time = snapshot.answers[i].seconds {
            Text(SpeakingRound.clock(time)).font(.caption.monospacedDigit())
          }
        }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8)
      }
    }.panel()
  }
  private func startRecording() {
    problem = ""
    busy = "Mikrofon hazırlanıyor…"
    store.stopSpeech()
    job = Task {
      do {
        try await mic.begin()
        if !Task.isCancelled { busy = nil }
      } catch { failed(error) }
    }
  }
  private func finish(useApple: Bool = false) {
    guard busy == nil, useApple ? mic.reviewing : mic.recording else { return }
    busy = "Almanca konuşman yazıya çevriliyor…"
    job = Task {
      do {
        let capture: RecordedTurn
        if useApple {
          capture = try await mic.transcribeWithApproval()
        } else {
          capture = try await mic.finish()
        }
        try Task.checkCancellation()
        if let answer = capture.automaticAnswer {
          await submit(answer)
        } else {
          draft = capture.text
          originalDuration = capture.duration
          if !draft.isEmpty {
            problem = L("Kaydın bir bölümü anlaşılamadı. […] işaretli yeri kontrol edip gönder.")
          } else {
            problem = useApple ? L("Yazıya çevirme başarısız oldu. Kaydın hâlâ burada.") : ""
          }
          busy = nil
          typing = true
        }
      } catch { failed(error) }
    }
  }
  private func submit(_ answer: SpokenAnswer) async {
    guard !Task.isCancelled else { return }
    mic.cancel()
    problem = ""
    var next = round
    if next.answers.isEmpty {
      busy = "İki takip sorusu hazırlanıyor…"
      let pair = await SpeakingCoach.questions(answer, track: track, topic: next.topic)
      guard !Task.isCancelled else { return }
      next.submit(answer, followUps: pair)
    } else {
      next.submit(answer)
    }
    if next.complete {
      busy = "Yanıtların değerlendiriliyor…"
      let result = await SpeakingCoach.report(next, track: track, language: language)
      guard !Task.isCancelled else { return }
      feedback = result
      store.book.tasks.insert(Skill.speak.rawValue)
    } else if let prompt = next.prompt, !store.isSilent {
      store.say(prompt)
    }
    round = next
    busy = nil
    typing = false
    draft = ""
    originalDuration = nil
  }
  private func editPrevious() {
    store.stopSpeech()
    guard let previous = round.undo() else { return }
    feedback = nil
    draft = previous.text
    originalDuration = previous.seconds
    typing = true
    problem = ""
  }
  private func failed(_ error: Error) {
    guard !Task.isCancelled else { return }
    busy = nil
    mic.cancel()
    problem = error is Notice ? error.localizedDescription : L("Kayıt okunamadı. Tekrar dene.")
  }
  private func cancelWork() {
    job?.cancel()
    showAppleConsent = false
    job = nil
    mic.cancel()
    store.stopSpeech()
    busy = nil
  }
  private func reset() {
    cancelWork()
    round = SpeakingRound(topic: round.topic)
    feedback = nil
    problem = ""
  }
}

private struct SpeakingResult: View {
  let round: SpeakingRound
  let feedback: SpeakingFeedback
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Lumi(mood: .happy).frame(width: 62, height: 62)
        VStack(alignment: .leading) {
          Text("Konuşma geri bildirimi").font(.title3.bold())
          Text(feedback.generated ? L("Lumi · Yapay zekâ") : L("Sınırlı kural kontrolü"))
            .font(.caption).foregroundStyle(.secondary)
        }
      }
      if let total = round.total {
        Label(L("Toplam kayıt · {0}", SpeakingRound.clock(total)), systemImage: "timer")
          .font(.headline.monospacedDigit())
        ForEach(round.answers.indices, id: \.self) { i in
          HStack {
            Text(i == 0 ? L("İlk anlatım") : L("Takip sorusu {0} / 2", i))
            Spacer()
            Text(round.answers[i].seconds.map(SpeakingRound.clock) ?? L("Yazılı")).monospacedDigit()
          }.font(.subheadline)
        }
        Text(L("Hedef süre · {0}", SpeakingRound.clock(Double(round.topic.seconds))))
      }
      Text(round.timing)
    }.panel()
    row("textformat.abc", L("Dil bilgisi"), feedback.grammar)
    row("checklist", L("Sınav formatına uygunluk"), feedback.format)
    row("arrow.up.right.circle", L("Sonraki adım"), feedback.next)
    Text(
      "Geri bildirim konuşma dökümüne dayanır. Tanıma hataları olabilir. Telaffuz ve resmî puan değerlendirilmez."
    )
    .font(.footnote).foregroundStyle(.secondary)
  }
  private func row(_ icon: String, _ title: String, _ text: String) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      Label(title, systemImage: icon).font(.headline).foregroundStyle(.indigo)
      Text(text).lineSpacing(3).textSelection(.enabled)
    }.panel()
  }
}
