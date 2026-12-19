import SwiftUI

struct Practice: View {
  @EnvironmentObject var store: StudyStore
  @Environment(\.dynamicTypeSize) private var typeSize
  @AppStorage("translation") private var language = "TR"
  let mode: PracticeMode
  @State private var round = Round()
  @State private var reveal = false
  @State private var run = UUID()
  @State private var initialized = false
  @State private var customLevel: Level?
  private var level: Level { customLevel ?? store.track?.level ?? .A1 }
  private enum Grouping { case expressions, synonyms, deck }
  @State private var grouping = Grouping.expressions
  var pool: [Card] {
    switch mode {
    case .deck: return store.cards.filter { $0.isVerb && !store.book.learned.contains($0.id) }
    case .daily: return store.today
    case .errors: return store.book.reviewMistakes.sorted { $0.id < $1.id }
    case .article: return store.cards.filter { $0.article != nil }
    case .match: return store.cards.filter { $0.validForMeaningGame(language) }
    case .chunks: return store.cards.filter { $0.chunks.contains("-") }
    case .synonym:
      if grouping == .deck { return store.cards.filter { !$0.de.isEmpty } }
      return ExpressionDeck.cards(for: level, idioms: grouping == .expressions)
    default: return store.cards
    }
  }

  var body: some View {
    Page {
      if mode == .synonym {
        let layout =
          typeSize >= .xxLarge
          ? AnyLayout(VStackLayout(spacing: 6)) : AnyLayout(HStackLayout(spacing: 4))
        layout {
          tab("Deyimler ve kalıplar", .expressions)
          tab("Eş anlamlılar", .synonyms)
          tab("Destem", .deck)
        }.accessibilityElement(children: .contain).accessibilityLabel("Çalışma türü")
          .onChange(of: grouping) { _, _ in restart() }
        if grouping != .deck {
          Picker("Seviye", selection: Binding(get: { level }, set: { customLevel = $0 })) {
            ForEach(Level.allCases, id: \.self) { Text($0.rawValue).tag($0) }
          }.pickerStyle(.segmented).onChange(of: level) { _, _ in restart() }
          NavigationLink {
            ExpressionLibrary(cards: pool)
          } label: {
            Label(L("Tümünü gör · {0}", pool.count), systemImage: "list.bullet")
          }
          Text("Seviyeler yaklaşık. Yakın anlamlar bağlama göre değişebilir.").font(.footnote)
            .foregroundStyle(.secondary)
        }
      }
      if let card = round.queue.first {
        Text(L("{0} kart kaldı", round.queue.count)).font(.subheadline.bold()).foregroundStyle(
          .secondary)
        if mode == .deck {
          VStack(alignment: .leading, spacing: 20) {
            if reveal {
              CardDetail(card: card)
              Button("Öğrendim") {
                store.book.completeCard(card.id)
                finish(card, true)
              }.primaryAction()
              Button("Sonra tekrar") { finish(card, false) }.buttonStyle(.bordered)
            } else {
              Text(card.word).font(.largeTitle.bold())
              Button("Kartı çevir") { reveal = true }.primaryAction()
            }
          }.cardStack()
        } else {
          Quiz(card: card, mode: mode, options: mode == .synonym || mode == .match ? pool : store.cards) { ok in
            finish(card, ok)
          }.id(
            run.uuidString + card.id)
        }
      } else {
        ContentUnavailableView(
          "Turda kart kalmadı", systemImage: "checkmark.seal",
          description: Text("Diğer oyunlarla devam edebilirsin."))
      }
      Button("Baştan başla") { restart() }
    }.navigationTitle(L(mode.rawValue))
      .navigationBarTitleDisplayMode(.inline)
      .onChange(of: round.queue.first?.id, initial: true) { _, id in
        if let id { store.book.openCard(id) }
      }
      .onChange(of: language) { _, _ in if mode == .match { restart() } }
      .onAppear {
        if !initialized {
          restart()
          initialized = true
        }
      }
  }
  private func tab(_ title: LocalizedStringKey, _ choice: Grouping) -> some View {
    Button {
      guard choice != grouping else { return }
      grouping = choice
    } label: {
      Text(title).font(.subheadline).multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true).padding(.vertical, 5)
        .frame(maxWidth: .infinity, minHeight: 48)
        .background(
          grouping == choice ? Color.indigo : Color.secondary.opacity(0.12),
          in: RoundedRectangle(cornerRadius: 12)
        )
        .foregroundStyle(grouping == choice ? Color.white : Color.primary)
        .contentShape(Rectangle())
    }.buttonStyle(.plain).accessibilityAddTraits(grouping == choice ? .isSelected : [])
  }

  func restart() {
    run = UUID()
    reveal = false
    if mode == .daily || mode == .errors { round.queue = pool } else { round.restart(pool) }
  }
  func finish(_ card: Card, _ ok: Bool) {
    if mode == .deck {
      store.book.answer(card, correct: ok)
      store.feedback(ok)
    }
    round.advance(repeatLater: !ok && (mode == .deck || mode == .errors))
    if !ok && mode == .errors { run = UUID() }
    reveal = false
    if round.queue.isEmpty && mode == .daily { store.book.tasks.insert("daily") }
  }
}

