import Foundation

extension AcademyTopic {
  // Existing rule ID, German focus, two additional contexts and a transfer task.
  static let syllabus = """
    A1_SEIN|ich · sein|Ich ___ heute frei.|Ich ___ aus Hamburg.|Wer bist du?
    A1_BIST|du · sein|Wo ___ du jetzt?|Du ___ mein Gast.|Frag einen Freund nach seinem Wohnort mit „Wo bist du zu Hause?“
    A1_HABEN|er / sie · haben|Meine Mutter ___ ein Fahrrad.|Ali ___ heute Geburtstag.|Was hat dein Freund in der Tasche?
    A1_WOHNEN|wir · wohnen|Wir ___ am Markt.|Seit Mai ___ wir hier.|Wo wohnt ihr?
    A1_MEIN|mein / meine|Hier ist ___ Schwester.|Das ist ___ Adresse.|Stell deine Familie vor.
    A1_KEIN|kein / keine|Hier fahren ___ Züge.|Heute kommen ___ Gäste.|Was hast du heute nicht im Kühlschrank?
    A1_UNG|die · -ung|Wann beginnt ___ Prüfung?|Wie groß ist ___ Wohnung?|Frag nach der Rechnung.
    A1_UHR|um · Uhrzeit|Der Film beginnt ___ neun Uhr.|Ich frühstücke ___ sieben Uhr.|Wann stehst du auf?
    A1_AUS|aus · Herkunft|Wir kommen ___ Spanien.|Sie kommt ___ Japan.|Woher kommst du?
    A1_NACH|nach · Reiseziel|Er reist ___ Madrid.|Wir fahren ___ Leipzig.|Wohin fährst du morgen?
    A1_KANN|können|Am Freitag ___ ich kommen.|Ich ___ dir helfen.|Was kannst du gut?
    A1_TRENN|aufstehen|Im Urlaub stehe ich spät ___.|Wann steht Anna ___?|Wann steht ihr am Sonntag auf?
    A1_EIN|ein / einen|Paul trägt ___ Hut.|Ich suche ___ Arzt.|Was kaufst du auf dem Markt?
    A1_WO|wo|___ ist das Hotel?|___ liegt mein Pass?|Frag nach einem Ort im Bahnhof.
    A1_ODER|oder|Kommst du heute ___ morgen?|Fährst du mit dem Bus ___ mit dem Rad?|Biete zwei Getränke zur Wahl an.
    A2_ACK|der → den|Wir besuchen ___ Onkel.|Sie öffnet ___ Schrank.|Wen besuchst du am Wochenende?
    A2_DAT|mit / nach · Dativ|Ich fahre mit ___ Fahrrad.|Nach ___ Essen lesen wir.|Wie fährst du zum Kurs?
    A2_ORT|wo · Dativ|Der Hund schläft unter ___ Stuhl.|Der Brief liegt auf ___ Tisch.|Wo liegt dein Handy?
    A2_ZIEL|wohin · Akkusativ|Ich hänge das Bild an ___ Schrank.|Er legt den Teppich auf ___ Boden.|Wohin legst du dein Handy?
    A2_PERFEKT|Perfekt · sein|Nina ___ nach Wien geflogen.|Mein Vater ___ nach Köln gezogen.|Wohin bist du gestern gefahren?
    A2_HAT|Perfekt · haben|Lina ___ eine Suppe gekocht.|Er ___ den Schlüssel gefunden.|Was hat dein Freund gestern gemacht?
    A2_KOMP|Komparativ · als|Der Park ist größer ___ der Garten.|Die Jacke ist teurer ___ das Hemd.|Vergleiche Bus und Bahn.
    A2_MIT|sprechen mit|Sie spricht ___ ihrem Arzt.|Er spricht ___ seinen Eltern.|Mit wem sprichst du oft?
    A2_ZU|zu · Personen|Er fährt ___ seinem Bruder.|Ich gehe ___ meiner Tante.|Zu wem gehst du nach der Arbeit?
    A2_VON|träumen von|Sie träumt ___ einer Reise.|Max träumt ___ einem Hund.|Wovon träumst du?
    A2_ZWECK|für · Zweck|Er spart ___ ein Fahrrad.|Wir sparen ___ den Urlaub.|Wofür sparst du gerade?
    A2_FUER|sich interessieren für|Sie interessiert sich ___ Kunst.|Wir interessieren uns ___ den Ausflug.|Wofür interessierst du dich?
    A2_BEI|sich bewerben bei|Sie bewirbt sich ___ einer Bank.|Ich bewerbe mich ___ einem Verlag.|Bei welcher Firma bewirbst du dich?
    A2_MUSS|müssen|Er ___ heute arbeiten.|Am Montag ___ ich früh los.|Was musst du morgen erledigen?
    A2_WENN|wenn|Ruf an, ___ du Zeit hast.|Ich koche, ___ ich früh zurück bin.|Was machst du, wenn es regnet?
    B1_WEIL|weil|Wir gehen, ___ der Laden schließt.|Sie lacht, ___ der Film lustig ist.|Warum lernst du Deutsch?
    B1_DASS|dass|Ich weiß, ___ du kommst.|Er glaubt, ___ die Bahn streikt.|Was hoffst du für morgen?
    B1_REL|Relativsatz · der|Das ist der Kollege, ___ uns hilft.|Ich kenne den Arzt, ___ dort arbeitet.|Beschreibe einen Nachbarn.
    B1_DAMIT|damit|Sie spricht laut, ___ wir alles hören.|Ich notiere es, ___ du es nicht vergisst.|Wie hilfst du jemandem beim Lernen?
    B1_ZU|versuchen zu|Ich versuche, mehr ___ lesen.|Wir versuchen, ruhig ___ bleiben.|Was versuchst du jeden Tag?
    B1_AUF|warten auf|Ich warte ___ den Arzt.|Sie wartet ___ das Ergebnis.|Worauf wartest du gerade?
    B1_AN|teilnehmen an|Wir nehmen ___ einer Schulung teil.|Ich nehme ___ dem Treffen teil.|An welchem Kurs nimmst du teil?
    B1_PREP|sich vorbereiten auf|Sie bereitet sich ___ die Reise vor.|Wir bereiten uns ___ das Fest vor.|Worauf bereitest du dich vor?
    B1_BITTE|bitten um|Ich bitte ___ einen Rückruf.|Sie bittet ___ Hilfe.|Bitte die Praxis um einen neuen Termin.
    B1_INTERESSE|Reflexivpronomen · mich|Ich ___ das Angebot.|Ich ___ Ihre Anzeige.|Antworte auf eine Wohnungsanzeige.
    B1_WUERDE|Konjunktiv II · würde|Ich ___ gern öfter reisen.|Am liebsten ___ ich zu Hause bleiben.|Was würdest du mit mehr Zeit machen?
    B1_ALS|als · Vergangenheit|___ ich ankam, war die Tür zu.|___ wir uns kennenlernten, war es Mai.|Was hast du als Kind gern gemacht?
    B1_OB|ob|Sie fragt, ___ der Platz frei ist.|Ich weiß nicht, ___ er Zeit hat.|Frag indirekt nach einem freien Zimmer.
    B1_TROTZ|trotzdem|Der Bus fällt aus. ___ komme ich pünktlich.|Es ist kalt. ___ schwimmt er im See.|Was machst du trotz schlechten Wetters?
    B1_SEIT|seit|Sie arbeitet hier ___ einem Jahr.|Ich kenne ihn ___ meiner Kindheit.|Seit wann wohnst du hier?
    B2_PASSIV|Vorgangspassiv|Der Vertrag ___ verlängert.|Die Ware ___ kontrolliert.|Beschreibe einen Schritt bei der Lieferung.
    B2_GEN|wegen · Genitiv|Wegen ___ Umbaus bleibt das Büro zu.|Wegen ___ Sturms endet das Fest früher.|Begründe eine Absage schriftlich.
    B2_HAETTE|Konjunktiv II · Vergangenheit|Wenn ich mehr geübt ___, wäre es leichter gewesen.|Wenn ich das gelesen ___, hätte ich reagiert.|Was hättest du anders gemacht?
    B2_ADJ|Adjektive · Dativ|Sie spricht mit dem ___ Leiter.|Er arbeitet mit der ___ Software.|Beschreibe die Arbeit mit einem neuen Gerät.
    B2_KII|Höfliche Bitte|___ Sie das kurz erläutern?|___ Sie mich morgen zurückrufen?|Bitte höflich um eine Fristverlängerung.
    B2_OBWOHL|obwohl|Wir liefern, ___ die Straße gesperrt ist.|Sie bleibt, ___ ihr Zug bald fährt.|Beschreibe eine überraschende Entscheidung.
    B2_AB|abhängen von|Der Preis hängt ___ der Menge ab.|Der Erfolg hängt ___ unserer Planung ab.|Wovon hängt der Erfolg eines Projekts ab?
    B2_IN|investieren in|Wir investieren ___ die Forschung.|Man investiert ___ den Ausbau.|Worin sollte deine Stadt investieren?
    B2_ERSTATTUNG|um Erstattung|Sie bittet ___ der Gebühren.|Ich bitte ___ der Fahrtkosten.|Verlange schriftlich eine Rückzahlung.
    B2_ANSICHT|Meiner Ansicht nach|___ fehlt uns Personal.|___ lohnt sich die Investition.|Nimm Stellung zum Homeoffice.
    B2_NOM|Nominalisierung|Das regelmäßige ___ verbessert die Aussprache.|Beim ___ hilft mir ein Wörterbuch.|Beschreibe den Nutzen des Lesens.
    B2_INDEM|indem|Wir sparen Zeit, ___ wir Aufgaben teilen.|Sie senkt die Kosten, ___ sie Material wiederverwendet.|Wie lässt sich Energie sparen?
    B2_REDE|Konjunktiv I|Der Arzt erklärt, die Lage ___ stabil.|Sie sagt, der Bericht ___ fertig.|Gib die Aussage eines Kollegen wieder.
    B2_ZWAR|zwar … aber|Der Weg ist ___ lang, aber sicher.|Wir haben ___ Zeit, aber kein Geld.|Wäge Vor- und Nachteile eines Angebots ab.
    B2_ZUK|sein + zu|Die Unterlagen sind bis Freitag ___ senden.|Der Betrag ist sofort ___ zahlen.|Formuliere eine verbindliche Anweisung.
    C1_KONZ|zwar … aber|Der Weg ist ___ kurz, aber steil.|Sie ist ___ jung, aber erfahren.|Vergleiche Preis und Qualität.
    C1_JE|je … desto|Je früher wir buchen, ___ günstiger wird es.|Je öfter ich übe, ___ leichter fällt es mir.|Verbinde Zeit und Lernerfolg.
    C1_OHNE|ohne dass|Es wurde dunkel, ___ dass wir es merkten.|Er kündigte, ___ dass jemand davon wusste.|Was blieb unbemerkt?
    C1_ANSTATT|statt zu|Er las weiter, ___ zu antworten.|Sie ging, ___ zu warten.|Nenne eine andere Handlung.
    C1_REL|deren|Die Frau, ___ Auto fehlt, ruft an.|Die Schule, ___ Dach neu ist, öffnet heute.|Beschreibe eine Person über ihren Beruf.
    C1_BEZUG|worauf|Das ist es, ___ ich warte.|Das ist etwas, ___ wir stolz sind.|Worauf hoffst du?
    C1_REDE|Indirekte Rede|Sie erklärt, die Frist ___ vorbei.|Er meint, das Ziel ___ erreichbar.|Gib eine Aussage weiter.
    C1_PART|sein + zu|Die Rechnung ist bis morgen ___ bezahlen.|Das Formular ist vollständig auszufüllen und ___ unterschreiben.|Formuliere eine Pflicht.
    C1_GEWESEN|Passiv im Perfekt|Die Straße ist gesperrt ___.|Das Paket ist abgeholt ___.|Was ist erledigt worden?
    C1_MODAL|haben … müssen|Wir haben früh aufstehen ___.|Er hat alles allein bezahlen ___.|Was musstest du gestern tun?
    C2_KAUM|kaum … da|Kaum war ich zu Hause, ___ rief sie an.|Kaum saßen wir, ___ fuhr der Zug los.|Erzähle zwei schnelle Ereignisse.
    C2_VERGLEICH|als + Konjunktiv|Sie sprach, ___ wäre sie dabei gewesen.|Er lachte, ___ hätte er gewonnen.|Beschreibe einen Eindruck.
    C2_IRREAL|Irreale Vergangenheit|Wäre ich früher aufgestanden, ___ ich den Bus erwischt.|Wäre sie hier gewesen, ___ sie geholfen.|Was wäre anders gelaufen?
    C2_GESCHWEIGE|geschweige denn|Er hat kaum Zeit zu essen, ___ denn zu kochen.|Sie kann kaum gehen, ___ denn laufen.|Steigere eine Schwierigkeit.
    C2_NICHT|nicht zuletzt|Das half ___ zuletzt den Kindern.|Wir siegten ___ zuletzt dank ihres Einsatzes.|Hebe einen Grund hervor.
    C2_KRAFT|kraft|Sie leitete die Sitzung ___ ihres Amtes.|Sie sprach ___ ihrer Vollmacht.|Begründe eine Befugnis.
    C2_UNGEACHTET|ungeachtet|Sie blieb ___ der Gefahr.|Er ging ___ unserer Warnung.|Nenne ein ignoriertes Hindernis.
    C2_GEDENKEN|gedenken|Wir gedenken ___ Opfer des Unglücks.|Sie gedenken ___ Toten.|Wessen wird heute gedacht?
    C2_KORRELAT|darin|Die Gefahr besteht ___, zu spät zu reagieren.|Der Vorteil liegt ___, Zeit zu sparen.|Worin besteht das Problem?
    C2_PASSIV|Zustand in der Vergangenheit|Die Straße ist lange gesperrt ___.|Das Büro ist über Nacht verschlossen ___.|Beschreibe einen früheren Zustand.
    """

