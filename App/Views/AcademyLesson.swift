import SwiftUI

struct AcademyMap: View {
  let level: Level
  @EnvironmentObject private var store: StudyStore
  private var topics: [AcademyTopic] { AcademyTopic.course(level) }

  private func unit(_ i: Int) -> String {
    switch level {
    case .A1: return [L("Kendini tanıt"), L("Nesneler ve sorular"), L("Günlük hayat")][i]
    case .A2: return [L("Yer ve yön"), L("Fiiller ve edatlar"), L("Zaman ve koşul")][i]
    case .B1: return [L("Fiiller ve edatlar"), L("Cümleleri bağla"), L("Amaç ve istek")][i]
    case .B2: return [L("İsimler ve edatlar"), L("Görüşünü açıkla"), L("Resmî dil ve varsayımlar")][i]
    case .C1, .C2: return [L("Cümleler arası ilişkiler"), L("Resmî anlatım")][i]
    }
  }

  var body: some View {
    if !topics.isEmpty {
      Section("Lumi Akademi") {
        let count = topics.reduce(0) { $0 + (store.book.academy?[$1.id]?.solved.count ?? 0) }
        VStack(alignment: .leading, spacing: 12) {
          HStack {
            Lumi(mood: .playful).frame(width: 68, height: 68)
            VStack(alignment: .leading) {
              Text(L("{0} · Dil bilgisi yolculuğum", level.rawValue)).font(.headline)
              Text(L("{0} / {1} alıştırma doğru", count, topics.count * 20)).font(.subheadline)
            }
          }
          ProgressView(value: Double(count), total: Double(topics.count * 20)).tint(.indigo)
          NavigationLink {
            AcademyLesson(plan: AcademyTopic.daily(level, book: store.book), daily: true)
          } label: {
            Label("Günlük çalışma · 5 dk", systemImage: "timer")
          }
        }.padding(.vertical, 6)
        let nextID = topics.first { (store.book.academy?[$0.id]?.solved.count ?? 0) < 20 }?.id
        ForEach(Array(topics.enumerated()), id: \.element.id) { index, topic in
          if index % 5 == 0 {
            Text(L("Adım {0} · {1}", index / 5 + 1, unit(index / 5))).font(.headline).foregroundStyle(.indigo)
          }
          let entry = store.book.academy?[topic.id] ?? AcademyRecord()
          let pending =
            store.book.rules?[topic.id] != nil || entry.retry != nil
            || (entry.memory.last != nil && entry.memory.due <= Date())
          NavigationLink {
            AcademyLesson(plan: topic.next(entry, count: 5))
          } label: {
            HStack {
              Image(
                systemName: pending
                  ? "arrow.clockwise.circle.fill"
                  : entry.solved.count == 20 ? "checkmark.circle.fill" : "circle"
              )
              .foregroundStyle(pending ? Color.orange : Color.indigo)
              VStack(alignment: .leading) {
                Text(verbatim: topic.title).font(.headline)
                if pending {
                  Text("Tekrar önerisi").font(.caption).foregroundStyle(.secondary)
                } else if topic.id == nextID {
                  Text("Sıradaki konu").font(.caption).foregroundStyle(.indigo)
                }
              }
              Spacer()
              Text(verbatim: "\(entry.solved.count) / 20").monospacedDigit().font(.caption)
            }
          }
        }
      }
    }
  }
}

private struct AcademyLesson: View {
  @EnvironmentObject private var store: StudyStore
  @Environment(\.dismiss) private var dismiss
  @State private var plan: [AcademyExercise]
  @State private var intro = true
  @State private var index = 0
  @State private var hits = 0
  @State private var missed = [AcademyExercise]()
  let daily: Bool
  init(plan: [AcademyExercise], daily: Bool = false) {
    _plan = State(initialValue: plan)
    self.daily = daily
  }
  var body: some View {
    Page {
      if let first = plan.first {
        if intro {
          HStack {
            Lumi(mood: .curious).frame(width: 80, height: 80)
            Text(daily ? L("Günlük çalışma · 5 dk") : first.topic.title).font(.title2.bold())
          }
          if daily {
            Text("Önce hataların ve zamanı gelen tekrarlar, sonra yeni konular.")
            ForEach(plan) { item in
              Label(item.topic.title, systemImage: "circle.dotted")
            }
          } else {
            GrammarOverview(rule: first.topic.rule).panel()
            VStack(alignment: .leading, spacing: 12) {
              XRay(showHint: false, rule: first.topic.rule, variant: 0)
              Button("Dinle", systemImage: "speaker.wave.2.fill") {
                store.say(first.topic.exercises[0].sentence)
              }
            }.panel()
            if ["A2_ORT", "A2_ZIEL"].contains(first.topic.id) {
              AcademyLocation()
            } else {
              StudyText(text: first.topic.exercises[1].sentence).panel()
            }
          }
          Button("Alıştırmaya başla") { intro = false }.primaryAction()
        } else if plan.indices.contains(index) {
          let current = plan[index]
          HStack {
            Text("Dil bilgisi çalışması").font(.headline)
            Spacer()
            Text(verbatim: "\(index + 1) / \(plan.count)").monospacedDigit()
          }
          ProgressView(value: Double(index), total: Double(plan.count)).tint(.indigo)
          AcademyQuestion(exercise: current) { correct in
            if correct { hits += 1 } else { missed.append(current) }
          } advance: {
            store.stopSpeech()
            index += 1
          }.id(current.id)
        } else {
          HStack {
            Lumi(mood: .happy).frame(width: 64, height: 64)
            Text(L("{0} / {1} alıştırma doğru", hits, plan.count)).font(.title2.bold())
          }
          if !missed.isEmpty {
            Button("Yanlışları tekrar çöz") {
              plan = missed
              missed = []
              hits = 0
              index = 0
            }.buttonStyle(.bordered)
          }
          AcademyTransfer(topic: missed.first?.topic ?? first.topic)
          if !daily {
            Button("Sonraki beş alıştırma") {
              let record = store.book.academy?[first.topic.id] ?? AcademyRecord()
              plan = first.topic.next(record, count: 5)
              missed = []
              hits = 0
              index = 0
            }.buttonStyle(.bordered)
          }
          Button("Kapat") { dismiss() }
        }
      }
    }.navigationTitle("Lumi Akademi").navigationBarTitleDisplayMode(.inline)
      .onDisappear { store.stopSpeech() }
  }
}

