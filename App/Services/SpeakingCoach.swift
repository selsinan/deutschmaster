import Foundation

enum SpeakingCoach {
  private static func context(_ track: Track, _ topic: SpeakingTopic) -> String {
    "German oral exam practice, CEFR \(track.level.rawValue), \(track.exam). \(topic.part): \(topic.title). Task: \(topic.prompt) Focus: \(topic.move.focus)."
  }

  static func questions(_ answer: SpokenAnswer, track: Track, topic: SpeakingTopic) async
    -> FollowUps
  {
    if LumiAssistant.unavailable == nil {
      let style =
        track.level == .A1 || track.level == .A2
        ? "Very short everyday questions, present tense, one idea each."
        : "Ask for a specific detail, then explore a different aspect or reason."
      let instruction = """
        \(context(track, topic))
        Act as the German examiner. Read the candidate's actual response. Ask exactly two different German follow-up questions suitable for this level. Refer to a concrete detail from the response, using at least one of its content words verbatim. Never assume additional facts or repeat an answered question. Use Sie. \(style)
        Return only two unnumbered lines ending with question marks.
        """
      let input = excerpt(answer.text, limit: 3000)
      if let raw = try? await LumiAssistant.respond(instruction, input: input),
        let pair = parseQuestions(raw, source: input)
      {
        return pair
      }
    }
    return practiceQuestions(answer.text, topic: topic, level: track.level)
  }

  private static func terms(_ text: String) -> [String] {
    let ignore: Set<String> = [
      "eine", "einen", "einem", "einer", "mein", "meine", "meinen", "auch", "hier", "dass", "sich",
      "aber", "oder", "sind", "habe", "haben", "wird", "dann", "sehr", "nicht", "diese", "weil",
      "dort", "über", "kann", "mich", "hatte", "würde", "meiner", "gibt", "immer", "noch", "muss",
      "wurde", "wenn", "können", "gerne", "warum", "finde",
    ]
    return text.split(whereSeparator: { !$0.isLetter }).map(String.init).filter {
      $0.count >= 4 && $0.count < 50 && !ignore.contains($0.lowercased())
    }
  }
  static func parseQuestions(_ raw: String, source: String) -> FollowUps? {
    let rows = raw.split(separator: "?").map { part in
      String(part).replacingOccurrences(
        of: #"^[\s\d).*:•-]+"#, with: "", options: .regularExpression
      )
      .trimmingCharacters(in: .whitespacesAndNewlines)
    }.filter { !$0.isEmpty }
    guard raw.filter({ $0 == "?" }).count == 2, rows.count == 2,
      rows.allSatisfy({ (4...220).contains($0.count) && !$0.contains("\n") }),
      rows[0].lowercased() != rows[1].lowercased()
    else { return nil }
    let content = Set(terms(source).map { $0.lowercased() })
    if !content.isEmpty && content.isDisjoint(with: terms(raw).map({ $0.lowercased() })) {
      return nil
    }
    return FollowUps(first: rows[0] + "?", second: rows[1] + "?", generated: true)
  }
  static func practiceQuestions(_ text: String, topic: SpeakingTopic, level: Level) -> FollowUps {
    let words = terms(text)
    let detail = words.last(where: { $0.first?.isUppercase == true }) ?? words.last ?? topic.title
    let simple = level == .A1 || level == .A2
    let first =
      simple
      ? "Sie sagen „\(detail)“. Können Sie das bitte buchstabieren?"
      : "Sie haben „\(detail)“ erwähnt. Können Sie das an einem Beispiel erklären?"
    let second: String
    switch topic.move {
    case .introduce: second = "Was machen Sie gern am Wochenende?"
    case .request: second = "Was möchten Sie noch?"
    case .exchange:
      second =
        simple ? "Wie ist das bei Ihren Freunden?" : "Was würden Sie Ihrem Gegenüber vorschlagen?"
    case .describe:
      second =
        simple ? "Was gefällt Ihnen daran?" : "Welcher Unterschied fällt Ihnen besonders auf?"
    case .plan:
      second =
        simple
        ? "Wer bringt die Getränke mit?" : "Wie würden Sie den Plan ändern, wenn jemand absagt?"
    case .narrate:
      second = simple ? "Mit wem machen Sie das gern?" : "Was würden Sie heute anders machen?"
    case .present: second = "Welcher Aspekt Ihres Themas ist für Sie besonders wichtig und warum?"
    case .clarify: second = "Wie würden Sie die Kernaussage in einem Satz zusammenfassen?"
    case .discuss: second = "Was könnte jemand gegen Ihre Position einwenden?"
    case .negotiate: second = "Welchen Kompromiss könnten Sie bei einer Ablehnung anbieten?"
    }
    return FollowUps(first: first, second: second, generated: false)
  }

  // Reserve space for every turn, even after a long presentation.
  static func excerpt(_ text: String, limit: Int) -> String {
    guard text.count > limit else { return text }
    let half = (limit - 3) / 2
    return String(text.prefix(half)) + " … " + text.suffix(half)
  }
  static func transcript(_ round: SpeakingRound) -> String {
    zip(round.prompts, round.answers).enumerated().map { index, pair in
      let time = pair.1.seconds.map(SpeakingRound.clock) ?? "untimed"
      let response = excerpt(pair.1.text, limit: index == 0 ? 1600 : 800)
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
      round.topic.move.focus + " · "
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
