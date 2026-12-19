import SwiftUI

struct Passage: UIViewRepresentable {
  let text: String
  var size: CGFloat? = nil
  var bold = false
  var selectionTitle = "Kartlara ekle"
  let selected: (String) -> Void
  class Coordinator: NSObject, UITextViewDelegate {
    var selectionTitle = ""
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
      let add = UIAction(title: L(selectionTitle), image: UIImage(systemName: "plus.rectangle")) {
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
    context.coordinator.selectionTitle = selectionTitle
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

// Daily tasks, study menu, exam plans and follow-up links share the same destinations.
struct SkillDestination: View {
  let skill: Skill
  let track: Track

  var body: some View {
    switch skill {
    case .read, .listen: TaskView(skill: skill, track: track)
    case .write: WritingStudio(track: track)
    case .speak: SpeakingStudio(track: track)
    }
  }
}

private struct TaskView: View {
  @EnvironmentObject var store: StudyStore
  let skill: Skill
  let track: Track
  @State private var dialogues = true
  @State private var examPace = false

  var body: some View {
    ScrollViewReader { proxy in
      Page {
        if skill == .listen {
          Picker("Dinleme türü", selection: $dialogues) {
            Text("Diyaloglar").tag(true)
            Text("Kısa kayıtlar").tag(false)
          }.pickerStyle(.segmented).onChange(of: dialogues) { _, _ in store.stopSpeech() }
        }
        if skill == .listen && dialogues {
          let sets = ListeningDialogue.course(track)
          ExerciseShelf(track: track, area: .dialogue, originals: sets.map(\.title), scroll: proxy)
          { i in
            let item =
              sets.indices.contains(i)
              ? sets[i] : DailyCourse(track: track, number: i - sets.count).dialogue
            ListeningStudio(track: track, initial: item, scroll: proxy, examPace: $examPace)
          }
        } else {
          let options = Lesson.course(track)
          ExerciseShelf(
            track: track, area: skill == .read ? .reading : .shortAudio,
            originals: options.map(\.title), scroll: proxy
          ) { i in
            let item =
              options.indices.contains(i)
              ? options[i] : DailyCourse(track: track, number: i - options.count).lesson
            SingleExercise(lesson: item, skill: skill)
          }
        }
      }
    }.navigationTitle(L(skill.rawValue))
      .onDisappear { store.stopSpeech() }
  }
}

private struct SingleExercise: View {
  @EnvironmentObject var store: StudyStore
  let lesson: Lesson
  let skill: Skill
  private var reading: Bool { skill == .read }
  @State private var response = ""
  @State private var flipped = Bool.random()
  @State private var heard = false
  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      if reading {
        StudyText(text: lesson.text)
          .panel()
        Text("Kelime veya söz öbeğini seçip “Kartlara ekle”ye dokun.").font(.footnote)
      } else {
        Button {
          store.say(lesson.audio)
          heard = true
        } label: {
          Label(heard ? L("Tekrar dinle") : L("Kaydı dinle"), systemImage: "waveform")
        }.primaryAction()
      }
      question
    }
  }
  @ViewBuilder var question: some View {
    let right = reading ? lesson.right : lesson.heard
    let other = reading ? lesson.wrong : lesson.distractor
    StudyText(text: reading ? lesson.question : lesson.listenQuestion, bold: true)
    ForEach(flipped ? [right, other] : [other, right], id: \.self) { answer in
      Button {
        response = answer
        store.book.practiced(reading ? .reading : .shortAudio, lesson.title)
        store.book.tasks.insert(skill.rawValue)
        store.feedback(answer == right)
      } label: {
        HStack {
          Text(answer)
          Spacer()
          if !response.isEmpty {
            Image(systemName: answer == right ? "checkmark.circle.fill" : "xmark.circle")
          }
        }.panel()
      }.disabled(!response.isEmpty || (!reading && !heard))
    }
    if !response.isEmpty {
      Text(response == right ? L("Doğru") : L("Doğru yanıt · ") + right).font(.headline)
      Text(reading ? L(lesson.clue) : lesson.audio)
      NextSkill(after: skill)
    }
  }
}

/// Keep the destination stable while the next screen updates the shared checklist.
struct NextSkill: View {
  @EnvironmentObject private var store: StudyStore
  var after: Skill? = nil
  @State private var target: Skill?

  var body: some View {
    Group {
      if let target, let track = store.track {
        NavigationLink(L("Sıradaki · {0}", L(target.rawValue))) {
          SkillDestination(skill: target, track: track)
        }.primaryAction()
      } else if store.book.nextGoal == nil {
        Label("Günlük hedef tamamlandı", systemImage: "checkmark.seal.fill")
      } else {
        Color.clear.frame(height: 1)
      }
    }.onAppear {
      let remaining = Skill.allCases.drop { skill in
        if let after { return skill != after }
        return false
      }
      target = remaining.first { $0 != after && !store.book.tasks.contains($0.rawValue) }
    }
  }
}
