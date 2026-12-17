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
    case .listen: return "Diyalogları dinle ve soruları yanıtla"
    case .write: return "Taslağını oluştur"
    case .speak: return "Konuş, iki soruyu yanıtla ve geri bildirim al"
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
  let track: Track
  @State private var selected: Lesson?
  private var lesson: Lesson {
    let course = Lesson.course(track)
    if let selected { return selected }
    return course.indices.contains(store.book.lessonIndex)
      ? course[store.book.lessonIndex] : Lesson.forTrack(track)
  }
  @State private var response = ""
  @State private var flipped = Bool.random()
  @State private var heard = false
  @State private var dialogues = true
  var reading: Bool { skill == .read }
  var body: some View {
    ScrollViewReader { proxy in
      Page {
        if !reading {
          Picker("Dinleme türü", selection: $dialogues) {
            Text("Diyaloglar").tag(true)
            Text("Kısa kayıtlar").tag(false)
          }.pickerStyle(.segmented).onChange(of: dialogues) { _, _ in store.stopSpeech() }
        }
        if !reading && dialogues {
          let sets = ListeningDialogue.course(track)
          let index = store.book.lessonIndex
          if let first = sets.first {
            ListeningStudio(
              track: track, sets: sets,
              initial: sets.indices.contains(index) ? sets[index] : first, scroll: proxy)
          }
        } else {
          singleExercise
        }
      }
    }.navigationTitle(L(skill.rawValue))
      .onDisappear { store.stopSpeech() }
  }
  @ViewBuilder private var singleExercise: some View {
    let options = Lesson.course(track)
    Menu {
      ForEach(options.indices, id: \.self) { i in
        Button(options[i].title) {
          store.stopSpeech()
          response = ""
          heard = false
          flipped = Bool.random()
          selected = options[i]
        }
      }
    } label: {
      Label(lesson.title, systemImage: "chevron.down.circle").font(.title2.bold())
    }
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