private struct AcademyLocation: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      ForEach([false, true], id: \.self) { moving in
        HStack(spacing: 16) {
          VStack(spacing: 0) {
            HStack(spacing: 1) {
              Image(systemName: "book.closed.fill").foregroundStyle(.indigo)
              if moving { Image(systemName: "arrow.down.right").foregroundStyle(.orange) }
            }.offset(x: moving ? -14 : 0, y: moving ? -10 : 0)
            Image(systemName: "table.furniture.fill").font(.title)
          }.frame(width: 56)
          VStack(alignment: .leading) {
            Text(verbatim: moving ? "Wohin? · Akkusativ" : "Wo? · Dativ").font(.subheadline.bold())
            Text(verbatim: moving ? "Ich lege das Buch auf " : "Das Buch liegt auf ")
              + Text(verbatim: moving ? "den" : "dem").bold().foregroundColor(.indigo)
              + Text(verbatim: " Tisch.")
          }
        }
      }
    }.panel()
  }
}

private struct AcademyQuestion: View {
  let exercise: AcademyExercise
  let scored: (Bool) -> Void
  let advance: () -> Void
  @EnvironmentObject private var store: StudyStore
  @State private var response: String?
  @State private var input = ""
  @State private var chosen = [Int]()
  @State private var order = [Int]()
  @State private var choices = [String]()
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      if let response {
        let correct = exercise.matches(response)
        Label(
          correct ? L("Doğru") : L("Tekrar listene eklendi."),
          systemImage: correct ? "checkmark.circle.fill" : "arrow.clockwise"
        )
        .foregroundStyle(correct ? Color.green : Color.orange)
        if !correct && !response.isEmpty { Text(response).strikethrough().foregroundStyle(.red) }
        XRay(rule: exercise.topic.rule, variant: 0, input: exercise.prompt)
        Button("Dinle", systemImage: "speaker.wave.2") { store.say(exercise.sentence) }
        Button("Devam", action: advance).primaryAction()
      } else {
        DisclosureGroup("İpucu") { Text(verbatim: exercise.topic.title) }.font(.subheadline)
        switch exercise.kind {
        case .choose:
          Text("Boşluğa uygun seçeneği bul.").font(.subheadline)
          Text(verbatim: exercise.prompt).font(.title2.bold())
          ForEach(choices, id: \.self) { option in
            Button(
              exercise.prompt.hasPrefix("___")
                ? option.prefix(1).uppercased() + option.dropFirst() : option
            ) { check(option) }.buttonStyle(.bordered).controlSize(.large)
          }
        case .order:
          Text("Dinlediğin cümleyi sırayla kur.").font(.headline)
          listen
          Text(verbatim: assembled.isEmpty ? "＋" : assembled)
            .font(.title3).frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
            .padding(8).background(.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
            .dropDestination(for: String.self) { items, _ in
              guard let key = items.first, let i = order.first(where: { key == tokenID($0) }),
                !chosen.contains(i)
              else { return false }
              chosen.append(i)
              return true
            }
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))]) {
            ForEach(order, id: \.self) { i in
              Button(exercise.tokens[i]) { chosen.append(i) }.buttonStyle(.bordered).draggable(
                tokenID(i)
              ).disabled(chosen.contains(i))
            }
          }
          Button("Geri al") { _ = chosen.popLast() }.disabled(chosen.isEmpty)
          Button("Kontrol et") { check(assembled) }.primaryAction().disabled(
            chosen.count != order.count)
        case .fill, .dictate:
          if exercise.kind == .dictate {
            Text("Duyduğun cümleyi yaz.").font(.headline)
            listen
          } else {
            Text("Eksik ifadeyi yaz.").font(.headline)
            Text(verbatim: String(repeating: "•", count: exercise.answer.count)).tracking(2)
              .foregroundStyle(.secondary)
            Text(verbatim: exercise.prompt).font(.title2.bold())
          }
          TextField("Almanca yanıtın", text: $input, axis: .vertical).autocorrectionDisabled()
            .textInputAutocapitalization(.never).textFieldStyle(.roundedBorder)
          Button("Kontrol et") { check(input) }.primaryAction().disabled(
            input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        Button("Bilmiyorum, göster") { check("") }.font(.subheadline)
      }
    }.panel().onAppear {
      if choices.isEmpty {
        order = exercise.tokens.indices.shuffled()
        choices = exercise.topic.rule.options.shuffled()
      }
    }
  }
  private var listen: some View {
    VStack(alignment: .leading) {
      Button("Dinle", systemImage: "speaker.wave.2") { store.say(exercise.sentence) }
      if store.isSilent {
        Text(verbatim: exercise.sentence)
      } else {
        DisclosureGroup("Sesi kullanamıyorsan cümleyi göster.") {
          Text(verbatim: exercise.sentence)
        }.font(.caption)
      }
    }
  }
  private func tokenID(_ i: Int) -> String { exercise.id + "/" + String(i) }
  private var assembled: String { chosen.map { exercise.tokens[$0] }.joined(separator: " ") }
  private func check(_ text: String) {
    guard response == nil else { return }
    response = text
    let correct = exercise.matches(text)
    store.book.recordAcademy(exercise, correct: correct)
    scored(correct)
    store.feedback(correct)
  }
}

