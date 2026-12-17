import Foundation

/// A submission check for practice drafts, not an exam grade.
enum WritingCheck {
  static func issue(_ text: String, level: Level) -> String? {
    let minimum: Int
    switch level {
    case .A1: minimum = 5
    case .A2: minimum = 8
    case .B1: minimum = 12
    case .B2: minimum = 18
    case .C1, .C2: minimum = 25
    }
    let words = text.lowercased().split { !$0.isLetter }.map(String.init)
    guard words.count >= minimum else {
      return L("Biraz daha ayrıntı ekle. Bu alıştırmada en az {0} kelime yaz.", minimum)
    }
    let distinct = Set(words)
    guard distinct.count >= minimum / 2 + 1,
      (Dictionary(grouping: words, by: { $0 }).values.map(\.count).max() ?? 0) * 2 <= words.count
    else {
      return L("Aynı kelimeleri tekrarlamak yerine birkaç farklı cümle yaz.")
    }
    let signals = Set(
      "ich sie wir du mich mein meine meiner meinen unser unsere uns ihr ihnen ihre ihren ihnen dir dich mir dein er es man die der das ein eine einem einen den dem des zu zum zur mit über an am im in für von aus auf und oder aber auch ist sind war habe hat haben bin bist nicht kann können möchte würde wird muss bitte danke sehr hallo liebe lieber geehrte geehrter grüße grüsse gern weil dass wenn um bis bei nach wie wo wann morgen heute kommen kommt treffen"
        .split(separator: " ").map(String.init))
    guard distinct.intersection(signals).count >= (level == .A1 ? 1 : 2) else {
      return L("Almanca cümleleri tanıyamadım. Özne ve fiil içeren bir cümleyle başla.")
    }
    return nil
  }
}
