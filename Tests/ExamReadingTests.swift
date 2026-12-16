import XCTest

@testable import StudyCore

final class ExamReadingTests: XCTestCase {
  private func word(_ text: String, _ x: Double, _ y: Double) -> ExamReading.Word {
    .init(x: x, y: y, text: text)
  }

  func testDTBQuestionsAreOrderedAndMarginsIgnored() {
    var words = [
      word("8", 65, 24), word("Lesen", 63, 130), word("Teil", 115, 130),
      word("1", 142, 131), word("footer", 200, 816), word("margin", 571, 322),
    ]
    for n in 1...5 {
      let y = 200 + Double(n) * 42
      words += [word("Aufgabe", 89, y), word(String(n), 63, y + 1), word("\(n).", 150, y)]
    }
    let blocks = ExamReading(exam: .dtb, page: 8).blocks(from: words.reversed())
    XCTAssertEqual(blocks.first, .init(text: "Lesen Teil 1", heading: true))
    XCTAssertEqual(blocks.count, 6)
    XCTAssertEqual(blocks.compactMap(\.label), ["1", "2", "3", "4", "5"])
    XCTAssertEqual(blocks.last?.text, "Aufgabe 5.")
  }

  func testDTBOptionsKeepTheirTitlesAndWrapWords() {
    let blocks = ExamReading(exam: .dtb, page: 9).blocks(from: [
      word("a", 61, 78), word("Die", 80, 78), word("Reise", 110, 78),
      word("Mit", 80, 92), word("Flug\u{00ad}", 100, 92), word("zeug.", 80, 106),
      word("mehr", 485, 106),
      word("b", 61, 148), word("Land", 80, 148), word("30", 80, 162), word("Seen", 103, 162),
    ])
    XCTAssertEqual(
      blocks,
      [
        .init(label: "a", text: "Mit Flugzeug.", title: "Die Reise"),
        .init(label: "b", text: "30 Seen", title: "Land"),
      ])
  }

  func testTwoColumnArticleFlowsBeforeTheNextOne() {
    let blocks = ExamReading(exam: .general, page: 9).blocks(from: [
      word("2", 57, 68), word("Der", 78, 74), word("Fahr-", 78, 86),
      word("plan", 308, 74), word("gilt.", 340, 74), word("3", 57, 245),
      word("6", 78, 252), word("Tage", 100, 252), word("frei.", 308, 252),
    ])
    XCTAssertEqual(
      blocks,
      [
        .init(label: "2", text: "Der Fahrplan gilt."),
        .init(label: "3", text: "6 Tage frei."),
      ])
  }

  func testForumMarkerIsPairedWithHeading() {
    let blocks = ExamReading(exam: .dtb, page: 13).blocks(from: [
      word("Ali", 128, 124), word("Hallo!", 128, 138), word("a", 92, 144),
      word("Eva", 128, 205), word("Hi!", 128, 219), word("b", 92, 225),
    ])
    XCTAssertEqual(blocks.map(\.title), ["Ali", "Eva"])
    XCTAssertEqual(blocks.map(\.text), ["Hallo!", "Hi!"])
  }

  func testNoReadableTextFallsBackToPDF() {
    XCTAssertEqual(ExamReading(exam: .dtb, page: 8).blocks(from: []), [])
    XCTAssertTrue(
      ExamReading(exam: .dtb, page: 17).blocks(from: [word("sample", 100, 520)]).isEmpty)
  }
}

final class ReadingRegressionTests: XCTestCase {
  func testDTBArticleBands() {
    let reader = ExamReading(exam: .dtb, page: 9)
    let blocks = reader.articleBlocks { y, count in
      let line = String(repeating: "a", count: count)
      return y > 172 && y < 180 ? line + "-" : line
    }
    XCTAssertEqual(blocks.compactMap(\.label), Array("abcdefgh").map(String.init))
    XCTAssertEqual(blocks.first?.title?.count,17)
    XCTAssertFalse(blocks.dropFirst().first?.text.contains("- ") ?? true)
    XCTAssertTrue(reader.articleBlocks { _,_ in "incomplete" }.isEmpty)
  }
  func testJoining() {
    let line = "Mitarbei- tern helfen im Ein- und Verkauf."
    let blocks = ExamReading(exam: .dtb,page: 10).blocks(from: [.init(x: 70, y: 120, text: line)])
    XCTAssertEqual(blocks.first?.text,"Mitarbeitern helfen im Ein- und Verkauf.")
  }
  func testSectionIsolatedProgress() {
    let stages = MockExam.dtb.stages
    var a = MockAttempt()
    a.answers = [1:"b",22:"-"]
    a.drafts = ["21 · Şikâyete yanıt":"  "]
    XCTAssertEqual(SectionProgress(stages[0],attempt:a).total,21)
    XCTAssertEqual(SectionProgress(stages[0],attempt:a).filled,1)
    a.drafts["21 · Şikâyete yanıt"]="Hallo"
    XCTAssertEqual(SectionProgress(stages[0],attempt:a).filled,2)
    XCTAssertEqual(SectionProgress(stages[1],attempt:a).filled,1)
    XCTAssertEqual(SectionProgress(stages[3],attempt:a).fraction,0)
  }
}
