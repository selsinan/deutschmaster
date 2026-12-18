import Foundation

enum SpeakingCoach {
  private static func context(_ track: Track, _ topic: SpeakingTopic) -> String {
    "German oral exam practice, CEFR \(track.level.rawValue), \(track.exam). \(topic.part): \(topic.title). Task: \(topic.prompt) Focus: \(topic.move.focus)."
  }

  static func respond(to answer: SpokenAnswer, in round: SpeakingRound, track: Track) async
    -> SpeakingReply
  {
    if LumiAssistant.unavailable == nil {
      let style =
        track.level == .A1 || track.level == .A2
        ? "Use very short everyday sentences in the present tense."
        : "Use precise language suitable for the level."
      let instruction = """
        \(context(track, round.topic))
        You are Lumi, the other participant in this situation. In German, respond directly to the latest learner answer in one short sentence. If they ask for something, respond in role. Then ask ONE natural follow-up about a concrete detail in their answer that fits the original task. Reuse a relevant word from the answer. Do not ask for information they have already given. No spelling, grading, translation, lists or labels. Use Sie. \(style)
        Output exactly: reaction | question?
        """
      let input =
        "Earlier dialogue:\n" + excerpt(transcript(round), limit: 1650)
        + "\nCurrent task/question: " + (round.prompt ?? "") + "\nLatest answer: "
        + excerpt(answer.text, limit: 1900)
      if let raw = try? await LumiAssistant.respond(instruction, input: input),
        let reply = parseReply(raw, source: answer.text, previous: round.replies.last?.question)
      {
        return reply
      }
    }
    return practiceReply(answer.text, in: round, level: track.level)
  }

  private static func terms(_ text: String) -> [String] {
    let ignore: Set<String> = [
      "eine", "einen", "einem", "einer", "mein", "meine", "meinen", "auch", "hier", "dass", "sich",
      "aber", "oder", "sind", "habe", "haben", "wird", "dann", "sehr", "nicht", "diese", "weil",
      "dort", "über", "kann", "mich", "hatte", "würde", "meiner", "gibt", "immer", "noch", "muss",
      "wurde", "wenn", "können", "gerne", "warum", "finde", "bitte", "möchte", "danke",
      "ohne", "hätte", "etwas", "wohne", "komme",
    ]
    return text.split(whereSeparator: { !$0.isLetter }).map(String.init).filter {
      $0.count >= 4 && $0.count < 50 && !ignore.contains($0.lowercased())
    }
  }

  static func parseReply(_ raw: String, source: String, previous: String?) -> SpeakingReply? {
    let pieces = raw.components(separatedBy: "|").map {
      $0.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    guard pieces.count == 2,
      pieces.allSatisfy({ (3...210).contains($0.count) && !$0.contains("\n") }),
      pieces[1].hasSuffix("?"), raw.filter({ $0 == "?" }).count == 1,
      pieces[1].lowercased() != previous?.lowercased(), !raw.lowercased().contains("buchstabier")
    else { return nil }
    let anchors = Set(terms(source).map { $0.lowercased() })
    if !anchors.isEmpty && anchors.isDisjoint(with: terms(raw).map({ $0.lowercased() })) {
      return nil
    }
    let words = Set(raw.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init))
    guard
      !words.isDisjoint(with: [
        "sie", "was", "warum", "wann", "wie", "wo", "welche", "welcher", "wer", "welches", "ist",
        "gibt", "möchten", "oder", "soll", "darf", "brauchen", "kann", "könnten", "hat", "haben",
        "war", "das", "und", "zum",
      ])
    else { return nil }
    return SpeakingReply(response: pieces[0], question: pieces[1], generated: true)
  }