private struct AcademyTransfer: View {
  let topic: AcademyTopic
  @EnvironmentObject private var store: StudyStore
  @StateObject private var mic = SpeakingRecorder()
  @State private var draft = ""
  @State private var report = ""
  @State private var work: Task<Void, Never>?
  @AppStorage("translation") private var language = "TR"

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Label("Şimdi sen söyle veya yaz", systemImage: "bubble.left.and.text.bubble.right").font(
        .headline)
      Text(verbatim: topic.title).foregroundStyle(.indigo)
      StudyText(text: topic.transfer)
      TextField("Almanca yanıtın", text: $draft, axis: .vertical).lineLimit(2...6)
        .autocorrectionDisabled().textFieldStyle(.roundedBorder)
        .disabled(work != nil || mic.recording).onChange(of: draft) { _, _ in report = "" }
      Button(
        mic.recording ? L("Kaydı durdur") : L("Konuşmaya başla"),
        systemImage: mic.recording ? "stop.fill" : "mic.fill"
      ) {
        record()
      }.buttonStyle(.bordered).disabled(work != nil)
      if mic.reviewing {
        Button("Kaydı dinle") {
          do { try mic.play() } catch { report = error.localizedDescription }
        }
        Text("Kaydı dinleyip metni düzeltebilirsin. Ses bu cihazda kalır.").font(.caption)
      }
      if draft.count > 700 {
        Text("Yalnızca ilk 700 karakteri kontrol edebilirsin. Yanıtını kısalt.").font(.caption)
      }
      Button("Kontrol et") { evaluate() }.primaryAction()
        .disabled(
          work != nil || mic.recording || !draft.contains(where: \.isLetter) || draft.count > 700)
      if work != nil { ProgressView() }
      if !report.isEmpty {
        corrections
        Text(report).font(.callout)
        Text("Bu turdaki örnek yanıt").font(.caption.bold())
        Text(verbatim: topic.exercises[0].sentence).italic()
      }
    }.panel().onDisappear {
      work?.cancel()
      mic.cancel()
    }
  }

  private var corrections: some View {
    ForEach(GrammarSignal.detect(draft), id: \.error) { fix in
      Text(fix.error).strikethrough().foregroundColor(.red) + Text(verbatim: " → ")
        + Text(fix.correction).bold().foregroundColor(.green)
    }
  }

  private func record() {
    store.stopSpeech()
    report = ""
    work = Task {
      defer { work = nil }
      do {
        if mic.recording {
          let capture = try await mic.finish()
          try Task.checkCancellation()
          if !capture.text.isEmpty {
            draft = draft.isEmpty ? capture.text : draft + " " + capture.text
          }
        } else {
          try await mic.begin(hints: .none)
        }
      } catch {
        if !Task.isCancelled { report = error.localizedDescription }
      }
    }
  }

  private func evaluate() {
    mic.stopPlayback()
    store.book.noteGrammar(in: draft)
    let fallback =
      topic.rule.explanation(language) + "\n" + L("Sınırlı kontrol. Yanıtını örnekle karşılaştır.")
    guard LumiAssistant.unavailable == nil else {
      report = fallback
      return
    }
    work = Task {
      defer { work = nil }
      let reply = try? await LumiAssistant.respond(
        "Give brief practice feedback in \(language) on the German answer to ‘\(topic.transfer)’ at \(topic.id.prefix(2)). Check \(topic.title), explain one concrete improvement and show a German example. No scores.",
        input: draft)
      if !Task.isCancelled { report = reply ?? fallback }
    }
  }
}
