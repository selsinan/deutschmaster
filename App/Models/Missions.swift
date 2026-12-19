import Foundation

struct Mission: Identifiable {
  let title, icon: String
  let phrases, goals, questions, models: [String]
  var id: String { title }
  static let all: [Mission] = {
    let source = """
      Bäckerei|basket|zwei Brötchen;die Karte;der Beleg;sonst nichts;zum Mitnehmen|İki küçük ekmek iste;Kartla öde;Fiş iste|Guten Morgen! Was möchten Sie?;Wie möchten Sie bezahlen?;Brauchen Sie noch etwas?|Ich hätte gern zwei Brötchen.;Mit Karte, bitte!;Könnte ich bitte den Beleg haben?
      Bürgeramt|building.columns|die Anmeldung;der Ausweis;die Bescheinigung;der Termin;der Wohnsitz|Kayıt amacını söyle;Kimliğini sun;Belge sor|Was kann ich für Sie tun?;Haben Sie Ihren Ausweis dabei?;Haben Sie noch eine Frage?|Ich möchte meinen Wohnsitz anmelden.;Ja, hier ist mein Ausweis.;Wann bekomme ich die Bescheinigung?
      Wohnung|house|die Besichtigung;die Kaution;die Miete;der Einzug;die Nebenkosten|Evi görmeyi iste;Depozitoyu sor;Taşınma tarihi öner|Warum rufen Sie an?;Was möchten Sie wissen?;Wann könnten Sie einziehen?|Ich würde die Wohnung gern besichtigen.;Wie hoch ist die Kaution?;Ich könnte am ersten Mai einziehen.
      Arztpraxis|stethoscope|der Termin;die Schmerzen;seit gestern;die Versichertenkarte;vormittags|Randevu iste;Şikâyetini anlat;Saati onayla|Wie kann ich Ihnen helfen?;Welche Beschwerden haben Sie?;Geht es morgen um zehn?|Ich brauche bitte einen Termin.;Ich habe seit gestern Kopfschmerzen.;Ja, morgen um zehn passt mir.
      Bahnhof|tram|die Verspätung;der Anschluss;das Gleis;die Fahrkarte;umsteigen|Gecikmeyi belirt;Bağlantıyı sor;Peronu öğren|Was ist passiert?;Wohin möchten Sie fahren?;Was möchten Sie noch wissen?|Mein Zug hat Verspätung.;Gibt es einen Anschluss nach Bonn?;Von welchem Gleis fährt er ab?
      Vorstellungsgespräch|briefcase|die Erfahrung;das Team;die Stärke;der Einstieg;die Stelle|Deneyimini anlat;Güçlü yönünü söyle;Başlangıç tarihi ver|Welche Erfahrung haben Sie?;Was ist Ihre Stärke?;Wann könnten Sie anfangen?|Ich habe zwei Jahre im Verkauf gearbeitet.;Ich arbeite gern im Team.;Ich könnte im Juli anfangen.
      Apotheke|cross.case|das Rezept;abholen;vorrätig;die Bestellung;morgen|Reçeteyi sun;Stok sor;Teslim saati sor|Was brauchen Sie?;Haben Sie eine Frage?;Wir können es bestellen. Passt das?|Ich möchte dieses Rezept einlösen.;Ist das Medikament vorrätig?;Wann kann ich es morgen abholen?
      Bank|creditcard|das Konto;eröffnen;die Gebühr;die Bankkarte;per Post|Hesap iste;Ücreti sor;Kartın gelişini sor|Wie kann ich helfen?;Was ist Ihnen wichtig?;Noch eine Frage?|Ich möchte ein Konto eröffnen.;Wie hoch ist die monatliche Gebühr?;Kommt die Bankkarte per Post?
      Nachbarn|shippingbox|das Paket;annehmen;der Nachbar;klingeln;abholen|Paketi sor;Teşekkür et;Yardım öner|Suchen Sie etwas?;Ja, ich habe es angenommen.;Das mache ich gern.|Haben Sie ein Paket für mich?;Vielen Dank fürs Annehmen!;Ich nehme auch gern Pakete für Sie an.
      Restaurant|fork.knife|die Rechnung;getrennt;zusammen;das Trinkgeld;stimmt so|Hesabı iste;Ayrı öde;Bahşiş bırak|Darf es noch etwas sein?;Zusammen oder getrennt?;Das macht 18 Euro.|Die Rechnung, bitte.;Wir zahlen getrennt.;Hier sind zwanzig Euro, das stimmt so.
      Handwerker|wrench.and.screwdriver|die Heizung;defekt;der Vermieter;reparieren;zu Hause|Sorunu bildir;Tamir rica et;Uygun saat söyle|Was ist kaputt?;Was sollen wir tun?;Wann sind Sie da?|Die Heizung funktioniert nicht.;Könnten Sie sie bitte reparieren?;Ab vier bin ich zu Hause.
      Kita und Schule|backpack|mein Kind;krankmelden;das Fieber;fehlen;die Entschuldigung|Çocuğunu bildir;Süreyi açıkla;Belge sor|Warum rufen Sie an?;Wie lange fehlt Ihr Kind?;Gibt es weitere Fragen?|Ich möchte mein Kind krankmelden.;Es bleibt heute zu Hause.;Brauchen Sie eine schriftliche Entschuldigung?
      Gemeinsam etwas planen|person.2|der Besuch;der Mitschüler;das Geschenk;vereinbaren;mitbringen|Ziyaret öner;Hediye kararlaştır;Buluşma saati belirle|Was machen wir für unseren kranken Mitschüler?;Was bringen wir mit?;Wann treffen wir uns?|Wir könnten ihn am Samstag besuchen.;Wie wäre es mit einem Buch?;Treffen wir uns um drei am Bahnhof?
      """
    return source.split(separator: "\n").compactMap { row -> Mission? in
      let p = row.components(separatedBy: "|")
      guard p.count == 6 else { return nil }
      let fields = p.dropFirst(2).map { $0.components(separatedBy: ";") }
      guard fields.map(\.count) == [5, 3, 3, 3] else { return nil }
      return Mission(
        title: p[0], icon: p[1], phrases: fields[0], goals: fields[1], questions: fields[2],
        models: fields[3])
    }
  }()
  static let planning = all.first { $0.id == "Gemeinsam etwas planen" }
  static let everyday = all.filter { $0.id != planning?.id }

  static func boundedReply(_ reply: String, permitted: String) -> Bool {
    let tokens = reply.lowercased().split { !$0.isLetter && !$0.isNumber }
    let known = Set(permitted.lowercased().split { !$0.isLetter && !$0.isNumber })
    return !tokens.isEmpty && tokens.count <= 22
      && reply.components(separatedBy: CharacterSet(charactersIn: ".!?")).filter {
        !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
      }.count <= 2 && tokens.allSatisfy { known.contains($0) }
  }
}
