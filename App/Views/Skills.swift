import SwiftUI

enum Skill: String, CaseIterable {
  case read = "Lesen"
  case listen = "Hören"
  case write = "Schreiben"
  case speak = "Sprechen"
  var icon: String {
    switch self {
    case .read: return "book.fill"
    case .listen: return "headphones"
    case .write: return "pencil.line"
    case .speak: return "bubble.left.and.bubble.right.fill"
    }
  }
  var info: String {
    switch self {
    case .read: return "Metinden kanıt bul"
    case .listen: return "Ayrıntıyı yakala"
    case .write: return "Taslağını oluştur"
    case .speak: return "Birlikte konuşun"
    }
  }
}

struct Passage: UIViewRepresentable {
  let text: String
  var size: CGFloat? = nil
  var bold = false
  let selected: (String) -> Void
  class Coordinator: NSObject, UITextViewDelegate {
    var callback: (String) -> Void
    init(_ callback: @escaping (String) -> Void) { self.callback = callback }
    @objc func tap(_ gesture: UITapGestureRecognizer) {
      guard let view = gesture.view as? UITextView, view.selectedRange.length == 0,
        let pos = view.closestPosition(to: gesture.location(in: view)),
        let range = view.tokenizer.rangeEnclosingPosition(
          pos, with: .word, inDirection: UITextDirection.storage(.forward))
          ?? view.tokenizer.rangeEnclosingPosition(
            pos, with: .word, inDirection: UITextDirection.storage(.backward)),
        view.firstRect(for: range).insetBy(dx: -1, dy: -2).contains(gesture.location(in: view)),
        let word = view.text(in: range), word.contains(where: \.isLetter)
      else { return }
      callback(word)
    }
    func textView(
      _ textView: UITextView, editMenuForTextIn range: NSRange, suggestedActions: [UIMenuElement]
    ) -> UIMenu? {
      guard range.length > 0, let text = textView.text, let r = Range(range, in: text) else {
        return nil
      }
      let word = Lexicon.clean(String(text[r]))
      let add = UIAction(title: L("Kartlara ekle"), image: UIImage(systemName: "plus.rectangle")) {
        [weak self] _ in self?.callback(word)
      }
      return UIMenu(children: [add] + suggestedActions)
    }
  }
  func makeCoordinator() -> Coordinator { Coordinator(selected) }
  func makeUIView(context: Context) -> UITextView {
    let v = UITextView()
    v.delegate = context.coordinator
    let tap = UITapGestureRecognizer(
      target: context.coordinator, action: #selector(Coordinator.tap(_:)))
    tap.cancelsTouchesInView = false
    v.addGestureRecognizer(tap)
    v.isEditable = false
    v.isSelectable = true
    v.isScrollEnabled = false
    v.backgroundColor = .clear
    v.textContainerInset = .zero
    v.textContainer.lineFragmentPadding = 0
    v.textContainer.lineBreakMode = .byWordWrapping
    v.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    return v
  }
  func updateUIView(_ uiView: UITextView, context: Context) {
    context.coordinator.callback = selected
    let font = UIFont.systemFont(
      ofSize: size ?? UIFont.preferredFont(forTextStyle: .body).pointSize,
      weight: bold ? .bold : .regular)
    if uiView.text == text && uiView.font == font { return }
    let style = NSMutableParagraphStyle()
    style.lineSpacing = font.pointSize * 0.24
    style.lineBreakMode = .byWordWrapping
    style.hyphenationFactor = 0
    uiView.attributedText = NSAttributedString(
      string: text,
      attributes: [
        .font: font, .foregroundColor: UIColor.label, .paragraphStyle: style,
      ])
  }
  func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
    guard let width = proposal.width else { return nil }
    return uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
  }
}

