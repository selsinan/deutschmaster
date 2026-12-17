import Foundation

/// Only the day and pace are persisted. Both sides of the conversation stay in memory.
struct DailyChat {
  let original: String
  let correction: String
  let reply: String
  let pace: Energy

  enum Edit: Equatable {
    case same(String)
    case remove(String)
    case insert(String)
  }

  var edits: [Edit] {
    func tokens(_ text: String) -> [String] {
      guard let regex = try? NSRegularExpression(pattern: #"[\p{L}\p{M}\d]+|\s+|."#) else {
        return [text]
      }
      return regex.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap {
        Range($0.range, in: text).map { String(text[$0]) }
      }
    }
    let old = tokens(original)
    let new = tokens(correction)
    let diff = new.difference(from: old)
    let removed = Set(
      diff.removals.compactMap { change -> Int? in
        if case let .remove(i, _, _) = change { return i }
        return nil
      })
    let inserted = Set(
      diff.insertions.compactMap { change -> Int? in
        if case let .insert(i, _, _) = change { return i }
        return nil
      })
    var result: [Edit] = []
    var i = 0
    var j = 0
    while i < old.count || j < new.count {
      if removed.contains(i) {
        result.append(.remove(old[i]))
        i += 1
      } else if inserted.contains(j) {
        result.append(.insert(new[j]))
        j += 1
      } else if j < new.count && i < old.count {
        result.append(.same(new[j]))
        i += 1
        j += 1
      } else {
        break
      }
    }
    return result
  }