struct Quiz: View {
  @AppStorage("translation") private var lang = "TR"
  @EnvironmentObject var store: StudyStore
  let card: Card
  let mode: PracticeMode
  let options: [Card]
  let next: (Bool) -> Void
  @State private var choices: [String] = []
  @State private var picked: [Int] = []
  @State private var response: String?
  @State private var typed = ""
  @State private var showChoices = false
  var answer: String {
    switch mode {
    case .article: return card.article ?? ""
    case .chunks: return card.bare
    case .synonym: return card.de
    case .daily, .errors: return card.word
    default: return card.meaning(lang)
    }
  }
  var prompt: String {
    switch mode {
    case .article: return "___ " + card.bare
    case .chunks, .daily, .errors: return card.meaning(lang)
    default: return card.word
    }
  }
  func prepare() {
    response = nil
    picked = []
    if mode == .article {
      choices = ["der", "die", "das"]
      return
    }
    if mode == .chunks {
      let parts = card.chunks.components(separatedBy: "-")
      choices = parts.shuffled()
      if choices == parts {
        let first = choices.removeFirst()
        choices.append(first)
      }
      return
    }
    let candidates = options.map { option in
      mode == .synonym
        ? option.de : (mode == .daily || mode == .errors ? option.word : option.meaning(lang))
    }
    choices = ([answer] + Set(candidates).subtracting([answer, ""]).shuffled().prefix(3)).shuffled()
  }
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      if let scene = IllustratedIdiom.find(card) {
        Illustration(asset: scene.asset, panel: scene.panel)
          .frame(height: 182).clipShape(RoundedRectangle(cornerRadius: 16)).frame(
            maxWidth: .infinity)

      }
      Text(prompt).font(.title.bold())
      if let response {
        let correct = response == answer
        Label(
          correct ? L("Doğru") : L("Yanıtın · ") + response,
          systemImage: correct ? "checkmark.circle.fill" : "xmark.circle")
        Text(answer).font(.headline)
        if mode == .synonym && lang != "DE" { Text(card.meaning(lang)).foregroundStyle(.secondary) }
        if !correct && mode != .synonym && IllustratedIdiom.find(card) == nil {
          DisclosureGroup("Röntgeni aç") {
            Text(card.word).bold()
            Text(card.forms)
            if card.article == "die" && card.bare.hasSuffix("ung"),
              let rule = GrammarRule.find("A1_UNG")
            {
              XRay(rule: rule, variant: 0)
            }
          }
        }
        if mode == .synonym, let contrast = ExpressionDeck.contrast(card) {
          Label("Kullanım farkı", systemImage: "text.bubble").font(.subheadline.bold())
          Text(contrast).font(.callout).foregroundStyle(.secondary)
        }
        let examples = Array(card.usages.prefix(2))
        if examples.isEmpty {
          if !card.example.isEmpty { StudyText(text: card.example) }
        } else {
          ForEach(examples.indices, id: \.self) { index in
            VStack(alignment: .leading, spacing: 6) {
              StudyText(text: examples[index].de)
              Text(examples[index].translation(lang)).font(.subheadline).foregroundStyle(.secondary)
            }.panel()
          }
        }
        Button("Almanca dinle") { store.say(card.word) }
        if mode == .synonym && !card.example.isEmpty {
          Button("Örneği dinle") { store.say(card.example) }
        }
        Button("Devam") { next(correct) }.primaryAction()
      } else if (mode == .daily || mode == .errors) && !showChoices {
        Text("Önce ipucu olmadan Almancasını hatırla. İsimlerde artikeli de yaz.").font(
          .subheadline)
        TextField("Almanca yanıt", text: $typed).autocorrectionDisabled()
          .textInputAutocapitalization(.never).textFieldStyle(.roundedBorder)
        Button("Kontrol et") {
          let input = typed.trimmingCharacters(in: .whitespacesAndNewlines)
          evaluate(input.lowercased() == answer.lowercased() ? answer : input)
        }.primaryAction().disabled(typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        Button("Bilmiyorum, göster") { evaluate(L("Bilmiyorum")) }
        Button("Seçenekleri göster") { showChoices = true }
      } else {
        if mode == .chunks {
          Text(picked.map { choices[$0] }.joined()).font(.title2.bold())
          Button("Temizle") { picked = [] }
        }
        ForEach(choices.indices, id: \.self) { i in
          Button {
            if mode == .chunks {
              picked.append(i)
              if picked.count == choices.count { evaluate(picked.map { choices[$0] }.joined()) }
            } else {
              evaluate(choices[i])
            }
          } label: {
            Text(choices[i]).frame(maxWidth: .infinity, alignment: .leading).padding(6)
          }.buttonStyle(.bordered).disabled(picked.contains(i))
        }
      }
    }.panel().onAppear { prepare() }
  }
  func evaluate(_ value: String) {
    guard response == nil else { return }
    response = value
    if mode == .article && card.article == "die" && card.bare.hasSuffix("ung") {
      store.book.recordRule("A1_UNG", correct: value == answer, variant: 0)
    }
    store.book.answer(card, correct: value == answer)
    store.feedback(value == answer)
  }
}

