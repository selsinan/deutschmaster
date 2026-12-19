import Combine
import SwiftUI

struct BerufExamView: View {
  let paper: BerufExam
  let owner: String
  @EnvironmentObject private var store: StudyStore
  @Environment(\.scenePhase) private var phase
  @StateObject private var player = DialoguePlayer()
  @State private var session = BerufSession()
  @State private var now = Date()
  @State private var loaded = false
  @State private var submit = false
  @State private var restart = false
  @State private var playingID: String?
  private var key: String { owner + "/beruf-paper/" + paper.id }
  private var index: Int { session.attempt.index }
  private var active: Bool { session.attempt.deadline != nil }
  private var listening: Bool { index == 2 || index == 3 }
  private var clock: String {
    let seconds = session.attempt.remaining(at: now)
    return String(format: "%02d:%02d", seconds / 60, seconds % 60)
  }
  private var currentItems: [BerufItem] { paper.sections[index].flatMap(\.items) }
  private var filled: Int {
    currentItems.filter { q in
      session.attempt.answers[q.id] != nil ||
      !(session.attempt.drafts[String(q.id)] ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }.count
  }

  var body: some View {
    Page {
      if loaded {
        if session.complete {
          results
        } else if active {
          let part = paper.sections[index][session.part]
          Text(verbatim: part.title).font(.title2.bold())
          Text(verbatim: part.text).panel()
          if part.items.contains(where: { $0.id == 10 }) { Text(verbatim: "x · Kein passender Beitrag") }
          if listening && store.isSilent { QuietButton() }
          if player.missingVoice { Text("Almanca ses bulunamadı.") }
          ForEach(part.items) { item in
            if let clip = part.clipIndex(before: item.id) { audio(part, clip) }
            itemView(item, review: false)
          }
          if session.part + 1 == paper.sections[index].count {
            Button("Bölümü teslim et") { submit = true }.primaryAction()
          }
        } else {
          overview
        }
      }
    }
    .id("\(index)-\(session.part)-\(active)")
    .navigationTitle(paper.title).navigationBarTitleDisplayMode(.inline)
    .scrollDismissesKeyboard(.interactively)
    .safeAreaInset(edge: .bottom) {
      if active && !session.complete { controls }
    }
    .confirmationDialog("Yanıtlar kilitlensin mi?", isPresented: $submit) {
      Button("Bölümü teslim et") { finish() }
    } message: {
      if !session.complete && index != 5 {
        Text(L("Bu bölümde {1} yanıttan {0} tanesi girildi.", filled, currentItems.count))
      }
    }
    .confirmationDialog("Kayıtlı yanıtların ve taslakların silinecek.", isPresented: $restart) {
      Button("Sıfırla", role: .destructive) { session = BerufSession() }
    }
    .onAppear {
      store.readingExam = true
      if !loaded, let data = UserDefaults.standard.data(forKey: key),
         let saved = try? JSONDecoder().decode(BerufSession.self, from: data),
         saved.valid(for: paper) { session = saved }
      loaded = true
      tick()
    }
    .onChange(of: session) { _, _ in save() }
    .onChange(of: store.silentUntil) { _, _ in if store.isSilent { stop() } }
    .onChange(of: phase) { _, state in
      if state == .active { tick() } else { stop(); save() }
    }
    .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
      if active { tick() }
    }
    .onDisappear { stop(); save(); store.endExam() }
  }

  private func save() {
    guard loaded, owner == store.owner, let data = try? JSONEncoder().encode(session) else { return }
    UserDefaults.standard.set(data, forKey: key)
  }

  private func tick() {
    now = Date()
    if active && session.attempt.remaining(at: now) == 0 { finish() }
  }

  private func stop() {
    player.stop()
    playingID = nil
  }

  private func finish() {
    stop()
    submit = false
    session.finish()
    save()
  }

  @ViewBuilder private var overview: some View {
    Text("125 dk yazılı · 16 dk ikili konuşma. Özgün deneme, resmî sınav değildir.").font(.headline)
    VStack(spacing: 14) {
      ForEach(BerufExam.stages.indices, id: \.self) { i in
        HStack {
          Image(systemName: i < index ? "checkmark.circle.fill" : i == index ? "play.circle.fill" : "circle")
          Text(verbatim: BerufExam.stages[i])
          Spacer()
          Text(L("{0} dk", BerufExam.minutes[i])).monospacedDigit()
        }.foregroundStyle(i == index ? Color.accentColor : Color.primary)
      }
    }.panel()
    Text("Her bölümü sen başlatırsın. Çıksan da süre işler. Süre dolunca bölüm kilitlenir. Sonuçları en sonda göreceksin.")
    if listening {
      Text("Önce soruları oku. Her kaydı bir kez dinleyebilirsin. Sesler cihazda üretilir.")
      if store.isSilent { QuietButton() }
      if StudyStore.germanVoices.isEmpty { Text("Almanca ses bulunamadı.") }
    }
    if index == 5 {
      Text("Bir eşle sırayla konuşun. Hazırlık süresi yok. Uygulama ses kaydetmez.")
    }
    Button(L("Başlat · ") + BerufExam.stages[index]) {
      now = Date()
      session.begin(at: now)
    }.primaryAction().disabled(listening && (store.isSilent || StudyStore.germanVoices.isEmpty))
    if index > 0 { Button("Sıfırla", role: .destructive) { restart = true } }
  }