  // ID, choices (correct first), explanations in TR/EN/DE, three prompts.
  static let extraRules: [GrammarRule] = """
    A1_KANN|kann,kannst,können|Ich ile kann kullan. Asıl fiil mastar olarak sona gelir.|Use kann with ich and put the infinitive last.|Bei ich steht kann, der Infinitiv steht am Ende.|Ich ___ gut kochen.|Heute ___ ich schwimmen.|Ich ___ Deutsch sprechen.
    A1_TRENN|auf,an,aus|Aufstehen ayrılır. Auf sona gider.|The prefix auf in aufstehen goes last.|Bei aufstehen steht auf am Satzende.|Ich stehe morgens um sechs Uhr ___.|Wir stehen früh ___.|Du stehst spät ___.
    A1_EIN|einen,einem,einer|Eril ismin belirsiz artikeli nesne durumunda einen olur.|Use einen for an indefinite masculine direct object.|Im Akkusativ wird ein vor maskulinen Nomen zu einen.|Ich kaufe ___ Apfel.|Er braucht ___ Stift.|Wir mieten ___ Wagen.
    A1_WO|Wo,Wen,Wer|Bir yer sorarken wo kullan.|Ask about a location with wo.|Mit wo fragt man nach einem Ort.|___ ist der Bahnhof?|___ liegt das Buch?|___ wohnst du?
    A1_ODER|oder,weil,dass|İki seçenek sunarken oder kullan.|Offer two alternatives with oder.|Oder verbindet zwei Alternativen.|Möchtest du Tee ___ Kaffee?|Zahlst du bar ___ mit Karte?|Bleibst du ___ gehst du?
    A2_ORT|dem,den,des|Sabit konumda wo sorusuna cevap verirken auf, unter ve neben ile Dativ kullan.|Use the dative after auf, unter or neben for a location.|Bei einer Ortsangabe mit auf, unter oder neben steht der Dativ.|Das Buch liegt auf ___ Tisch.|Ich sitze neben ___ Fenster.|Die Katze ist unter ___ Bett.
    A2_ZIEL|den,dem,des|Wohin ile sorulan yeni konumda bu edatlar Akkusativ alır.|Use the accusative for a destination with these two-way prepositions.|Bei einem Ziel verlangen diese Wechselpräpositionen den Akkusativ.|Ich lege das Buch auf ___ Tisch.|Wir stellen die Lampe neben ___ Stuhl.|Sie schiebt den Koffer unter ___ Tisch.
    A2_HAT|hat,hast,haben|Buradaki fiillerin Perfekt biçiminde er ve sie için hat kullan.|Use hat with these participles and a singular third-person subject.|Bei diesen Verben steht in der dritten Person Singular hat mit Partizip II.|Er ___ Brot gekauft.|Anna ___ lange gelesen.|Paul ___ den Bus verpasst.
    A2_MUSS|muss,müsst,musst|Ich ve er ile muss kullan. Mastar sonda kalır.|Use muss with ich and er, with the infinitive last.|Bei ich und er steht muss, der Infinitiv steht am Ende.|Ich ___ zum Arzt gehen.|Er ___ Deutsch lernen.|Heute ___ ich einkaufen.
    A2_WENN|wenn,denn,deshalb|Koşulu wenn ile başlat ve fiili sona koy.|Introduce a condition with wenn and put the verb last.|Wenn leitet eine Bedingung ein. Das Verb steht am Ende.|Ich komme, ___ ich Zeit habe.|Wir gehen, ___ es trocken bleibt.|Du kannst anrufen, ___ du Hilfe brauchst.
    B1_WUERDE|würde,würdet,würdest|Bir dilek anlatırken ich ile würde ve mastar kullan.|Use würde and an infinitive to express a wish with ich.|Ich würde mit Infinitiv drückt einen Wunsch aus.|Ich ___ gern länger bleiben.|Morgen ___ ich gern mitkommen.|Ich ___ lieber früher anfangen.
    B1_ALS|Als,Wenn,Wann|Geçmişte bir kez yaşanan bir olay veya dönem için als kullan.|Use als for a single past event or period.|Als bezeichnet ein einmaliges Ereignis oder eine Phase in der Vergangenheit.|___ ich geboren wurde, lebten wir in Bonn.|___ ich sechs war, zog ich nach Berlin.|___ ich gestern ankam, war es dunkel.
    B1_OB|ob,wenn,denn|Dolaylı evet-hayır sorusu ob ile başlar. Fiil sondadır.|Use ob for indirect yes/no questions. Put the verb last.|Indirekte Ja-Nein-Fragen beginnen mit ob. Das Verb steht am Ende.|Ich frage mich, ___ der Zug fährt.|Er fragt, ___ wir kommen.|Ich weiß nicht, ___ sie frei hat.
    B1_TROTZ|Trotzdem,Obwohl,Weil|Trotzdem ile başlayan ana cümlede fiil ikinci sırada kalır.|After trotzdem the finite verb comes second.|Nach trotzdem folgt direkt das konjugierte Verb.|Es regnet. ___ gehe ich raus.|Sie ist müde. ___ arbeitet sie weiter.|Er ist krank. ___ kommt er mit.
    B1_SEIT|seit,ab,vor|Geçmişte başlayıp süren durumlarda seit ve Dativ kullan.|Use seit and the dative for a situation continuing into the present.|Seit mit Dativ beschreibt eine Dauer bis heute.|Ich wohne hier schon ___ einem Jahr.|Wir warten schon ___ einer Stunde.|Er lernt schon ___ einem Monat Deutsch.
    B2_NOM|Lesen,lesen,liest|Fiil isimleşince büyük harfle başlar. Lesen kelimesinin artikeli das olur.|Capitalize a nominalized infinitive. Lesen takes das.|Ein substantivierter Infinitiv wird großgeschrieben und ist neutral.|Das ___ fällt ihm leicht.|Beim ___ mache ich Notizen.|Durch das ___ lerne ich viel.
    B2_INDEM|indem,denn,deshalb|Bir yöntemi indem ile açıkla. Fiil sona gelir.|Use indem to explain how something is done. Put the verb last.|Indem beschreibt das Mittel. Das Verb steht am Ende.|Wir sparen Strom, ___ wir das Licht ausschalten.|Sie lernt, ___ sie Fragen stellt.|Er hilft, ___ er zuhört.
    B2_REDE|sei,seien,seist|Dolaylı anlatımda sein fiilinin üçüncü tekil Konjunktiv I biçimi sei olur.|For third-person singular reported speech use sei for sein.|In der indirekten Rede steht für die dritte Person Singular von sein die Form sei.|Er sagt, der Zug ___ pünktlich.|Sie berichtet, die Tür ___ offen.|Er meint, das ___ richtig.
    B2_ZWAR|zwar,obwohl,weil|Zwar ilk noktayı kabul eder, aber karşıt yönü ekler.|Use zwar to concede a point and aber to contrast it.|Zwar räumt einen Punkt ein, aber ergänzt den Gegensatz.|Es ist ___ teuer, aber gut.|Sie ist ___ jung, aber erfahren.|Die Wohnung ist ___ klein, aber hell.
    B2_ZUK|zu,um,für|Sein ve zu ile mastar burada zorunluluk bildirir.|Here sein plus zu and the infinitive expresses an obligation.|Sein mit zu und Infinitiv drückt hier eine Pflicht aus.|Der Antrag ist online ___ stellen.|Die Frist ist ___ beachten.|Die Geräte sind regelmäßig ___ prüfen.
    """.split(separator: "\n").map { line in
      let p = line.components(separatedBy: "|")
      let options = p[1].components(separatedBy: ",")
      return GrammarRule(
        id: p[0], answer: options[0], tr: p[2], en: p[3], de: p[4], variants: Array(p[5...]),
        options: options)
    }
}
