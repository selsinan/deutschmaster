import SwiftUI

struct DTBReview: View {
  @Binding var attempt: MockAttempt
  let save: () -> Void

  var paper: BerufExam? = nil

  var body: some View {
    let result = DTBResult(attempt, paper: paper)
    VStack(alignment: .leading, spacing: 10) {
      Text("Beceri puanları").font(.headline)
      Text(L("Lesen") + " · \(result.reading.formatted()) / 60")
      Text(L("Hören") + " · \(result.listening.formatted()) / 60")
      Text(L("Schreiben") + " · \(result.written?.formatted() ?? "—") / 60")
      Text(L("Sprechen") + " · \(result.oral?.formatted() ?? "—") / 60")
      if let total = result.total, let meets = result.meetsTarget {
        Text(L("Tahmini toplam · {0} / 240", total.formatted())).font(.title3.bold())
        Text(meets ? L("Deneme hedefi karşılandı.") : L("Deneme hedefi henüz karşılanmadı."))
      } else {
        Text(L("Dil bilgisi · {0} / 6. Yazma puanına dahildir.", result.language.formatted()))
        Text("Tahmini toplam için aşağıdaki değerlendirmeleri tamamla.").font(.footnote)
      }
      Text(
        "Hedef · Toplam en az 144. En az üç beceride 36 ve kalan beceride en az 24. Öz değerlendirme resmî sonuç vermez."
      ).font(.footnote)
    }.panel()
    if paper != nil {
      Text("Yazmada görevleri, anlatımın akışını, dil doğruluğunu ve kelime çeşitliliğini değerlendir. Konuşmada ayrıca telaffuza ve akıcılığa dikkat et.").font(.footnote)
      ratings("Schreiben", DTBResult.writing)
      ratings("Sprechen", DTBResult.speaking)
    } else {
      ratings("Yazma · s. 40–41, 48", DTBResult.writing)
      ratings("Konuşma · s. 42–43, 49", DTBResult.speaking)
    }
  }

  func ratings(_ title: String, _ rows: [DTBResult.Criterion]) -> some View {
    DisclosureGroup(L(title)) {
      ForEach(rows) { row in
        Picker(
          L(row.id),
          selection: Binding(
            get: { attempt.ratings?[row.id] ?? -1 },
            set: { value in
              var values = attempt.ratings ?? [:]
              values[row.id] = value < 0 ? nil : value
              attempt.ratings = values
              save()
            })
        ) {
          Text("Seç").tag(-1.0)
          ForEach(row.points, id: \.self) { score in
            Text(score.formatted()).tag(score)
          }
        }.pickerStyle(.menu)
      }
    }.panel()
  }
}