  private var controls: some View {
    let parts = paper.sections[index]
    return VStack(spacing: 6) {
      HStack {
        Text(clock).monospacedDigit().bold().foregroundStyle(session.attempt.remaining(at: now) < 120 ? Color.red : Color.primary)
        Spacer()
        if index != 5 { Text(L("{0} / {1} yanıtlandı", filled, currentItems.count)) }
        Button("Bölümü teslim et") { submit = true }
      }.font(.subheadline)
      if parts.count > 1 {
        HStack {
          Button("Önceki sayfa", systemImage: "chevron.left") { session.part -= 1 }
            .disabled(session.part == 0 || player.playing)
          Spacer()
          Text("\(session.part + 1) / \(parts.count)").monospacedDigit()
          Spacer()
          Button("Sonraki sayfa", systemImage: "chevron.right") { session.part += 1 }
            .disabled(session.part + 1 >= parts.count || player.playing)
        }.buttonStyle(.bordered)
      }
    }.padding(.horizontal).padding(.vertical, 8).background(.regularMaterial)
  }

  private func audio(_ part: BerufPart, _ clip: Int) -> some View {
    let id = "\(index)-\(session.part)-\(clip)"
    let heard = session.heard.contains(id)
    return Button {
      guard !store.isSilent, !heard, !player.playing, session.attempt.remaining(at: Date()) > 0 else { return }
      playingID = id
      player.play(ListeningDialogue(part.title, turns: part.clips[clip], questions: [])) {
        session.heard.insert(id)
        playingID = nil
      }
      if !player.playing { playingID = nil }
    } label: {
      Label(L("Kaydı dinle") + " · \(clip + 1)", systemImage: heard ? "checkmark.circle" : "waveform")
        .symbolEffect(.variableColor, isActive: playingID == id)
    }.buttonStyle(.bordered).disabled(store.isSilent || heard || player.playing)
  }

  private func itemView(_ q: BerufItem, review: Bool) -> some View {
    let answer = session.attempt.answers[q.id]
    let draft = String(q.id)
    return VStack(alignment: .leading, spacing: 10) {
      Text(verbatim: q.prompt == draft ? draft : "\(q.id) · " + q.prompt).font(.headline)
      if q.options.isEmpty {
        let value = session.attempt.drafts[draft] ?? ""
        if review {
          Text(verbatim: value.isEmpty ? "—" : value)
          if q.id == 21 || q.id == 58 {
            WritingFeedback(prompt: q.prompt, draft: value, level: .B2)
          }
        } else {
          TextField("Yanıtın", text: Binding(get: { session.attempt.drafts[draft] ?? "" }, set: {
            if session.attempt.remaining(at: Date()) > 0 { session.attempt.drafts[draft] = $0 }
          }), axis: .vertical).lineLimit((q.id == 21 || q.id == 58 ? 6 : 1)...16)
          Text(L("{0} kelime", value.split(whereSeparator: \.isWhitespace).count)).font(.caption)
        }
      } else if !review && q.options.count > 3 {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 46))], spacing: 8) {
          ForEach(q.letters, id: \.self) { code in
            Button {
              guard session.attempt.remaining(at: Date()) > 0 else { return }
              session.attempt.answers[q.id] = answer == code ? nil : code
            } label: {
              Text(verbatim: code).bold().frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(answer == code ? Color.white : Color.accentColor)
                .background(answer == code ? Color.accentColor : Color.accentColor.opacity(0.1),
                            in: RoundedRectangle(cornerRadius: 12))
            }.buttonStyle(.plain)
              .accessibilityAddTraits(answer == code ? .isSelected : [])
          }
        }
        if let answer, let i = q.letters.firstIndex(of: answer) {
          Text(verbatim: q.options[i]).font(.callout)
        }
      } else {
        ForEach(q.options.indices, id: \.self) { i in
          let code = q.letters[i]
          let selected = code == answer
          let correct = review && code == q.answer
          let label = code + " · " + q.options[i]
          Button {
            guard !review, session.attempt.remaining(at: Date()) > 0 else { return }
            session.attempt.answers[q.id] = selected ? nil : code
          } label: {
            Label(label, systemImage: correct ? "checkmark.circle.fill" : selected ? (review ? "xmark.circle.fill" : "largecircle.fill.circle") : "circle")
              .multilineTextAlignment(.leading).frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
          }.buttonStyle(.plain)
            .foregroundStyle(correct ? Color.green : selected ? (review ? Color.red : Color.accentColor) : Color.primary)
            .disabled(review)
        }
      }
      if review {
        if !q.options.isEmpty { Text(L("Senin yanıtın") + " · " + (answer ?? "—")).bold() }
        if !q.explanation.isEmpty {
          if q.options.isEmpty { Text("Örnek veya kontrol noktaları").font(.subheadline.bold()) }
          Text(verbatim: q.explanation).font(.callout).foregroundStyle(.secondary)
        }
      }
    }.panel()
  }

  @ViewBuilder private var results: some View {
    DTBReview(attempt: $session.attempt, save: save, paper: paper)
    Text("Yanıtlar").font(.title2.bold())
    ForEach(paper.sections.flatMap { $0 }) { part in
      DisclosureGroup(part.title) {
        Text(verbatim: part.text)
        ForEach(part.clips.indices, id: \.self) { i in
          Text(verbatim: "\(i+1) · " + part.clips[i].joined(separator: "\n")).panel()
        }
        ForEach(part.items) { item in itemView(item, review: true) }
      }
    }
    Button("Baştan başla", role: .destructive) { restart = true }
  }
}