struct Spinner: View {
  @EnvironmentObject var store: StudyStore
  @Environment(\.accessibilityReduceMotion) var reduced
  @State private var cards: [Card] = []
  @State private var angle = 0.0
  @State private var result: Card?
  @State private var spinning = false
  let colors: [Color] = [.indigo, .teal, .purple, .blue, .pink, .orange, .cyan, .green]
  var body: some View {
    Page {
      VStack(spacing: 0) {
        Image(systemName: "arrowtriangle.down.fill").font(.title2)
        GeometryReader { geo in
          let r = geo.size.width / 2
          ZStack {
            ForEach(cards.indices, id: \.self) { i in
              let degrees = Double(i) * 45 - 90
              Path { p in
                p.move(to: CGPoint(x: r, y: r))
                p.addArc(
                  center: CGPoint(x: r, y: r), radius: r, startAngle: .degrees(degrees - 22.5),
                  endAngle: .degrees(degrees + 22.5), clockwise: false)
                p.closeSubpath()
              }.fill(colors[i].gradient)
              Text(cards[i].bare).bold().foregroundStyle(.white).lineLimit(1).minimumScaleFactor(
                0.35
              )
              .frame(width: r * 0.77).rotationEffect(.degrees(degrees))
              .position(
                x: r + r * 0.56 * cos(degrees * .pi / 180),
                y: r + r * 0.56 * sin(degrees * .pi / 180))
            }
            Circle().fill(.background).frame(width: r * 0.24)
          }.rotationEffect(.degrees(angle))
        }.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
      }.frame(maxWidth: 420)
      if let result {
        Quiz(card: result, mode: .wheel, options: store.cards) { _ in self.result = nil }
      } else {
        Button(spinning ? L("Dönüyor…") : L("Çarkı çevir")) {
          spinning = true
          let target = angle + Double(Int.random(in: 24...31)) * 45
          withAnimation(
            reduced ? nil : .easeOut(duration: 2.4), completionCriteria: .logicallyComplete
          ) {
            angle = target
          } completion: {
            result = cards[Wheel.selected(target)]
            spinning = false
          }
        }.primaryAction().disabled(cards.count != 8 || spinning)
        Button("Kelimeleri yenile") { shuffle() }.disabled(spinning)
      }
    }.navigationTitle("Glücksrad").onAppear { if cards.isEmpty { shuffle() } }
  }
  func shuffle() {
    var seen = Set<String>()
    cards = Array(
      store.cards.shuffled().filter { seen.insert($0.bare.lowercased()).inserted }.prefix(8))
  }
}

private struct ExpressionLibrary: View {
  let cards: [Card]
  @State private var query = ""
  @AppStorage("translation") private var language = "TR"
  @EnvironmentObject private var store: StudyStore

  var body: some View {
    List(
      cards.filter { card in
        query.isEmpty
          || [card.word, card.de, card.tr, card.en, card.example].contains {
            $0.localizedCaseInsensitiveContains(query)
          }
      }
    ) { card in
      VStack(alignment: .leading, spacing: 8) {
        HStack {
          if let scene = IllustratedIdiom.find(card) {
            Illustration(asset: scene.asset, panel: scene.panel)
              .frame(width: 76, height: 76)
              .clipShape(RoundedRectangle(cornerRadius: 12))
          }
          Text(card.word).font(.headline).lineLimit(nil).fixedSize(horizontal: false, vertical: true)
          Spacer(minLength: 0)
          Button {
            store.say(card.word)
          } label: {
            Image(systemName: "speaker.wave.2").frame(width: 44, height: 44)
          }
          .buttonStyle(.borderless).accessibilityLabel("Almanca dinle")
        }
        Text(card.de).foregroundStyle(.indigo)
        if language != "DE" { Text(card.meaning(language)).foregroundStyle(.secondary) }
        if let contrast = ExpressionDeck.contrast(card) {
          Text(contrast).font(.callout).foregroundStyle(.secondary)
        }
        if !card.example.isEmpty {
          Button {
            store.say(card.example)
          } label: {
            Label(card.example, systemImage: "play.circle")
          }
          .buttonStyle(.borderless)
        }
      }.padding(.vertical, 6)
    }.searchable(text: $query).navigationTitle("Deyimler ve eş anlamlılar")
  }
}