  static func practiceReply(_ text: String, in round: SpeakingRound, level: Level) -> SpeakingReply
  {
    let earlier = round.answers.map(\.text).joined(separator: " ")
    let all = (earlier + " " + text).lowercased()
    let last = text.lowercased()
    let topic = round.topic
    let previous = round.replies.last?.question
    let simple = level == .A1 || level == .A2
    let detail =
      terms(text).last(where: { $0.first?.isUppercase == true })
      ?? terms(earlier).last(where: { $0.first?.isUppercase == true }) ?? topic.title
    func reply(_ response: String, _ candidates: [String]) -> SpeakingReply {
      let q = candidates.first(where: { $0 != previous }) ?? "Was möchten Sie dazu noch sagen?"
      return SpeakingReply(response: response, question: q, generated: false)
    }
    if topic.title == "Ein Glas Wasser" {
      let noIce =
        last.contains("ohne eis") || last.contains("kein eis")
        || (previous?.contains("Eis") == true && last.contains("ohne"))
      let response: String
      if noIce {
        response = "Gerne, ein Wasser ohne Eis."
      } else if last.contains("mit eis") {
        response = "Gerne, ein Wasser mit Eis."
      } else if last.contains("still") || last.contains("ohne kohlensäure")
        || last.contains("ohne sprudel")
      {
        response = "Natürlich, ein stilles Wasser."
      } else if last.contains("sprudel") || last.contains("mit kohlensäure") {
        response = "Gerne, ein Wasser mit Sprudel."
      } else if last.contains("groß") || last.contains("gross") {
        response = "Gerne, ein großes Glas."
      } else if last.contains("klein") {
        response = "Gerne, ein kleines Glas."
      } else {
        response = "Ich bringe Ihnen gerne Wasser."
      }
      var options: [String] = []
      if !noIce && !all.contains("eis") {
        options.append("Möchten Sie das Wasser mit oder ohne Eis?")
      }
      if !["still", "sprudel", "kohlensäure"].contains(where: all.contains) {
        options.append("Möchten Sie stilles Wasser oder Wasser mit Sprudel?")
      }
      if !all.contains("groß") && !all.contains("gross") && !all.contains("klein") {
        options.append("Darf es ein großes oder ein kleines Glas sein?")
      }
      return reply(
        response,
        options + ["Möchten Sie eine Scheibe Zitrone dazu?", "Möchten Sie noch etwas trinken?"])
    }
    if topic.move == .introduce {
      if last.contains("fußball") || last.contains("fussball") {
        return reply(
          "Fußball ist ein tolles Hobby.",
          ["Mit wem spielen Sie Fußball?", "Wie oft spielen Sie in der Woche?"])
      }
      if let range = text.range(
        of: #"(?i)\b(?:wohne|lebe|bin)\s+in\s+[\p{L}-]+"#, options: .regularExpression),
        let home = text[range].split(whereSeparator: \.isWhitespace).last
      {
        return reply(
          "Schön, Sie kennenzulernen.",
          ["Was machen Sie gern in \(home)?", "Was gefällt Ihnen an Ihrem Wohnort?"])
      }
      if last.contains("deutsch") {
        return reply(
          "Sie sprechen Deutsch.", ["Wo lernen Sie Deutsch?", "Mit wem sprechen Sie Deutsch?"])
      }
      return reply(
        "Danke für Ihre Antwort.",
        ["Welche Sprachen sprechen Sie zu Hause?", "Was machen Sie am Wochenende?"])
    }
    if topic.title == "Frühstück" {
      let drinks = last.contains("kaffee") || last.contains("tee")
      return reply(
        drinks ? "Ich verstehe." : "Ich frühstücke auch gern.",
        drinks
          ? ["Wann frühstücken Sie am Wochenende?", "Wer frühstückt mit Ihnen?"]
          : ["Was trinken Sie zum Frühstück?", "Wann frühstücken Sie am Wochenende?"])
    }
    if topic.title == "Eine Reise" {
      if last.contains("zug") || last.contains("bahn") {
        return reply(
          "Sie sind also mit der Bahn gereist.",
          ["Wie haben Sie die Zugfahrt erlebt?", "Würden Sie wieder mit der Bahn fahren?"])
      }
      return reply(
        "Sie erwähnen „\(detail)“.",
        [
          "Was hat Sie auf dieser Reise besonders überrascht?",
          "Was würden Sie bei der nächsten Reise anders machen?",
        ])
    }
    if topic.title == "Arbeitsumfeld" {
      if last.contains("homeoffice") || last.contains("zu hause") {
        return reply(
          "Sie sprechen über die Arbeit von zu Hause.",
          [
            "Wie bleiben Sie im Homeoffice mit Ihrem Team in Kontakt?",
            "Welche Aufgaben erledigen Sie lieber vor Ort?",
          ])
      }
      return reply(
        "Sie erwähnen „\(detail)“ im Arbeitsalltag.",
        [
          "Wie zeigt sich das konkret in Ihrem Team?",
          "Was könnte die Leitung in dieser Situation verbessern?",
        ])
    }
    if let prompts = topicQuestions[topic.title] {
      return reply("Sie erwähnen „\(detail)“.", prompts)
    }
    let response = simple ? "Danke für Ihre Antwort." : "Sie sprechen von „\(detail)“."
    switch topic.move {
    case .request:
      return reply("Ja, gerne.", ["Wie viele Brötchen möchten Sie?", "Was darf es noch sein?"])
    case .exchange:
      return reply(response, ["Was gefällt Ihnen daran?", "Wie ist das bei Ihren Kollegen?"])
    case .describe:
      return reply(response, ["Was fällt Ihnen bei „\(detail)“ auf?", "Was ist bei Ihnen anders?"])
    case .plan: return reply(response, ["Wann passt es Ihnen?", "Welche Aufgabe übernehmen Sie?"])
    case .narrate:
      return reply(
        response, ["Wie war das für Sie?", "Mit wem möchten Sie das noch einmal machen?"])
    case .present:
      return reply(
        response,
        ["Welche Erfahrung haben Sie damit gemacht?", "Welche Folgen hat das in der Praxis?"])
    case .clarify:
      return reply(
        response,
        ["Wie würden Sie „\(detail)“ kurz erklären?", "Welches Beispiel verdeutlicht das?"])
    case .discuss:
      return reply(
        response,
        ["Was spricht für diese Position?", "Wie würden Sie auf einen Einwand reagieren?"])
    case .negotiate:
      return reply(
        response,
        ["Wie setzen Sie Ihren Vorschlag um?", "Welche Alternative könnten Sie anbieten?"])
    case .introduce: return reply(response, ["Was machen Sie gern?", "Wo wohnen Sie?"])
    }
  }

  private static let topicQuestions: [String: [String]] = [
    "Ein Buch": [
      "Welcher Gedanke aus dem Buch beschäftigt Sie noch?",
      "Wem würden Sie dieses Buch empfehlen und warum?",
    ],
    "Ein Film": ["Wie hat der Film auf Sie gewirkt?", "Wie hätten Sie den Film enden lassen?"],
    "Ein Konzert": [
      "Wie hat das Publikum auf die Musik reagiert?",
      "Was blieb Ihnen nach dem Konzert in Erinnerung?",
    ],
    "Ein Sportereignis": [
      "In welchem Moment wurde es besonders spannend?",
      "Wie hat das Publikum das Ergebnis aufgenommen?",
    ],
    "Ein wichtiger Mensch": [
      "Was haben Sie von dieser Person gelernt?", "Wie hilft Ihnen das heute?",
    ],
    "Eine Entscheidung": [
      "Welche Alternative hatten Sie damals?", "Würden Sie sich heute genauso entscheiden?",
    ],
    "Autofreie Innenstadt": [
      "Wie würden Sie die Bedenken des Einzelhandels berücksichtigen?",
      "Wie könnte die Stadt den Erfolg messen?",
    ],
    "Ein Nachbarschaftsfest": [
      "Wie teilen wir das Budget von 300 Euro auf?",
      "Wer übernimmt die Organisation bei schlechtem Wetter?",
    ],
    "Ein Arbeitgeber": [
      "Wie arbeiten die Abteilungen in diesem Betrieb zusammen?",
      "Was erleichtert neuen Mitarbeitenden den Einstieg?",
    ],
    "Berufswahl": [
      "Welches Erlebnis hat Ihre Entscheidung am stärksten beeinflusst?",
      "Welchen Rat würden Sie Berufseinsteigern geben?",
    ],
    "Berufliches Vorbild": [
      "Wie verhält sich Ihr Vorbild in schwierigen Situationen?",
      "Wie wenden Sie das selbst bei der Arbeit an?",
    ],
    "Stellensuche": [
      "Woran erkennen Sie ein passendes Stellenangebot?", "Was würden Sie bei einer Absage tun?",
    ],
    "Vorstellungsgespräch": [
      "Wie würden Sie auf eine unerwartete Frage reagieren?",
      "Was möchten Sie vom Arbeitgeber erfahren?",
    ],
    "Produkt oder Dienstleistung": [
      "Welche Rückmeldung von Kunden wäre besonders nützlich?",
      "Was würden Sie am Angebot verändern?",
    ],
    "Selbstständigkeit": [
      "Wie gewinnen Sie Ihre ersten Kunden?", "Wie wollen Sie finanzielle Risiken begrenzen?",
    ],
    "Schichttausch": [
      "Wer muss dem Tausch zustimmen?", "Wie würden Sie den Tausch im Team dokumentieren?",
    ],
    "Mittagspause": ["Wo könnten wir in der Pause hingehen?", "Wann treffen wir uns dafür?"],
    "Beschädigte Ware": [
      "Wie informieren wir die betroffenen Kunden?", "Was sollten wir beim Verpacken ändern?",
    ],
  ]

  // Reserve space for every turn, even after a long presentation.
  static func excerpt(_ text: String, limit: Int) -> String {
    guard text.count > limit else { return text }
    let half = (limit - 3) / 2
    return String(text.prefix(half)) + " … " + text.suffix(half)
  }
  static func transcript(_ round: SpeakingRound) -> String {
    zip(round.prompts, round.answers).enumerated().map { index, pair in
      let time = pair.1.seconds.map(SpeakingRound.clock) ?? "untimed"
      let response = excerpt(pair.1.text, limit: index == 0 ? 1350 : 700)
      return "Prompt: \(pair.0)\nAnswer \(index+1) [\(time)]: \(response)"
    }.joined(separator: "\n")
  }
  static func report(_ round: SpeakingRound, track: Track, language: String) async
    -> SpeakingFeedback?
  {
    guard round.complete else { return nil }
    if LumiAssistant.unavailable == nil {
      let lang = language == "DE" ? "German" : language == "EN" ? "English" : "Turkish"
      let instruction = """
        \(context(track, round.topic))
        Assess the opening and both answers in \(lang), keeping German quotations in German. Times are recordings in mm:ss or untimed. Opening practice target: \(round.topic.seconds) seconds. Ignore punctuation and possible recognition errors. Do not assess pronunciation or give a score. Return exactly three short plain fields separated by | without labels.
        1. Grammar: cite a short real example and show a German correction with a reason if needed. Do not invent mistakes.
        2. Format: identify fulfilled and missing task requirements with evidence, including relevance of each follow-up answer.
        3. One concrete next step with a better German example for this level.
        """
      if let raw = try? await LumiAssistant.respond(instruction, input: transcript(round)),
        let result = parseReport(raw)
      {
        return result
      }
    }
    return localReport(round)
  }
  static func parseReport(_ raw: String) -> SpeakingFeedback? {
    let parts = raw.components(separatedBy: "|").map {
      $0.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    guard parts.count == 3, parts.allSatisfy({ (5...1200).contains($0.count) }) else { return nil }
    return SpeakingFeedback(grammar: parts[0], format: parts[1], next: parts[2], generated: true)
  }

  static func localReport(_ round: SpeakingRound) -> SpeakingFeedback {
    let corrections = [
      ("ich habe gegangen", "ich bin gegangen"), ("ich bin gearbeitet", "ich habe gearbeitet"),
      ("ich habe müde", "ich bin müde"), ("ich wohnt", "ich wohne"),
      ("ich hat", "ich habe"), ("mit den bus", "mit dem Bus"),
      ("ich bin hunger", "ich habe Hunger"), ("ich bin durst", "ich habe Durst"),
      ("ich komme aus die türkei", "ich komme aus der Türkei"),
    ]
    var grammar = L(
      "Sınırlı kural kontrolünde eşleşme yok. Fiil konumunu ve artikelleri gözden geçir.")
    outer: for answer in round.answers {
      for (pattern, fix) in corrections {
        if let match = answer.text.range(
          of: "\\b" + pattern + "\\b", options: [.regularExpression, .caseInsensitive])
        {
          grammar = L("Olası düzeltme") + " · „" + answer.text[match] + "“ → „" + fix + "“"
          break outer
        }
      }
    }
    let markers: [String]
    switch round.topic.move {
    case .introduce: markers = ["heiße", "heisse", "wohne", "komme", "bin", "mein"]
    case .exchange: markers = ["was", "wer", "wann", "wie", "wo", "welche", "warum"]
    case .request: markers = ["bitte", "möchte", "hätte", "könnten", "danke"]
    case .plan: markers = ["könnten", "vorschlag", "schlage", "übernehme", "sollen", "wollen"]
    case .describe: markers = ["sieht", "sehe", "gibt", "mehr", "weniger", "prozent"]
    case .present:
      markers = ["zuerst", "zunächst", "beispiel", "abschließend", "schluss", "danach"]
    case .clarify: markers = ["bedeutet", "also", "heißt", "meint", "sagt"]
    case .discuss: markers = ["weil", "denn", "deshalb", "meinung", "allerdings", "einerseits"]
    case .negotiate: markers = ["stattdessen", "alternativ", "könnten", "wenn", "lösung", "aber"]
    case .narrate: markers = ["damals", "war", "hatte", "habe", "danach", "fand"]
    }
    let opening = Set(
      (round.answers.first?.text ?? "").lowercased().split(whereSeparator: { !$0.isLetter }).map(
        String.init))
    let found = markers.filter { opening.contains($0) }
    let format =
      topicTitle(round.topic.move.focus) + " · "
      + (found.isEmpty
        ? L(
          "İlk yanıtta örnek ifadeler bulunamadı. Şunları deneyebilirsin: {0}",
          markers.prefix(3).joined(separator: ", "))
        : L("İlk yanıtta bulunan ipuçları: {0}", found.joined(separator: ", ")))
    let short = round.answers.dropFirst().contains {
      $0.text.split(whereSeparator: \.isWhitespace).count < 4
    }
    return SpeakingFeedback(
      grammar: grammar, format: format,
      next: short
        ? L("Kısa yanıtını tam bir cümleyle genişlet.")
        : L("Görevdeki her maddeyi yanıtlarından bir örnekle eşleştir."), generated: false)
  }
}