  static func corrected(_ input: String) -> String {
    var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
    let fixes = [
      (#"\b(muede|mude)\b"#, "müde"),
      (#"\bich (?:ist|bist)\b"#, "ich bin"),
      (#"\bich (?:hat|hast)\b"#, "ich habe"),
      (#"\bich (?:geht|gehst)\b"#, "ich gehe"),
      (#"\bich (?:fühlt|fühlst)\b"#, "ich fühle"),
      (#"\bich fühle mir\b"#, "ich fühle mich"),
      (#"\bich fühle mich m[uü]d\b"#, "ich fühle mich müde"),
      (#"\bich bin (Hunger|Durst)\b"#, "ich habe $1"),
      (#"\bich habe hunger\b"#, "ich habe Hunger"),
      (#"\bich habe durst\b"#, "ich habe Durst"),
      (#"\bich habe (?:ein|eine|einen) plan\b"#, "ich habe einen Plan"),
      (#"\bwie geht (?:es )?du\b"#, "wie geht es dir"),
      (
        #"\bich habe ((?:(?:sehr|so|etwas) )?(?:müde|krank|traurig|glücklich|erschöpft))(?=\s*(?:$|[.!?,]|und\b|weil\b|aber\b|hast\b))"#,
        "ich bin $1"
      ),
      (#"\bich (?:fuhle|fuehle|fühl)\b"#, "ich fühle"),
      (
        #"\bich fühle ((?:(?:sehr|so|etwas|nicht) )?(?:müde|krank|traurig|gut|schlecht|einsam|besser|gestresst))\b"#,
        "ich fühle mich $1"
      ),
      (#"\bmir geht ((?:nicht |sehr )?(?:gut|schlecht|besser))\b"#, "mir geht es $1"),
      (#"\b(?:hast|hat) du (?:ein|eine|einen) plan\b"#, "hast du einen Plan"),
      (#"\bdu hast ein plan\b"#, "du hast einen Plan"),
      (#"\bich bin ein hungrig\b"#, "ich bin hungrig"),
    ]
    for (pattern, replacement) in fixes {
      text = text.replacingOccurrences(
        of: pattern, with: replacement, options: [.regularExpression, .caseInsensitive])
    }
    text = text.replacingOccurrences(
      of: #"(?i)(müde|schlecht|gut)[, ]+hast du "#, with: "$1. Hast du ",
      options: .regularExpression)
    var capital = true
    var output = ""
    var tail = ""
    for char in text {
      if ".?!".contains(char) {
        capital = true
        tail = ""
      } else {
        tail.append(char)
      }
      if capital && char.isLetter {
        output += char.uppercased()
        capital = false
      } else {
        output.append(char)
      }
    }
    if !tail.isEmpty, output.last?.isLetter == true || output.last?.isNumber == true {
      let clause = tail.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
      output +=
        [
          "hast du ", "bist du ", "wie geht", "und du", "was ", "warum ", "wann ", "kannst du ",
          "sollen wir ", "wie kann ",
        ].contains(where: clause.hasPrefix) ? "?" : "."
    }
    return output
  }

  static func local(_ input: String, previous: Energy? = nil) -> DailyChat {
    let source = String(input.trimmingCharacters(in: .whitespacesAndNewlines).prefix(350))
    let fixed = corrected(source)
    let text = fixed.lowercased()
    let words = Set(text.split { !$0.isLetter }.map(String.init))
    func has(_ terms: String...) -> Bool { terms.contains(where: words.contains) }
    let tired =
      has("müde", "erschöpft", "kaputt", "yorgun", "yorgunum") && !text.contains("nicht müde")
    let sick = has("krank", "kopfschmerzen", "erkältet") && !text.contains("nicht krank")
    let low =
      has("traurig", "einsam", "gestresst", "stress", "nervös", "angst")
      || (has("schlecht") && !text.contains("nicht schlecht")) || text.contains("nicht gut")
    let plan =
      has("lernplan", "vorschlag") || text.contains("was machen wir")
      || text.contains("was soll ich lernen")
      || (has("plan", "pläne")
        && (fixed.contains("?") || has("hast", "kannst", "bitte", "brauche", "mach", "keinen")))
    let positive = has("gut", "super", "prima", "toll", "glücklich", "motiviert", "fit", "besser")
    let pace: Energy =
      tired || sick || low
      ? .light
      : positive || text.contains("nicht müde")
        ? Energy.suggest(text.replacingOccurrences(of: "nicht müde", with: ""))
        : previous ?? .normal
    var reply: String
    if plan {
      switch pace {
      case .light:
        reply =
          "Ja, wir machen es heute kurz. Hör dir fünf Minuten lang die Karten an und gönn dir dann eine Pause."
      case .normal:
        reply =
          "Ja! Wiederhole erst fünf Wörter und bilde mit jedem einen Satz. Dafür nehmen wir uns 15 Minuten."
      case .strong:
        reply =
          "Ja! Lass uns 25 Minuten üben. Wir starten mit einer Prüfungsaufgabe und schauen uns dann die Grammatik an."
      }
      if tired {
        reply = "Du bist müde? Dann üben wir nur fünf Minuten mit den Karten. Danach ist Pause!"
      }
    } else if sick {
      reply = "Gute Besserung! Ruh dich erst einmal aus. Die Wörter können warten."
    } else if tired {
      reply =
        "Dann lass uns langsam anfangen. Hast du schlecht geschlafen oder war dein Tag anstrengend?"
    } else if has("geschlafen", "schlaf", "schlafen") && (low || has("wenig", "kaum")) {
      reply =
        "Nach so einer Nacht ist eine Pause sinnvoll. Wollen wir heute nur ein paar Wörter anhören?"
    } else if has("prüfung", "test", "examen") && has("bestanden", "geschafft") && !has("nicht") {
      reply = "Herzlichen Glückwunsch! Welcher Teil der Prüfung ist dir besonders gut gelungen?"
    } else if has("prüfung", "test", "examen") {
      reply =
        "Bei der Prüfung hilft ein kleiner erster Schritt. Welcher Teil macht dir am meisten Sorgen?"
    } else if low {
      reply = "Das klingt schwer. Was würde dir jetzt guttun?"
    } else if text.contains("nicht müde") {
      reply = "Schön, dass du noch Energie hast! Womit möchtest du anfangen?"
    } else if has("arbeit", "gearbeitet", "büro") {
      reply = "Wie lief es bei der Arbeit? Erzähl mir von einem Gespräch mit deinem Team."
    } else if has("durstig", "durst") {
      reply = "Möchtest du ein Glas Wasser? Wie würdest du im Café danach fragen?"
    } else if has("hungrig", "hunger") {
      reply = "Was möchtest du essen? Wir können zusammen eine Bestellung auf Deutsch üben."
    } else if has("plan", "pläne") {
      reply = "Das klingt interessant. Was hast du vor?"
    } else if has("lernen", "üben", "deutsch") {
      reply = "Gerne! Was möchtest du heute üben, Sprechen oder Schreiben?"
    } else if text.contains("und du") || text.contains("und dir") || text.contains("gehts dir")
      || text.contains("dir geht") || text.contains("geht es dir") || text.contains("geht’s dir")
    {
      reply = "Mir geht’s gut, danke! Ich freue mich auf unsere Übung. Was hast du heute vor?"
    } else if positive {
      reply = "Das freut mich! Was hat deinen Tag heute so schön gemacht?"
    } else if has("anstrengend", "anstrengender", "anstrengenden") {
      reply = "Das war sicher viel für dich. Was hat dich heute am meisten angestrengt?"
    } else if has("danke", "dankeschön") {
      reply = "Gern! Möchtest du noch etwas üben?"
    } else if has("hallo", "morgen", "servus") {
      reply = "Hallo! Wie fühlst du dich heute?"
    } else if fixed.hasSuffix("?") {
      reply = "Ich bin mir nicht sicher, was du meinst. Geht es um deinen Lernplan?"
    } else {
      reply = "Erzähl mir noch ein bisschen mehr. Wie fühlst du dich dabei?"
    }
    return DailyChat(original: source, correction: fixed, reply: reply, pace: pace)
  }

  static func answer(
    _ input: String, last: DailyChat?, pace: Energy?, track: Track, tone: CompanionTone
  ) async -> DailyChat {
    let fallback = local(input, previous: pace)
    let instructions = """
      You are Lumi, a German conversation partner at \(track.level.rawValue). \(tone.instruction)
      Answer the latest message directly, using the previous exchange for context. A study plan today is \(fallback.pace == .light ? "5 minutes of listening to cards" : fallback.pace == .normal ? "15 minutes of vocabulary" : "25 minutes of exam grammar").
      Output exactly two fields separated by |, no labels. First field: the learner's latest German message with only minimal spelling, punctuation and grammar fixes. Preserve correct wording and meaning. Second field: your natural German reply, one or two short sentences, no grammar notes.
      """
    let context =
      "Previous: \(last?.original ?? "") / \(last?.reply ?? "")\nLatest: \(fallback.original)"
    guard LumiAssistant.unavailable == nil,
      let raw = try? await LumiAssistant.respond(instructions, input: context)
    else { return fallback }
    let fields = raw.components(separatedBy: "|").map {
      $0.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    guard fields.count == 2, !fields[0].isEmpty, fields[0].count <= fallback.original.count + 40,
      fields[1].count > 3, fields[1].count <= 350, !raw.contains("\n\n")
    else { return fallback }
    let delta = Array(fields[0]).difference(from: Array(fallback.correction)).count
    return DailyChat(
      original: fallback.original,
      correction: delta <= max(4, fallback.original.count / 3) ? fields[0] : fallback.correction,
      reply: fields[1], pace: fallback.pace)
  }
}
