import SwiftUI

enum StudyTheme: String, CaseIterable {
  case system, ocean, sage, lavender, sand
  var name: String {
    switch self {
    case .system: return L("Sistem")
    case .ocean: return L("Deniz")
    case .sage: return L("Adaçayı")
    case .lavender: return L("Lavanta")
    case .sand: return L("Kum")
    }
  }
  func background(_ scheme: ColorScheme) -> Color {
    let dark = scheme == .dark
    switch self {
    case .system: return Color(uiColor: .systemGroupedBackground)
    case .ocean:
      return dark
        ? Color(red: 0.03, green: 0.11, blue: 0.18) : Color(red: 0.87, green: 0.94, blue: 1)
    case .sage:
      return dark
        ? Color(red: 0.04, green: 0.14, blue: 0.12) : Color(red: 0.87, green: 0.96, blue: 0.91)
    case .lavender:
      return dark
        ? Color(red: 0.13, green: 0.09, blue: 0.19) : Color(red: 0.93, green: 0.90, blue: 1)
    case .sand:
      return dark
        ? Color(red: 0.17, green: 0.12, blue: 0.08) : Color(red: 1, green: 0.94, blue: 0.84)
    }
  }
}
struct StudyBackground: View {
  @Environment(\.colorScheme) private var scheme
  @AppStorage("background") private var theme: StudyTheme = .system
  var body: some View { theme.background(scheme).ignoresSafeArea() }
}
extension View {
  func studyList() -> some View { scrollContentBackground(.hidden).background(StudyBackground()) }
}
struct BackgroundPicker: View {
  @Environment(\.locale) private var locale
  @Environment(\.colorScheme) private var scheme
  @AppStorage("background") private var theme: StudyTheme = .system
  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      (Text("Arka plan") + Text(verbatim: " · " + theme.name)).font(.subheadline)
      LazyVGrid(columns: [GridItem(.adaptive(minimum: 44), spacing: 6)], spacing: 6) {
        ForEach(StudyTheme.allCases, id: \.self) { option in
          Button {
            theme = option
          } label: {
            Circle().fill(option.background(scheme))
              .overlay(
                Circle().strokeBorder(
                  theme == option ? Color.indigo : Color.secondary.opacity(0.5),
                  lineWidth: theme == option ? 3 : 1)
              )
              .overlay {
                if theme == option {
                  Image(systemName: "checkmark").bold().foregroundStyle(.primary)
                }
              }
              .frame(width: 44, height: 44)
          }.buttonStyle(.borderless).accessibilityLabel(option.name)
            .accessibilityAddTraits(theme == option ? .isSelected : [])
        }
      }
    }
  }
}

struct LanguageStart: View {
  @AppStorage("translation") private var language = "TR"
  @AppStorage("languageChosen") private var done = false
  var body: some View {
    Page {
      Lumi(mood: .happy).frame(width: 94, height: 94)
      Text("MitKarte").font(.largeTitle.bold())
      Text("Uygulama dili").font(.title2.bold())
      ForEach(["EN", "TR", "DE"], id: \.self) { code in
        Button {
          language = code
        } label: {
          HStack {
            Text(verbatim: code == "TR" ? "Türkçe" : code == "DE" ? "Deutsch" : "English").font(
              .headline)
            Spacer()
            Image(systemName: code == language ? "checkmark.circle.fill" : "circle")
              .foregroundStyle(.indigo)
          }.panel()
        }.buttonStyle(.plain).accessibilityAddTraits(language == code ? .isSelected : [])
      }
      Button("Devam") { done = true }.primaryAction()
    }
  }
}
