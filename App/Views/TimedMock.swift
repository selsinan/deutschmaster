import AVFoundation
import Combine
import PDFKit
import SwiftUI

struct TimedMock: View {
  @EnvironmentObject private var store: StudyStore
  let paper: LocalPaper
  let exam: MockExam
  let owner: String
  @State private var document: PDFDocument?
  @StateObject private var player = ExamAudio()
  @State private var attempt = MockAttempt()
  @State private var pendingDraft: Task<Void, Never>?
  @State private var page = 1
  @State private var now = Date()
  @State private var answerSheet = false
  @State private var submitting = false
  @State private var restarting = false
  @State private var problem = ""
  @Environment(\.scenePhase) private var phase
  private let tick = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
  private var key: String { owner + "/exam/" + paper.id }
  private var stage: MockExam.Stage? {
    guard exam.stages.indices.contains(attempt.index) else { return nil }
    return exam.stages[attempt.index]
  }

  private enum Anchor { case page }

  var body: some View {
    ScrollViewReader { proxy in
      content(proxy)
        .onChange(of: page) { _, _ in
          if attempt.deadline != nil { proxy.scrollTo(Anchor.page, anchor: .top) }
        }
    }
  }

  private func content(_ proxy: ScrollViewProxy) -> some View {
    Page {
      if !problem.isEmpty { Text(L(problem)).foregroundStyle(.red) }
      if let message = player.errorMessage { Text(L(message)).foregroundStyle(.red) }
      if let document {
        if let stage {
          if attempt.deadline == nil {
            overview(stage)
          } else {
            active(stage, document, proxy)
          }
        } else {
          results(document)
        }
      }
    }.id(attempt.index).navigationTitle(exam.title).navigationBarTitleDisplayMode(.inline)
      .safeAreaInset(edge: .top) {
        if attempt.deadline != nil {
          let seconds = attempt.remaining(at: now)
          HStack {
            Text(L(stage?.title ?? "")).font(.subheadline.bold())
            Spacer()
            Text(String(format: "%02d:%02d", seconds / 60, seconds % 60)).monospacedDigit().bold()
              .foregroundStyle(seconds < 120 ? Color.red : Color.primary)
              .fixedSize()
          }.padding(.horizontal).padding(.vertical, 8).background(.regularMaterial)
        }
      }
      .safeAreaInset(edge: .bottom, spacing: 0) {
        if let stage, attempt.deadline != nil {
          let progress = SectionProgress(stage, attempt: attempt)
          if progress.total > 0 {
            SectionBar(progress: progress) { answerSheet = true }
          }
        }
      }
      .sheet(isPresented: $answerSheet) {
        if let stage, attempt.deadline != nil {
          NavigationStack {
            Page { answerFields(stage) }
              .navigationTitle("Yanıtlar")
              .navigationBarTitleDisplayMode(.inline)
              .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                  Button("Kapat") { answerSheet = false }
                }
              }
              .safeAreaInset(edge: .bottom, spacing: 0) {
                SectionBar(progress: SectionProgress(stage, attempt: attempt), close: true) {
                  answerSheet = false
                }
              }
          }
          .presentationDetents([.medium, .large])
          .presentationDragIndicator(.visible)
        }
      }
      .confirmationDialog(
        "Bölümü teslim edince yanıtlar kilitlenir.", isPresented: $submitting,
        titleVisibility: .visible
      ) {
        Button("Teslim et") { finish() }
        Button("Geri dön", role: .cancel) {}
      }
      .confirmationDialog(
        "Kayıtlı yanıtların ve taslakların silinecek.", isPresented: $restarting,
        titleVisibility: .visible
      ) {
        Button("Yeniden başla", role: .destructive) {
          attempt = MockAttempt()
          page = 1
          save()
        }
      }
      .onAppear {
        store.readingExam = true
        if document == nil {
          guard let pdf = PDFDocument(url: paper.pdf), pdf.pageCount >= exam.answerPage else {
            problem = "Kitapçık açılamadı. PDF’i yeniden ekle."
            return
          }
          document = pdf
          if let data = UserDefaults.standard.data(forKey: key),
            let saved = try? JSONDecoder().decode(MockAttempt.self, from: data)
          {
            attempt = saved
          }
          page = stage?.pages?.lowerBound ?? exam.rubric
        }
        updateTime()
        resumeSound()
      }
      .onChange(of: store.silentUntil) { _, _ in
        if store.isSilent { player.stop() } else { resumeSound() }
      }
      .onReceive(tick) { _ in updateTime() }
      .onChange(of: phase) { _, state in
        if state == .active {
          updateTime()
          resumeSound()
        } else {
          if pendingDraft != nil { save() }
          player.stop()
        }
      }
      .onDisappear {
        if pendingDraft != nil && store.owner == owner { save() }
        pendingDraft?.cancel()
        player.stop()
        store.endExam()
      }
  }
  func save() {
    pendingDraft?.cancel()
    pendingDraft = nil
    guard store.owner == owner else { return }
    UserDefaults.standard.set(try? JSONEncoder().encode(attempt), forKey: key)
    store.scheduleCloud()
  }
  func updateTime() {
    now = Date()
    if attempt.deadline != nil && attempt.remaining(at: now) == 0 { finish() }
  }
  func finish() {
    submitting = false
    answerSheet = false
    player.stop()
    attempt.submit()
    page = stage?.pages?.lowerBound ?? exam.rubric
    save()
  }
  func resumeSound() {
    guard !store.isSilent, let stage, stage.listening, let end = attempt.deadline, paper.hasAudio
    else { return }
    do {
      let elapsed = max(0, Double(stage.minutes * 60) - end.timeIntervalSinceNow)
      try player.play(paper.tracks, elapsed: elapsed)
    } catch { problem = error.localizedDescription }
  }
  @ViewBuilder func overview(_ current: MockExam.Stage) -> some View {
    Text("Übungstest 1").font(.title2.bold())
    Text(exam.title).font(.headline)
    VStack(alignment: .leading, spacing: 12) {
      ForEach(exam.stages.indices, id: \.self) { i in
        let part = exam.stages[i]
        HStack {
          Image(
            systemName: i < attempt.index
              ? "checkmark.circle.fill" : i == attempt.index ? "play.circle.fill" : "circle")
          Text(L(part.title))
          Spacer()
          Text(L("{0} dk", part.minutes)).monospacedDigit()
        }
      }
    }.panel()
    if exam == .dtb {
      Text(
        L(
          "Yazılı 125 dk · Okuma 45 + şikâyet yanıtı 20, dinleme 20 + telefon notu 5, dil bilgisi ve forum 35 dk. Sözlü bölüm hazırlıksızdır."
        )
      )
      if paper.hasAudio {
        Text(
          "DTB ses eşleşmesi doğrulanmadı. Yalnız bu baskıya ait kayıtları dosya adı sırasıyla ekle."
        ).font(.footnote)
      }
    }
    if exam == .plus {
      Text(
        "B2+ Beruf · DTB B2’den farklıdır. İlk 120 dakikayı okuma ve yazmaya eşit ayırmayı dene.")
    }
    Text(
      "Her bölümü sen başlatırsın. Çıksan da süre işler. Süre dolunca bölüm kilitlenir. Sonuçları en sonda göreceksin."
    )
    if !paper.hasAudio {
      Text(
        "MP3 eklenmedi. Dinleme sırasında harici kayıt kullan veya başlamadan önce PDF ve MP3’ü birlikte ekle."
      ).font(.callout.bold())
    } else if current.listening {
      if store.isSilent { QuietButton() }
      Text("Ses otomatik başlar. Uygulamadan ayrılırsan geçen kısmı kaçırırsın.")
    }
    Button(L("Başlat · ") + L(current.title)) {
      now = Date()
      page = current.pages?.lowerBound ?? 1
      attempt.begin(exam, at: now)
      save()
      resumeSound()
    }.primaryAction().disabled(current.listening && paper.hasAudio && store.isSilent)
    if attempt.index > 0 { Button("Sıfırla", role: .destructive) { restarting = true } }
  }

  @ViewBuilder func active(_ part: MockExam.Stage, _ pdf: PDFDocument, _ proxy: ScrollViewProxy)
    -> some View
  {
    if exam == .dtb, let topics = attempt.speakingTopics, topics.count == 4 {
      Text("Teil 1A · Kendi ikilinden bir konu seç ve yaklaşık iki dakika konuş.").font(.headline)
      Text("A · \(topics[0]) / \(topics[1])     B · \(topics[2]) / \(topics[3])").panel()
    }
    if let pages = part.pages {
      Booklet(document: pdf, pages: pages, page: $page, exam: exam).id(Anchor.page)
    } else {
      Text("Mola · Hazır olduğunda sonraki bölüme geçebilirsin.")
    }
    if !part.numbers.isEmpty || !part.prompts.isEmpty {
      Button("Kitapçığa dön", systemImage: "arrow.up.to.line") {
        proxy.scrollTo(Anchor.page, anchor: .top)
      }
    }
    answerFields(part)
    Button(part.pages == nil ? L("Molayı bitir") : L("Bölümü teslim et")) { submitting = true }
      .primaryAction()
  }

  @ViewBuilder private func answerFields(_ part: MockExam.Stage) -> some View {
    if !part.numbers.isEmpty {
      let answered = part.numbers.filter { attempt.answers[$0] != nil }.count
      Text(L("Cevap kâğıdı · {0}/{1}", answered, part.numbers.count)).font(.headline)
      ForEach(exam.groups.filter { part.numbers.contains($0.id) }) { group in
        VStack(alignment: .leading, spacing: 8) {
          Text(L(group.title)).font(.headline)
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
            ForEach(Array(group.range), id: \.self) { number in
              Menu {
                ForEach(group.options(number).map { String($0) }, id: \.self) { value in
                  Button(answerLabel(value)) {
                    attempt.answer(value, number: number, exam: exam, at: Date())
                    save()
                  }
                }
              } label: {
                Text("\(number) · \(attempt.answers[number]?.uppercased() ?? "…")")
                  .frame(maxWidth: .infinity, minHeight: 44)
                  .background(
                    attempt.answers[number] == nil
                      ? Color.secondary.opacity(0.1) : Color.indigo.opacity(0.16),
                    in: RoundedRectangle(cornerRadius: 10))
              }
            }
          }
        }.panel()
      }
      Text("Temizlemek için aynı şıkkı yeniden seç.").font(.footnote)
    }
    if exam != .dtb, part.title.hasPrefix("Sprechen"), part.prompts.isEmpty {
      Text(attempt.drafts["Konuşma notları"] ?? L("Konuşma notu yok.")).panel()
    }
    ForEach(part.prompts, id: \.self) { prompt in
      Text(L(prompt)).font(.headline)
      TextField(
        "Almanca yaz…",
        text: Binding(
          get: { attempt.drafts[prompt] ?? "" },
          set: { value in
            guard attempt.remaining(at: Date()) > 0 else { return }
            attempt.drafts[prompt] = value
            pendingDraft?.cancel()
            pendingDraft = Task { @MainActor in
              do { try await Task.sleep(for: .milliseconds(450)) } catch { return }
              save()
            }
          }), axis: .vertical
      ).autocorrectionDisabled().lineLimit(5...30).panel()
      Text(
        L("{0} kelime", (attempt.drafts[prompt] ?? "").split(whereSeparator: \.isWhitespace).count))
    }
  }

  func answerLabel(_ value: String) -> String {
    switch value {
    case "+": return "+ Richtig"
    case "-": return "− Falsch"
    default: return value.uppercased()
    }
  }

  @ViewBuilder func results(_ pdf: PDFDocument) -> some View {
    let score = exam.score(attempt.answers)
    let marked = exam.numbers.filter { attempt.answers[$0] != nil }
    let correct = marked.filter { attempt.answers[$0] == exam.solution($0) }.count
    Text("Deneme sonucu").font(.title.bold())
    Text(L("{0} / {1} puan", score.formatted(), exam.maximum.formatted())).font(.title2.bold())
    Text(
      L(
        "{0} doğru · {1} yanlış · {2} boş", correct, marked.count - correct,
        exam.numbers.count - marked.count)
    )
    Text(
      "Sadece seçmeli sorular puanlandı. Yazma ve konuşmayı kitapçıktaki ölçütlerle ayrıca değerlendir."
    ).font(.headline)
    Text(L(exam.manual))
    if exam == .dtb {
      DTBReview(attempt: $attempt, save: save)
    }
    ForEach(exam.groups) { group in
      let missed = group.range.filter { attempt.answers[$0] != exam.solution($0) }
      DisclosureGroup(
        L("{0} · {1} puan", L(group.title), exam.score(attempt.answers, in: [group]).formatted())
      ) {
        if missed.isEmpty { Text("Hepsi doğru.") }
        ForEach(missed, id: \.self) { n in
          Text("\(n). \(attempt.answers[n] ?? L("Boş")) → \(exam.solution(n))").frame(
            maxWidth: .infinity, alignment: .leading)
        }
      }.panel()
    }
    ForEach(attempt.drafts.keys.sorted(), id: \.self) { prompt in
      DisclosureGroup(L(prompt)) { Text(attempt.drafts[prompt] ?? "").textSelection(.enabled) }
        .panel()
    }
    if exam == .dtb {
      Button("Değerlendirme ölçütleri") { page = exam.rubric }
      Button("Telefon notu · Dinleme metni") { page = 53 }
    }
    Button("Cevap anahtarı") { page = exam.answerPage }
    Booklet(document: pdf, pages: 1...pdf.pageCount, page: $page)
    Button("Yeni deneme", role: .destructive) { restarting = true }
  }
}

