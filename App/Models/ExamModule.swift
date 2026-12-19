import Foundation

enum ExamModule: String, Hashable {
  case read = "Lesen"
  case listen = "Hören"
  case write = "Schreiben"
  case speak = "Sprechen"
  case language = "Sprachbausteine"
  case structures = "Wissenschaftssprachliche Strukturen"
  case readWrite = "Lesen und Schreiben"
  case listenWrite = "Hören und Schreiben"
  case languageWrite = "Sprachbausteine und Schreiben"

  var usesAudio: Bool { self == .listen || self == .listenWrite }
}

extension Track {
  var modules: [ExamModule] {
    switch exam {
    case Track.beruf: return [.read, .readWrite, .listen, .listenWrite, .languageWrite, .speak]
    case "DSH": return [.listen, .read, .structures, .write, .speak]
    case Track.plus: return [.read, .write, .listen, .language, .speak]
    case "telc Deutsch" where [.B1, .B2, .C1].contains(level):
      return [.read, .language, .listen, .write, .speak]
    default: return [.read, .listen, .write, .speak]
    }
  }
}

struct ModuleQuestion {
  let text: String
  let choices: [String]
  let correct: Int
  let explanation: String
}

extension DailyCourse {
  func questions(for module: ExamModule, language: String) -> [ModuleQuestion] {
    switch module {
    case .read:
      return examReading.map {
        ModuleQuestion(
          text: $0.prompt, choices: $0.options, correct: $0.answer,
          explanation: examEvidence[$0.evidence - 1])
      }
    case .listen:
      let audio = examAudio
      return audio.questions.map {
        ModuleQuestion(
          text: $0.prompt, choices: $0.options, correct: $0.answer,
          explanation: audio.evidence(for: $0))
      }
    case .language, .languageWrite, .structures:
      let rules = GrammarRule.cards(for: track.level)
      return (0..<4).map { i in
        let rule = rules[(number * 4 + i) % rules.count]
        let split = (number + i) % rule.options.count
        let choices = Array(rule.options[split...] + rule.options[..<split])
        return ModuleQuestion(
          text: rule.sentence(number + i), choices: choices,
          correct: choices.firstIndex(of: rule.answer) ?? 0,
          explanation: rule.explanation(language))
      }
    default: return []
    }
  }

  func writing(for module: ExamModule) -> String? {
    switch module {
    case .readWrite:
      return
        "Fassen Sie die wichtigsten Angaben aus dem Text für Ihr Team zusammen. Nennen Sie zwei Details und schlagen Sie den nächsten Schritt vor."
    case .listenWrite:
      return
        "Verfassen Sie eine Gesprächsnotiz. Nennen Sie das Thema, zwei wichtige Informationen und eine Rückfrage."
    case .write, .languageWrite: return examWriting
    default: return nil
    }
  }
}
