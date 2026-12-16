import Combine
import AVFoundation
import PDFKit
import SwiftUI

struct TimedMock: View {
  let paper: LocalPaper
  let exam: MockExam
  let owner: String
  @State private var document: PDFDocument?
  @State private var player: AVAudioPlayer?
  @State private var attempt = MockAttempt()
  @State private var page = 1
  @State private var now = Date()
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

  var body: some View {
    Page {
      if !problem.isEmpty { Text(problem).foregroundStyle(.red) }
      if let document {
        if let stage {
          if attempt.deadline == nil {
            overview(stage)
          } else {
            active(stage, document)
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
            Text(stage?.title ?? "").font(.subheadline.bold())
            Spacer()
            Text(String(format: "%02d:%02d", seconds / 60, seconds % 60)).monospacedDigit().bold()
              .foregroundStyle(seconds < 120 ? Color.red : Color.primary)
          }.padding(.horizontal).padding(.vertical, 8).background(.regularMaterial)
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
      .onReceive(tick) { _ in updateTime() }
      .onChange(of: phase) { _, state in
        if state == .active {
          updateTime()
          resumeSound()
        } else {
          player?.pause()
        }
      }
      .onDisappear { player?.stop() }
  }
  func save() {
    UserDefaults.standard.set(try? JSONEncoder().encode(attempt), forKey: key)
  }
  func updateTime() {
    now = Date()
    if attempt.deadline != nil && attempt.remaining(at: now) == 0 { finish() }
  }
  func finish() {
    submitting = false
    player?.stop()
    player = nil
    attempt.submit()
    page = stage?.pages?.lowerBound ?? exam.rubric
    save()
  }
  func resumeSound() {
    guard let stage, stage.listening, let end = attempt.deadline, paper.hasAudio else { return }
    do {
      let audio = try AVAudioPlayer(contentsOf: paper.audio)
      let elapsed = max(0, Double(stage.minutes * 60) - end.timeIntervalSinceNow)
      guard elapsed < audio.duration else { return }
      audio.currentTime = elapsed
      player = audio
      if !audio.play() { problem = "Ses başlatılamadı." }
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
          Text(part.title)
          Spacer()
          Text("\(part.minutes) dk").monospacedDigit()
        }
      }
    }.panel()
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
      Text("Ses otomatik başlar. Uygulamadan ayrılırsan geçen kısmı kaçırırsın.")
    }
    Button("Başlat · " + current.title) {
      now = Date()
      page = current.pages?.lowerBound ?? 1
      attempt.begin(exam, at: now)
      save()
      resumeSound()
    }.primaryAction()
    if attempt.index > 0 { Button("Sıfırla", role: .destructive) { restarting = true } }
  }

  @ViewBuilder func active(_ part: MockExam.Stage, _ pdf: PDFDocument) -> some View {
    if let pages = part.pages {
      Booklet(document: pdf, pages: pages, page: $page)
    } else {
      Text("Mola · Hazır olduğunda sonraki bölüme geçebilirsin.")
    }
    if !part.numbers.isEmpty {
      let answered = part.numbers.filter { attempt.answers[$0] != nil }.count
      Text("Cevap kâğıdı · \(answered)/\(part.numbers.count)").font(.headline)
      ForEach(exam.groups.filter { part.numbers.contains($0.id) }) { group in
        VStack(alignment: .leading, spacing: 8) {
          Text(group.title).font(.headline)
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))]) {
            ForEach(Array(group.range), id: \.self) { number in
              Menu {
                ForEach(group.alphabet.map { String($0) }, id: \.self) { value in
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
    if part.title.hasPrefix("Sprechen"), part.prompts.isEmpty {
      Text(attempt.drafts["Konuşma notları"] ?? "Konuşma notu yok.").panel()
    }
    ForEach(part.prompts, id: \.self) { prompt in
      Text(prompt).font(.headline)
      TextField(
        "Almanca yaz…",
        text: Binding(
          get: { attempt.drafts[prompt] ?? "" },
          set: { value in
            guard attempt.remaining(at: Date()) > 0 else { return }
            attempt.drafts[prompt] = value
            save()
          }), axis: .vertical
      ).autocorrectionDisabled().lineLimit(5...30).panel()
      Text("\((attempt.drafts[prompt] ?? "").split(whereSeparator:\.isWhitespace).count) kelime")
    }
    Button(part.pages == nil ? "Molayı bitir" : "Bölümü teslim et") { submitting = true }
      .primaryAction()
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
    let correct = (1...60).filter { attempt.answers[$0] == exam.solution($0) }.count
    Text("Deneme sonucu").font(.title.bold())
    Text("\(score.formatted()) / \(exam.maximum.formatted()) puan").font(.title2.bold())
    Text(
      "\(correct) doğru · \(attempt.answers.count-correct) yanlış · \(60-attempt.answers.count) boş"
    )
    Text(
      "Sadece seçmeli sorular puanlandı. Yazma ve konuşmayı kitapçıktaki ölçütlerle ayrıca değerlendir."
    ).font(.headline)
    Text(exam.manual)
    ForEach(exam.groups) { group in
      let missed = group.range.filter { attempt.answers[$0] != exam.solution($0) }
      DisclosureGroup("\(group.title) · \(exam.score(attempt.answers,in:[group]).formatted()) puan")
      {
        if missed.isEmpty { Text("Hepsi doğru.") }
        ForEach(missed, id: \.self) { n in
          Text("\(n). \(attempt.answers[n] ?? "Boş") → \(exam.solution(n))").frame(
            maxWidth: .infinity, alignment: .leading)
        }
      }.panel()
    }
    ForEach(attempt.drafts.keys.sorted(), id: \.self) { prompt in
      DisclosureGroup(prompt) { Text(attempt.drafts[prompt] ?? "").textSelection(.enabled) }.panel()
    }
    Button("Cevap anahtarı") { page = exam.answerPage }
    Booklet(document: pdf, pages: 1...pdf.pageCount, page: $page)
    Button("Yeni deneme", role: .destructive) { restarting = true }
  }
}
