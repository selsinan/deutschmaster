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
  let selected: (String) -> Void
  class Coordinator: NSObject, UITextViewDelegate {
    let callback: (String) -> Void
    init(_ callback: @escaping (String) -> Void) { self.callback = callback }
    func textView(
      _ textView: UITextView, editMenuForTextIn range: NSRange, suggestedActions: [UIMenuElement]
    ) -> UIMenu? {
      guard range.length > 0, let text = textView.text, let r = Range(range, in: text) else {
        return nil
      }
      let word = Lexicon.clean(String(text[r]))
      let add = UIAction(title: "Kartlara ekle", image: UIImage(systemName: "plus.rectangle")) {
        [weak self] _ in self?.callback(word)
      }
      return UIMenu(children: [add] + suggestedActions)
    }
  }
  func makeCoordinator() -> Coordinator { Coordinator(selected) }
  func makeUIView(context: Context) -> UITextView {
    let v = UITextView()
    v.delegate = context.coordinator
    v.isEditable = false
    v.isScrollEnabled = false
    v.backgroundColor = .clear
    v.adjustsFontForContentSizeCategory = true
    v.font = .preferredFont(forTextStyle: .title3)
    v.text = text
    return v
  }
  func updateUIView(_ uiView: UITextView, context: Context) {}
  func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
    guard let width = proposal.width else { return nil }
    return uiView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
  }
}

struct TaskView: View {
  @EnvironmentObject var store: StudyStore
  let skill: Skill
  let lesson: Lesson
  @State private var selection: Card?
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
          Passage(text: lesson.text) { selection = Card(word: $0, tr: "", example: lesson.text) }
            .panel()
          Text("Kelime veya söz öbeğini seçip “Kartlara ekle”ye dokun.").font(.footnote)
        } else {
          Button {
            store.say(lesson.audio)
            heard = true
          } label: {
            Label(heard ? "Tekrar dinle" : "Kaydı dinle", systemImage: "waveform")
          }.primaryAction()
        }
        question
      } else {
        Text(skill == .write ? lesson.write : lesson.speak).font(.title3).panel()
        if skill == .write {
          TextField(
            "Almanca taslak…",
            text: Binding(
              get: { store.book.drafts[lesson.title] ?? "" },
              set: { store.book.drafts[lesson.title] = $0 }), axis: .vertical
          ).lineLimit(6...30).panel()
          Text(
            "\(store.book.drafts[lesson.title,default:""].split(whereSeparator: \.isWhitespace).count) kelime · Otomatik kaydedildi"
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
            Label(item, systemImage: checks.contains(item) ? "checkmark.square.fill" : "square")
          }
        }
        Button(store.book.tasks.contains(skill.rawValue) ? "Tamamlandı ✓" : "Çalışmayı bitir") {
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
    }.navigationTitle(skill.rawValue)
      .sheet(item: $selection) { CardEditor(draft: $0) }
  }
  @ViewBuilder var question: some View {
    let right = reading ? lesson.right : lesson.heard
    let other = reading ? lesson.wrong : lesson.distractor
    Text(reading ? lesson.question : lesson.listenQuestion).font(.headline)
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
      }.disabled(!response.isEmpty || (!reading && !heard))
    }
    if !response.isEmpty {
      Text(response == right ? "Doğru" : "Doğru yanıt · " + right).font(.headline)
      Text(reading ? lesson.clue : lesson.audio)
      if response != right {
        Button("Yeniden dene") {
          response = ""
          flipped.toggle()
        }
      }
    }
  }
}
