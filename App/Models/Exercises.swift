import Foundation

struct Gap: Identifiable {
  let title: String
  let prompts: [String]
  let answers: [String]
  let tips: [String]
  var id: String { title }
  init(
    _ title: String, _ first: String, _ a: String, _ why: String, _ second: String, _ b: String,
    _ hint: String
  ) {
    self.title = title
    prompts = [first, second]
    answers = [a, b]
    tips = [why, hint]
  }
  func matches(_ text: String, at index: Int) -> Bool {
    let actual = text.split(whereSeparator: \.isWhitespace).joined(separator: " ").lowercased()
    return [answers[index], alternatives[index]].contains { actual == $0.lowercased() }
  }
  static let pills = [
    "auf", "in", "an", "mit", "für", "über", "vor", "nach", "aus", "bei", "zu", "von", "um",
  ]
  static let topics = [
    Gap(
      "Bewerbung", "Ich bewerbe mich ___ einer Firma.", "bei", "bei + Dativ · kurum",
      "Ich bewerbe mich ___ eine Stelle.", "um", "sich bewerben um + Akkusativ"),
    Gap(
      "Kurs", "Ich interessiere mich ___ Sprachen.", "für", "sich interessieren für + Akkusativ",
      "Ich nehme ___ einem Kurs teil.", "an", "teilnehmen an + Dativ"),
    Gap(
      "Bahnhof", "Wir warten ___ den Zug.", "auf", "warten auf + Akkusativ",
      "Dann fahren wir ___ Berlin.", "nach", "Artikelsiz şehirler için nach"),
    Gap(
      "Prüfung", "Ich bereite mich ___ die Prüfung vor.", "auf", "sich vorbereiten auf + Akkusativ",
      "Ich habe Angst ___ dem Ergebnis.", "vor", "Angst vor + Dativ"),
    Gap(
      "Team", "Ich spreche ___ der Chefin.", "mit", "mit + Dativ · konuşulan kişi",
      "Wir diskutieren ___ den Plan.", "über", "über + Akkusativ · konu"),
    Gap(
      "Reklamation", "Ich ärgere mich ___ den Defekt.", "über", "sich ärgern über + Akkusativ",
      "Ich bitte ___ Ersatz.", "um", "bitten um + Akkusativ"),
    Gap(
      "Besuch", "Anna kommt ___ der Schweiz.", "aus", "aus + Dativ · köken",
      "Sie fährt ___ ihrer Tante.", "zu", "zu + Dativ · kişiye yönelme"),
    Gap(
      "Freizeit", "Ich träume ___ einer Reise.", "von", "träumen von + Dativ",
      "Ich spare ___ ein Ticket.", "für", "für + Akkusativ · amaç"),
    Gap(
      "Gesundheit", "Ich leide ___ einer Allergie.", "an", "leiden an + Dativ · hastalık",
      "Ich achte ___ meine Ernährung.", "auf", "achten auf + Akkusativ"),
    Gap(
      "Zukunft", "Es hängt ___ den Kosten ab.", "von", "abhängen von + Dativ",
      "Wir investieren ___ die Zukunft.", "in", "investieren in + Akkusativ"),
  ]
  static let letters = [
    Gap(
      "Beschwerde", "Sehr geehrte Damen und Herren,\n___ möchte ich mich über den Kurs beschweren.",
      "hiermit", "Bu yazıyla", "Ich bitte Sie ___ der Kursgebühr.", "um Erstattung",
      "Ücret iadesi talebi"),
    Gap(
      "Stellungnahme", "___ sollte der Kurs später beginnen.", "Meiner Ansicht nach", "Bana göre",
      "___ spricht, dass mehr Personen teilnehmen könnten.", "Dafür", "Bu görüşü destekleyen"),
    Gap(
      "Informationsbitte", "Sehr geehrte Damen und Herren,\nich ___ Ihr Angebot.",
      "interessiere mich für", "Teklifinizle ilgileniyorum",
      "Könnten Sie mir bitte ___, wann der Kurs beginnt?", "mitteilen", "Bilgi vermek"),
  ]
}
