import SwiftUI

struct LumiStartup: View {
  let completed: Int
  @Environment(\.accessibilityReduceMotion) private var reduced
  @Environment(\.verticalSizeClass) private var height
  private var lists: Int { WordList.allCases.count }
  private var status: LocalizedStringKey {
    if completed < lists { return "Kelime listeleri kontrol ediliyor…" }
    if completed == lists { return "Kartların hazırlanıyor…" }
    return "Çalışman açılıyor…"
  }

  var body: some View {
    let compact = height == .compact
    ScrollView {
      VStack(spacing: compact ? 12 : 22) {
        Lumi(mood: .happy)
          .frame(width: compact ? 100 : 172, height: compact ? 100 : 172)
          .padding(12)
          .background(.indigo.opacity(0.08), in: Circle())
          .overlay(alignment: .topTrailing) {
            Image(systemName: "sparkles").font(.title2).foregroundStyle(.indigo)
              .padding(8).accessibilityHidden(true)
          }
        Text(verbatim: "MitKarte")
          .font(.system(.largeTitle, design: .rounded, weight: .bold))
        ProgressView(value: Double(completed), total: Double(lists + 2)) {
          Text(status)
        }
        .progressViewStyle(StartupBar())
        .animation(reduced ? nil : .easeOut(duration: 0.22), value: completed)
      }
      .frame(maxWidth: 320)
      .padding(.horizontal, 28)
      .padding(.top, compact ? 8 : 54)
      .padding(.bottom, 24)
      .frame(maxWidth: .infinity)
    }
    .scrollBounceBehavior(.basedOnSize)
    .background {
      LinearGradient(colors: [.indigo.opacity(0.09), .clear], startPoint: .top, endPoint: .bottom)
        .ignoresSafeArea()
    }
  }
}

private struct StartupBar: ProgressViewStyle {
  func makeBody(configuration: Configuration) -> some View {
    VStack(spacing: 16) {
      GeometryReader { proxy in
        Capsule().fill(.indigo.opacity(0.14))
          .overlay(alignment: .leading) {
            Capsule().fill(LinearGradient(colors: [.indigo, .blue], startPoint: .leading, endPoint: .trailing))
              .frame(width: proxy.size.width * (configuration.fractionCompleted ?? 0))
          }
      }.frame(height: 9)
      configuration.label?.font(.subheadline).foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
    }
  }
}
