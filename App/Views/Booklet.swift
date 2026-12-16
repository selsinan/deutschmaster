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
  @AppStorage("booklet.fontSize") private var fontSize = 19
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
            ForEach([17, 19, 22, 26, 30], id: \.self) { size in
              Text("\(size) punto").tag(size)
            }
          }
        } label: {
          Image(systemName: "textformat.size").frame(width: 44, height: 44)
        }.accessibilityLabel("Yazı boyutu").accessibilityValue("\(fontSize) punto")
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
    }
    .fullScreenCover(isPresented: $expanded) {
      VStack {
        Button("Kapat") { expanded = false }
        if pages.contains(page) { PaperPage(document: document, page: page).id(page) }
        controls
      }.padding()
    }
  }

  private var paragraphs: some View {
    let size = bodySize * CGFloat(fontSize) / 17
    return VStack(alignment: .leading, spacing: 16) {
      ForEach(reading.indices, id: \.self) { index in
        let block = reading[index]
        if index > 0 && block.label != nil { Divider() }
        let layout =
          dynamicType.isAccessibilitySize
          ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
          : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
        layout {
          if let label = block.label {
            Text(verbatim: label).font(.system(size: size, weight: .bold, design: .rounded))
              .foregroundStyle(Color.indigo)
              .frame(minWidth: size * 1.8, minHeight: size * 1.8)
              .background(Color.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
          }
          VStack(alignment: .leading, spacing: 8) {
            if let title = block.title {
              Text(verbatim: title).font(.system(size: size, weight: .bold))
            }
            if !block.text.isEmpty {
              Text(verbatim: block.text)
                .font(
                  .system(
                    size: block.heading ? size + 2 : size,
                    weight: block.heading ? .bold : .regular)
                )
                .accessibilityAddTraits(block.heading ? .isHeader : [])
            }
          }
          .lineSpacing(size * 0.28)
          .fixedSize(horizontal: false, vertical: true)
          .padding(.top, block.label == nil ? 0 : size * 0.22)
          .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
      }
    }
    .textSelection(.enabled)
    .environment(\.locale, Locale(identifier: "de_DE"))
    .panel()
  }
}