struct TaskView: View {
  @EnvironmentObject var store: StudyStore
  let skill: Skill
  let lesson: Lesson
  @State private var response = ""
  @State private var flipped = Bool.random()
  @State private var heard = false
  @State private var checks = Set<String>()
  @State private var start: Date?
  var reading: Bool { skill == .read }
  var body: some View {
    Page {
      Text(lesson.title).font(.title.bold())
      if reading || skill == .listen {
        if reading {
          StudyText(text: lesson.text)
            .panel()
          Text("Kelime veya söz öbeğini seçip “Kartlara ekle”ye dokun.").font(.footnote)
        } else {
          QuietButton()
          if store.isSilent {
            StudyText(text: lesson.audio).panel()
          }
          Button {
            store.say(lesson.audio)
            heard = true
          } label: {
            Label(heard ? L("Tekrar dinle") : L("Kaydı dinle"), systemImage: "waveform")
          }.primaryAction()
        }
        question
      } else {
        StudyText(text: skill == .write ? lesson.write : lesson.speak).panel()
        if skill == .write {
          TextField(
            "Almanca taslak…",
            text: Binding(
              get: { store.book.drafts[lesson.title] ?? "" },
              set: { store.book.drafts[lesson.title] = $0 }), axis: .vertical
          ).lineLimit(6...30).panel()
          Text(
            L(
              "{0} kelime · Otomatik kaydedildi",
              store.book.drafts[lesson.title, default: ""].split(whereSeparator: \.isWhitespace)
                .count)
          )
        } else {
          if let start { Text(start, style: .timer).font(.largeTitle.monospacedDigit()) }
          Button("Konuşma süresini başlat") { start = Date() }.primaryAction()
        }
        Text("Kendini değerlendir").font(.headline)
        let criteria =
          skill == .write
          ? [
            "Tüm maddelere değindim", "Uygun bir üslup kullandım", "Fiil konumlarını kontrol ettim",
          ] : ["Görüşümü ifade ettim", "Bir örnek verdim", "Karşımdakine yanıt verdim"]
        ForEach(criteria, id: \.self) { item in
          Button {
            if !checks.insert(item).inserted { checks.remove(item) }
          } label: {
            Label(L(item), systemImage: checks.contains(item) ? "checkmark.square.fill" : "square")
          }
        }
        Button(store.book.tasks.contains(skill.rawValue) ? L("Tamamlandı ✓") : L("Çalışmayı bitir"))
        {
          store.book.tasks.insert(skill.rawValue)
          store.react(.happy, "Bugünkü hedefe bir adım daha!")
        }.primaryAction().disabled(
          checks.count != 3
            || (skill == .write
              ? store.book.drafts[lesson.title, default: ""].trimmingCharacters(
                in: .whitespacesAndNewlines
              ).isEmpty : start == nil)
        )
      }
    }.navigationTitle(L(skill.rawValue))
      .onDisappear { store.stopSpeech() }
  }
  @ViewBuilder var question: some View {
    let right = reading ? lesson.right : lesson.heard
    let other = reading ? lesson.wrong : lesson.distractor
    StudyText(text: reading ? lesson.question : lesson.listenQuestion, bold: true)
    ForEach(flipped ? [right, other] : [other, right], id: \.self) { answer in
      Button {
        response = answer
        if answer == right { store.book.tasks.insert(skill.rawValue) }
        store.feedback(answer == right)
      } label: {
        HStack {
          Text(answer)
          Spacer()
          if !response.isEmpty {
            Image(systemName: answer == right ? "checkmark.circle.fill" : "xmark.circle")
          }
        }.panel()
      }.disabled(!response.isEmpty || (!reading && !heard && !store.isSilent))
    }
    if !response.isEmpty {
      Text(response == right ? L("Doğru") : L("Doğru yanıt · ") + right).font(.headline)
      Text(reading ? L(lesson.clue) : lesson.audio)
      if response != right {
        Button("Yeniden dene") {
          response = ""
          flipped.toggle()
        }
      }
    }
  }
}
