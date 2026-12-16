import PDFKit
import SwiftUI

struct Booklet: View {
  let document: PDFDocument
  let pages: ClosedRange<Int>
  @Binding var page: Int
  var exam: MockExam? = nil
  @State private var expanded = false
  @State private var showPDF = false
  @State private var reading: [ExamReading.Block] = []
  @State private var loadedPage: Int?
  @AppStorage("booklet.fontSize") private var fontSize = 0
  @State private var columnWidth: CGFloat = 340
  @State private var fittedSize: CGFloat = 18
  @ScaledMetric(relativeTo: .body) private var bodySize: CGFloat = 17
  @Environment(\.dynamicTypeSize) private var dynamicType

  private var controls: some View {
    HStack(spacing: 10) {
      Button {
        page -= 1
      } label: {
        Image(systemName: "chevron.left").frame(width: 44, height: 44)
      }.accessibilityLabel("Önceki sayfa").disabled(page <= pages.lowerBound)
      Spacer(minLength: 0)
      Picker("Sayfa", selection: $page) {
        ForEach(Array(pages), id: \.self) { Text("Sayfa \($0)").tag($0) }
      }.pickerStyle(.menu).font(.headline)
      Spacer(minLength: 0)
      Button {
        page += 1
      } label: {
        Image(systemName: "chevron.right").frame(width: 44, height: 44)
      }.accessibilityLabel("Sonraki sayfa").disabled(page >= pages.upperBound)
    }
  }

  private var displayOptions: some View {
    HStack(spacing: 12) {
      Picker("Görünüm", selection: $showPDF) {
        Text("Metin").tag(false)
        Text("PDF").tag(true)
      }.pickerStyle(.segmented)
      if showPDF {
        Button {
          expanded = true
        } label: {
          Image(systemName: "arrow.up.left.and.arrow.down.right").frame(width: 44, height: 44)
        }.accessibilityLabel("PDF’yi tam ekran aç")
      } else {
        Menu {
          Picker("Yazı boyutu", selection: $fontSize) {
            Text("Otomatik").tag(0)
            ForEach([16, 17, 19, 22, 26, 30], id: \.self) { size in
              Text("\(size) punto").tag(size)
            }
          }
        } label: {
          Image(systemName: "textformat.size").frame(width: 44, height: 44)
        }.accessibilityLabel("Yazı boyutu").accessibilityValue(fontSize == 0 ? "Otomatik" : "\(fontSize) punto")
      }
    }
  }

  var body: some View {
    VStack(spacing: 10) {
      controls
      if !reading.isEmpty && loadedPage == page { displayOptions }
      if exam != nil && loadedPage != page {
        ProgressView().frame(maxWidth: .infinity, minHeight: 120)
      } else if !showPDF, !reading.isEmpty {
        paragraphs
        controls
      } else if pages.contains(page) {
        PaperPage(document: document, page: page).id(page).frame(height: 410)
        if reading.isEmpty {
          Button("Tam ekran", systemImage: "arrow.up.left.and.arrow.down.right") { expanded = true }
        }
      }
    }
    .onChange(of: page, initial: true) { _, number in
      loadedPage = number
      guard pages.contains(number), let exam, let source = document.page(at: number - 1) else {
        reading = []
        return
      }
      reading = ExamReading(exam: exam, page: number).read(source)
      fitText()
    }
    .fullScreenCover(isPresented: $expanded) {
      VStack {
        Button("Kapat") { expanded = false }
        if pages.contains(page) { PaperPage(document: document, page: page).id(page) }
        controls
      }.padding()
    }
  }

  // Measure only when layout changes, never on a timer tick. Keep manual and
  // accessibility sizes under the reader's control.
  private func fitText() {
    let target: CGFloat = min(20, max(17, columnWidth / 18))
    let font = UIFont.systemFont(ofSize: target)
    let widest = reading.flatMap { [$0.title ?? "", $0.text] }
      .flatMap { $0.split(whereSeparator: \.isWhitespace) }
      .map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
    fittedSize = max(16, target * min(1, (columnWidth - 2) / max(1, widest)))
  }

  private var paragraphs: some View {
    let size = (fontSize == 0 ? fittedSize : CGFloat(fontSize)) * bodySize / 17
    return VStack(alignment: .leading, spacing: 14) {
      ForEach(reading.indices, id: \.self) { index in
        let block = reading[index]
        if index > 0 && block.label != nil { Divider().padding(.vertical, 3) }
        VStack(alignment: .leading, spacing: 10) {
          if let label = block.label {
            let layout = dynamicType.isAccessibilitySize || size > 25
              ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
              : AnyLayout(HStackLayout(alignment: .top, spacing: 10))
            layout {
              Text(verbatim: label).font(.system(size: size, weight: .bold, design: .rounded))
                .foregroundStyle(Color.indigo)
                .frame(minWidth: size * 1.7, minHeight: size * 1.7)
                .background(Color.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 9))
              if let title = block.title {
                Text(verbatim: title).font(.system(size: size + 1, weight: .bold))
                  .fixedSize(horizontal: false, vertical: true).padding(.top, 3)
                  .accessibilityAddTraits(.isHeader)
              } else if block.text.count < 90 {
                bodyText(block, size: size).padding(.top, 3)
              }
            }
          }
          if block.label == nil || block.title != nil || block.text.count >= 90 {
            bodyText(block, size: size)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
      }
    }
    .textSelection(.enabled)
    .environment(\.locale, Locale(identifier: "de_DE"))
    .background {
      GeometryReader { geo in
        Color.clear.onChange(of: geo.size.width, initial: true) { _, value in
          if value > 0 && value != columnWidth { columnWidth = value; fitText() }
        }
      }
    }
    .padding(.horizontal, 14).padding(.vertical, 18)
    .background(Color(uiColor: .secondarySystemGroupedBackground),
                in: RoundedRectangle(cornerRadius: 18))
  }

  private func bodyText(_ block: ExamReading.Block, size: CGFloat) -> some View {
    Text(verbatim: block.text)
      .font(.system(size: block.heading ? size + 2 : size,
                    weight: block.heading ? .bold : .regular))
      .lineSpacing(size * 0.24).lineLimit(nil)
      .fixedSize(horizontal: false, vertical: true)
      .frame(maxWidth: .infinity, alignment: .leading)
      .accessibilityAddTraits(block.heading ? .isHeader : [])
  }
}
