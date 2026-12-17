#if DEBUG
  import Foundation

  /// Paired recordings. Only the exercise and the prior question supply hints.
  struct SpeechSample {
    let topic: SpeakingTopic
    let question: String?
    let reference: String
    var hints: SpeechHints { SpeechHints(topic: topic, question: question) }

    static let samples: [SpeechSample] = {
      var list: [SpeechSample] = []
      func add(_ track: Track, _ title: String, _ question: String?, _ reference: String) {
        guard let topic = SpeakingTopic.list(for: track).first(where: { $0.title == title }) else {
          return
        }
        list.append(SpeechSample(topic: topic, question: question, reference: reference))
      }
      let basic = Track(level: .A1, exam: "telc Deutsch")
      let general = Track(level: .B2, exam: "telc Deutsch")
      let job = Track(level: .B2, exam: Track.beruf)
      let size = "Darf es ein großes oder ein kleines Glas sein?"
      add(basic, "Ein Glas Wasser", size, "Ich möchte ein großes Glas.")
      add(basic, "Ein Glas Wasser", size, "Ein kleines, bitte.")
      add(basic, "Ein Glas Wasser", nil, "Ein Wasser ohne Eis, bitte.")
      add(basic, "Ein Glas Wasser", nil, "Lieber einen Tee, danke.")
      add(general, "Eine Reise", nil, "Am Bahnhof haben wir den letzten Zug verpasst.")
      add(general, "Eine Reise", nil, "Wir sind mit dem Fahrrad ans Meer gefahren.")
      add(general, "Autofreie Innenstadt", nil, "Die Händler befürchten weniger Umsatz.")
      add(general, "Ein Nachbarschaftsfest", nil, "Für das Fest brauchen wir Tische und Stühle.")
      add(job, "Arbeitsumfeld", nil, "Im Homeoffice bleibe ich mit meinem Team in Kontakt.")
      add(job, "Schichttausch", nil, "Meine Kollegin übernimmt die nächste Schicht.")
      add(job, "Stellensuche", nil, "Ich schicke Ihnen meine Bewerbung und meinen Lebenslauf.")
      add(job, "Beschädigte Ware", nil, "Wir erstatten den Kaufpreis noch heute.")
      return list
    }()
  }

  struct SpeechMeasurement {
    let text: String
    let milliseconds: Int
    let errors: Int
    let wordCount: Int

    init(reference: String, text: String, milliseconds: Int) {
      self.text = text
      self.milliseconds = milliseconds
      func tokens(_ input: String) -> [String] {
        input.lowercased().replacingOccurrences(of: "ß", with: "ss")
          .split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
      }
      let target = tokens(reference)
      wordCount = target.count
      // Levenshtein over words. Empty hypotheses count as deletions.
      var row = Array(0...target.count)
      for (i, token) in tokens(text).enumerated() {
        var next = [i + 1]
        for (j, expected) in target.enumerated() {
          next.append(min(row[j + 1] + 1, next[j] + 1, row[j] + (token == expected ? 0 : 1)))
        }
        row = next
      }
      errors = row[target.count]
    }

    static func summary(_ runs: [Self]) -> String {
      let count = runs.reduce(0) { $0 + $1.wordCount }
      guard count > 0 else { return "—" }
      let errors = runs.reduce(0) { $0 + $1.errors }
      let ms = runs.reduce(0) { $0 + $1.milliseconds } / runs.count
      return String(format: "WER %.1f%% · %d ms", 100 * Double(errors) / Double(count), ms)
    }
  }

  struct SpeechComparison {
    let baseline, contextual: SpeechMeasurement
  }
#endif
