import AVFoundation
import SwiftUI

struct RecallSession: View {
  @EnvironmentObject private var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var queue: [Card] = []
  @State private var step = 0
  @State private var input = ""
  @State private var evaluation: Bool?
  @State private var started = false
  @State private var length = 0
  @State private var variants: [String] = []
  private var resumeKey: String {
    store.owner + "/recall/" + (store.track?.key ?? "") + "/"
      + (daily ? "daily" : selectedOnly ? "repeat" : "review")
  }
  private func checkpoint() {
    guard started, store.track != nil else { return }
    let defaults = UserDefaults.standard
    guard !queue.isEmpty else {
      defaults.removeObject(forKey: resumeKey)
      return
    }
    defaults.set(
      [
        "day": ProgressBook.dayID(Date()), "ids": queue.map(\.id),
        "step": step, "length": length, "deck": daily ? store.book.drop : [],
      ], forKey: resumeKey)
  }
  var daily = true
  var selectedOnly = false

  var body: some View {
    Page {
      if let card = queue.first {
        HStack {
          Text(L("{0} kart kaldı", queue.count)).font(.subheadline.bold())
            .contentTransition(.numericText())
          Spacer()
          Text("\(step + 1) / 4").monospacedDigit().contentTransition(.numericText())
        }
        ProgressView(value: Double(length - queue.count), total: Double(max(1, length)))
        if step == 0 {
          CardDetail(card: card).cardStack().studyCard(card.id)
            .onAppear { store.book.openCard(card.id) }
          Button("Devam") {
            step = 1
            prepare(card)
          }.primaryAction()
        } else {
          let answer = step == 1 ? reflex(card) : step == 2 ? gap(card).answer : card.word
          let prompt =
            step == 1
            ? (card.article == nil ? card.word : "___ " + card.bare)
            : step == 2 ? gap(card).text : card.meaning(lang)
          Text(prompt).font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 28)
            .studyCard(step)
            .contentShape(Rectangle())
            .gesture(
              DragGesture(minimumDistance: 38).onEnded { gesture in
                guard step == 1, card.article != nil, evaluation == nil else { return }
                let v = gesture.translation
                if abs(v.width) > abs(v.height) {
                  check(v.width < 0 ? "der" : "die", answer)
                } else if v.height < 0 {
                  check("das", answer)
                }
              })
          if let evaluation {
            Label(
              answer, systemImage: evaluation ? "checkmark.circle.fill" : "arrow.uturn.backward"
            )
            .font(.headline).transition(.scale(scale: 0.9).combined(with: .opacity))
            if !evaluation {
              Text("Bu kart tur sonunda yeniden gelecek.")
              DisclosureGroup("Röntgeni aç") {
                Text(card.word).bold()
                Text(card.forms)
                if card.bare.hasSuffix("ung"), card.article == "die",
                  let rule = GrammarRule.find("A1_UNG")
                {
                  XRay(rule: rule, variant: 0)
                }
                StudyText(text: card.example)
              }
            }
            if evaluation && step == 3 {
              Text("Hatırlamak nasıldı?")
              LazyVGrid(columns: [GridItem(.adaptive(minimum: 110))]) {
                ForEach(Recall.allCases, id: \.rawValue) { grade in
                  Button {
                    advance(card, grade)
                  } label: {
                    VStack(spacing: 2) {
                      Text(LocalizedStringKey(grade.label))
                      Text(intervalLabel(card, grade)).font(.caption2).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, minHeight: 44)
                  }.buttonStyle(.bordered)
                }
              }
            } else {
              Button("Devam") {
                if evaluation {
                  step += 1
                  self.evaluation = nil
                  input = ""
                } else {
                  advance(card, .again)
                }
              }.primaryAction()
            }
          } else {
            if step == 1 {
              if card.article != nil { Text("← der     ↑ das     die →").font(.caption) }
              ForEach(variants, id: \.self) { option in
                Button(option) { check(option, answer) }.buttonStyle(.bordered)
              }
            } else {
              TextField(
                step == 2 ? L("Boşluğu tamamla") : L("Almanca yaz veya dikte et"), text: $input
              )
              .textFieldStyle(.roundedBorder).autocorrectionDisabled()
              .textInputAutocapitalization(.never)
              .onSubmit { check(input, answer) }
              Button("Kontrol et") { check(input, answer) }.primaryAction()
            }
            Button("Bilmiyorum, göster") { check("", answer) }
          }
        }
      } else if started {
        if length == 0 {
          Text("Bugün için bekleyen kart yok.")
        } else {
          Stamp(title: daily ? L("Günün kartları") : L("Tekrar"))
        }
        if daily { NextSkill() }
      }
    }
    .studyChange(step)
    .studyChange(evaluation)
    .studyChange(queue.first?.id)
    .navigationTitle("Wort-Karte").onAppear {
      if !started {
        queue =
          daily
          ? store.today
          : selectedOnly ? store.book.repeatDeck(store.cards) : store.book.reviewQueue(store.cards)
        length = queue.count
        if let saved = UserDefaults.standard.dictionary(forKey: resumeKey),
          saved["day"] as? String == ProgressBook.dayID(Date()),
          let ids = saved["ids"] as? [String]
        {
          let available = daily ? store.today : selectedOnly ? queue : store.cards
          let lookup = Dictionary(
            available.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
          var remaining = ids.compactMap { lookup[$0] }.filter {
            !store.book.learned.contains($0.id)
          }
          if daily {
            let previous = Set(saved["deck"] as? [String] ?? Array(store.book.drop.prefix(saved["length"] as? Int ?? 5)))
            remaining += available.filter { !previous.contains($0.id) && !ids.contains($0.id) }
          }
          if let first = remaining.first {
            queue = remaining
            if !daily { length = max(queue.count, saved["length"] as? Int ?? queue.count) }
            if first.id == ids.first, let savedStep = saved["step"] as? Int,
              (1...3).contains(savedStep)
            {
              step = savedStep
              if step == 1 { prepare(first) }
            }
          }
        }
        if daily && length == 0 { store.book.tasks.insert("daily") }
        started = true
        checkpoint()
      }
    }.onChange(of: step) { checkpoint() }
  }
  private func intervalLabel(_ card: Card, _ grade: Recall) -> String {
    switch (store.book.reviews[card.id] ?? Review()).preview(grade) {
    case .minutes(let value): return L("{0} dk", value)
    case .days(let value): return L("{0} gün", value)
    }
  }
  private func reflex(_ card: Card) -> String {
    if let article = card.article { return article }
    if card.isVerb, let first = card.forms.components(separatedBy: " · ").first { return first }
    return card.meaning(lang)
  }
  private func prepare(_ card: Card) {
    if card.article != nil {
      variants = ["der", "das", "die"]
      return
    }
    let right = reflex(card)
    let choices = store.cards.filter { $0.isVerb == card.isVerb }.map(reflex)
    variants = ([right] + Set(choices).subtracting([right, ""]).shuffled().prefix(2)).shuffled()
  }
  private func gap(_ card: Card) -> (text: String, answer: String) {
    let sample = card.example
    if card.article != nil,
      let r = sample.range(
        of: "(?i)\\b(der|die|das|den|dem|des|ein|eine|einer|einem|einen|eines)(?= "
          + NSRegularExpression.escapedPattern(for: card.bare) + "\\b)", options: .regularExpression
      )
    {
      return (sample.replacingCharacters(in: r, with: "___"), String(sample[r]))
    }
    if card.isVerb, let present = card.forms.components(separatedBy: " · ").first,
      let r = sample.range(
        of: "(?i)\\b" + NSRegularExpression.escapedPattern(for: present) + "\\b",
        options: .regularExpression)
    {
      return (sample.replacingCharacters(in: r, with: "___"), String(sample[r]))
    }
    if let r = sample.range(of: card.bare, options: .caseInsensitive) {
      return (sample.replacingCharacters(in: r, with: "___"), String(sample[r]))
    }
    if card.isVerb { return ("Infinitiv · " + sample + " → ___", card.word) }
    return (card.meaning(lang) + " → ___", card.word)
  }
  private func check(_ response: String, _ answer: String) {
    guard evaluation == nil else { return }
    let correct =
      response.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == answer.lowercased()
    evaluation = correct
    store.feedback(correct)
    if !correct, step == 1, let card = queue.first, card.article == "die",
      card.bare.hasSuffix("ung")
    {
      store.book.recordRule("A1_UNG", correct: false, variant: 0)
    }
  }
  private func advance(_ card: Card, _ grade: Recall) {
    guard queue.first?.id == card.id else { return }
    var book = store.book
    book.reviewCard(card.id)
    book.reviews[card.id, default: Review()].rate(grade, now: Date())
    book.attempts += 1
    queue.removeFirst()
    if grade == .again {
      book.missed[card.id] = card
      queue.append(card)
    } else {
      book.repeatIDs?.remove(card.id)
      book.hits += 1
      book.missed[card.id] = nil
    }
    if queue.isEmpty && daily { book.tasks.insert("daily") }
    store.book = book
    step = 0
    checkpoint()
    input = ""
    evaluation = nil
  }
}

struct Commute: View {
  @EnvironmentObject private var store: StudyStore
  @AppStorage("translation") private var lang = "TR"
  @State private var playing = false
  var body: some View {
    Page {
      Text("Önce anlamı dinle. Üç saniye içinde Almancasını hatırla, sonra kelimeyi ve örneği duy.")
      Button(playing ? L("Durdur") : L("Günün kartlarını dinle")) {
        playing.toggle()
        if !playing { store.stopSpeech() }
      }.primaryAction()
    }.navigationTitle("Eller serbest").task(id: playing) {
      guard playing else { return }
      for card in store.today {
        if Task.isCancelled { break }
        store.say(
          card.meaning(lang), language: lang == "TR" ? "tr-TR" : lang == "EN" ? "en-US" : "de-DE")
        await store.waitForSpeech()
        try? await Task.sleep(for: .seconds(3))
        if Task.isCancelled { break }
        store.say(card.word + ". " + card.example)
        await store.waitForSpeech()
      }
      if !Task.isCancelled { playing = false }
    }.onDisappear {
      playing = false
      store.stopSpeech()
    }
  }
}
