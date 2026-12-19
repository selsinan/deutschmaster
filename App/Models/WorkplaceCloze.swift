import Foundation

/// Original four-gap messages grouped by the most advanced rule in each set.
extension ClozeText {
  static func workplace(_ level: Level) -> [Self] {
    switch level {
    case .A1:
      return [
        Self(title: "Am Empfang", lines: [
          "Guten Morgen!",
          "Ich ___ neu am Empfang.",
          "Das Büro öffnet ___ acht Uhr.",
          "Hier liegt ___ Anmeldung für Gäste.",
          "Heute haben wir noch ___ Besucher."
        ], ids: ["A1_SEIN", "A1_UHR", "A1_UNG", "A1_KEIN"]),
        Self(title: "Unser Lager", lines: [
          "Hallo Malik,",
          "du ___ heute im Lager.",
          "Jedes Regal ___ eine Nummer.",
          "Die Kisten kommen ___ Italien.",
          "Hier ist ___ Rechnung für die Kisten."
        ], ids: ["A1_BIST", "A1_HABEN", "A1_AUS", "A1_UNG"]),
        Self(title: "Die Frühschicht", lines: [
          "Guten Morgen, Paul!",
          "Ich ___ heute in der Frühschicht.",
          "Die Arbeit beginnt ___ sechs Uhr.",
          "Der Laden ___ zwei Eingänge.",
          "Am Eingang links stehen ___ Kunden."
        ], ids: ["A1_SEIN", "A1_UHR", "A1_HABEN", "A1_KEIN"]),
        Self(title: "Die Dienstreise", lines: [
          "Hallo Leyla,",
          "morgen fahre ich ___ Bremen.",
          "Mein Zug fährt ___ neun Uhr.",
          "Das Hotel ___ einen Parkplatz.",
          "Ich brauche dort ___ Fahrkarten für den Bus."
        ], ids: ["A1_NACH", "A1_UHR", "A1_HABEN", "A1_KEIN"])
      ]
    case .A2:
      return [
        Self(title: "Ein Praktikumsplatz", lines: [
          "Liebe Hanna,",
          "ich interessiere mich ___ ein Praktikum im Labor.",
          "Gestern habe ich mich ___ einer kleinen Firma beworben.",
          "Heute spreche ich ___ der Leiterin.",
          "Ich nehme ___ Lebenslauf mit."
        ], ids: ["A2_FUER", "A2_BEI", "A2_MIT", "A2_ACK"]),
        Self(title: "Unterwegs zum Kunden", lines: [
          "Guten Tag, Frau Wolf,",
          "unser Techniker ___ schon nach Essen gefahren.",
          "Er fährt heute mit ___ Firmenwagen.",
          "Die neue Strecke ist kürzer ___ die alte.",
          "Er bringt ___ Ersatzmotor mit."
        ], ids: ["A2_PERFEKT", "A2_DAT", "A2_KOMP", "A2_ACK"]),
        Self(title: "Im Schulungsraum", lines: [
          "Hallo zusammen,",
          "nach ___ Kurs gibt es eine kurze Pause.",
          "Der zweite Teil ist länger ___ der erste.",
          "Bitte bringt ___ Laptop mit.",
          "Am Ende sprechen wir ___ der Trainerin."
        ], ids: ["A2_DAT", "A2_KOMP", "A2_ACK", "A2_MIT"]),
        Self(title: "Die neue Filiale", lines: [
          "Hallo David,",
          "gestern ___ unser Teamleiter aus Mainz gekommen.",
          "Er zeigt uns heute ___ Verkaufsraum.",
          "Der Eingang ist breiter ___ früher.",
          "Nach ___ Rundgang trinken wir zusammen Kaffee."
        ], ids: ["A2_PERFEKT", "A2_ACK", "A2_KOMP", "A2_DAT"])
      ]
    case .B1:
      return [
        Self(title: "Vor dem Bewerbungsgespräch", lines: [
          "Liebe Mira,",
          "ich bewerbe mich ___ eine Stelle in der Logistik.",
          "Seit gestern bereite ich mich ___ das Gespräch vor.",
          "Ich versuche, meine Berufserfahrung kurz ___ beschreiben.",
          "Ich übe mit dir, ___ du mir Tipps geben kannst."
        ], ids: ["B1_UM", "B1_PREP", "B1_ZU", "B1_DAMIT"]),
        Self(title: "Krankmeldung im Team", lines: [
          "Guten Morgen, Herr Maas,",
          "ich bleibe heute zu Hause, ___ ich Fieber habe.",
          "Ich habe dem Kollegen geschrieben, ___ mich heute vertritt.",
          "Bitte achten Sie ___ die geänderte Kundenliste.",
          "Ich hoffe, ___ ich morgen wieder arbeiten kann."
        ], ids: ["B1_WEIL", "B1_REL", "B1_ACHTEN", "B1_DASS"]),
        Self(title: "Rückmeldung zum Kurs", lines: [
          "Liebe Frau Mai,",
          "letzte Woche habe ich ___ Ihrem Telefontraining teilgenommen.",
          "Wir haben viel ___ schwierige Gespräche diskutiert.",
          "Ich bitte Sie ___ eine kurze Übung für unser Team.",
          "Ich möchte sie weitergeben, ___ alle davon profitieren."
        ], ids: ["B1_AN", "B1_UEBER", "B1_BITTE", "B1_DAMIT"]),
        Self(title: "Übergabe am Abend", lines: [
          "Hallo Nora,",
          "wir warten noch ___ den letzten Fahrer.",
          "Ich versuche, ihn telefonisch ___ erreichen.",
          "Bitte notiere die Uhrzeit, ___ wir die Tour morgen planen können.",
          "Der Kollege, ___ die Schlüssel verwaltet, bleibt bis acht."
        ], ids: ["B1_AUF", "B1_ZU", "B1_DAMIT", "B1_REL"])
      ]
    case .B2:
      return [
        Self(title: "Ein zusätzlicher Auftrag", lines: [
          "Guten Tag, Frau Kern,",
          "die Entscheidung hängt ___ der verfügbaren Kapazität ab.",
          "Mit dem ___ Verfahren sparen wir zwei Stunden.",
          "Der zusätzliche Auftrag ___ derzeit geprüft.",
          "Bitte informieren Sie uns, ___ wir die Schichten rechtzeitig einteilen können."
        ], ids: ["B2_AB", "B2_ADJ", "B2_PASSIV", "B1_DAMIT"]),
        Self(title: "Ein Fehler im Dienstplan", lines: [
          "Hallo Ben,",
          "ich stehe im Plan, ___ ich Urlaub beantragt habe.",
          "Wenn ich den Fehler früher bemerkt ___, hätte ich sofort angerufen.",
          "Wegen ___ Feiertags ist die Verwaltung heute geschlossen.",
          "Morgen ___ der Plan noch einmal kontrolliert."
        ], ids: ["B2_OBWOHL", "B2_HAETTE", "B2_GEN", "B2_PASSIV"]),
        Self(title: "Sicher an der Maschine", lines: [
          "Liebes Team,",
          "unser Betrieb investiert ___ die Sicherheit am Arbeitsplatz.",
          "Mit dem ___ Schutzsystem sinkt das Unfallrisiko.",
          "Vor dem Start ___ jeder Sensor einzeln getestet.",
          "Die Einweisung bleibt Pflicht, ___ die Bedienung einfacher geworden ist."
        ], ids: ["B2_IN", "B2_ADJ", "B2_PASSIV", "B2_OBWOHL"]),
        Self(title: "Verschobene Beratung", lines: [
          "Sehr geehrter Herr Graf,",
          "wegen ___ Stromausfalls musste die Beratung entfallen.",
          "Ihr Ersatztermin hängt ___ der Verfügbarkeit unserer Fachkraft ab.",
          "Wir bitten Sie ___ zwei Terminvorschläge.",
          "Anschließend ___ Ihnen die Bestätigung per E-Mail zugeschickt."
        ], ids: ["B2_GEN", "B2_AB", "B1_BITTE", "B2_PASSIV"])
      ]
    case .C1, .C2: return []
    }
  }
}