private struct SectionBar: View {
  let progress: SectionProgress
  var close = false
  let action: () -> Void
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  var body: some View {
    HStack(spacing: 16) {
      VStack(alignment: .leading, spacing: 6) {
        HStack {
          Text(L("Bölüm · {0}/{1}", progress.filled, progress.total)).fontWeight(.semibold)
          Spacer(minLength: 4)
          Text(progress.fraction, format: .percent.precision(.fractionLength(0)))
        }.font(.subheadline.monospacedDigit())
        ProgressView(value: progress.fraction)
          .tint(progress.filled == progress.total ? Color.green : Color.indigo)
          .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: progress.filled)
      }
      .accessibilityElement(children: .ignore)
      .accessibilityLabel(
        L("Bu bölümde {1} yanıttan {0} tanesi girildi.", progress.filled, progress.total))
      Button(action: action) {
        Label(close ? L("Metin") : L("Yanıtlar"), systemImage: close ? "book" : "checklist")
          .font(.subheadline.bold()).frame(minHeight: 34)
      }
      .buttonStyle(.bordered).tint(.indigo)
    }
    .padding(.horizontal).padding(.vertical, 6)
    .background(.regularMaterial)
    .overlay(alignment: .top) { Divider() }
  }
}

/// Resume by elapsed wall time across one complete MP3 or a sequence of extracts.
private final class ExamAudio: NSObject, ObservableObject, AVAudioPlayerDelegate {
  @Published var errorMessage: String?
  private var pending: [URL] = []
  private var playing: AVAudioPlayer?
  func stop() {
    playing?.delegate = nil
    playing?.stop()
    playing = nil
    pending = []
  }
  func play(_ files: [URL], elapsed: TimeInterval) throws {
    stop()
    errorMessage = nil
    pending = files
    StudyStore.preparePlaybackSession()
    try next(offset: elapsed)
  }
  private func next(offset: TimeInterval) throws {
    var position = offset
    while !pending.isEmpty {
      let audio = try AVAudioPlayer(contentsOf: pending.removeFirst())
      if position >= audio.duration {
        position -= audio.duration
        continue
      }
      audio.currentTime = position
      audio.delegate = self
      playing = audio
      guard audio.play() else { throw Notice("Ses başlatılamadı.") }
      return
    }
  }
  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    guard playing === player else { return }
    guard flag else {
      errorMessage = "Kayıt tamamlanamadı."
      return
    }
    do { try next(offset: 0) } catch { errorMessage = error.localizedDescription }
  }
}
