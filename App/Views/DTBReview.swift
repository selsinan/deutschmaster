import SwiftUI

struct DTBReview: View {
  @Binding var attempt: MockAttempt
  let save: () -> Void

  var body: some View {
    let result = DTBResult(attempt)
    VStack(alignment: .leading, spacing: 10) {
      Text("Beceri puanları").font(.headline)
      Text("Lesen · \(result.reading.formatted()) / 60")
      Text("Hören · \(result.listening.formatted()) / 60")
      Text("Schreiben · \(result.written?.formatted() ?? "—") / 60")
      Text("Sprechen · \(result.oral?.formatted() ?? "—") / 60")
      if let total = result.total, let meets = result.meetsTarget {
        Text("Tahmini toplam · \(total.formatted()) / 240").font(.title3.bold())
        Text(meets ? "Deneme hedefi karşılandı." : "Deneme hedefi henüz karşılanmadı.")
      } else {
        Text("Dil bilgisi · \(result.language.formatted()) / 6. Yazma puanına dahildir.")
        Text("Tahmini toplam için aşağıdaki değerlendirmeleri tamamla.").font(.footnote)
      }
      Text(
        "Hedef · Toplam en az 144. En az üç beceride 36 ve kalan beceride en az 24. Öz değerlendirme resmî sonuç vermez."
      ).font(.footnote)
    }.panel()
    ratings("Yazma · s. 40–41, 48", DTBResult.writing)
    ratings("Konuşma · s. 42–43, 49", DTBResult.speaking)
  }

  func ratings(_ title: String, _ rows: [DTBResult.Criterion]) -> some View {
    DisclosureGroup(title) {
      ForEach(rows) { row in
        Picker(
          row.id,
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
