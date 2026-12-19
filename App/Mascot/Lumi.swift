import SwiftUI

enum Mood { case happy, playful, curious, sleepy }
struct Reaction: Identifiable {
  let id = UUID()
  let mood: Mood
  let text: String
}

/// Normalized art bounds keep dividers and adjacent scenes out of the card.
struct Illustration: View {
  let asset: String
  let panel: Int

  private var bounds: CGRect {
    let xs: [CGFloat]
    let ys: [CGFloat]
    let width: CGFloat
    let height: CGFloat
    switch asset {
    case "LumiWeather":
      xs = [0, 627, 1254]
      ys = [0, 600, 1254]
      width = 1254
      height = 1254
    case "IdiomScenes":
      xs = [0, 626, 1254]
      ys = [0, 628, 1254]
      width = 1254
      height = 1254
    case "IdiomsC2":
      xs = [0, 418, 845, 1261]
      ys = [0, 405, 804, 1247]
      width = 1261
      height = 1247
    default:
      width = 1254
      height = 1254
      xs = [0, 418, 836, 1254]
      switch asset {
      case "IdiomsA2": ys = [0, 380, 771, 1254]
      case "IdiomsB1": ys = [0, 375, 788, 1254]
      case "IdiomsB2": ys = [0, 389, 819, 1254]
      case "LumiIdioms5": ys = [0, 396, 793, 1254]
      case "IdiomsC1": ys = [0, 414, 828, 1254]
      default: ys = [0, 418, 836, 1254]
      }
    }
    let columns = xs.count - 1
    let x = panel % columns
    let y = panel / columns
    let inset: CGFloat = asset == "LumiWeather" ? 0 : 10
    return CGRect(
      x: (xs[x] + inset) / width, y: (ys[y] + inset) / height,
      width: (xs[x + 1] - xs[x] - inset * 2) / width,
      height: (ys[y + 1] - ys[y] - inset * 2) / height)
  }

  var body: some View {
    let rect = bounds
    Color.clear.aspectRatio(rect.width / rect.height, contentMode: .fit)
      .overlay {
        GeometryReader { geo in
          let w = geo.size.width / rect.width
          let h = geo.size.height / rect.height
          Image(asset).resizable().frame(width: w, height: h)
            .offset(x: -rect.minX * w, y: -rect.minY * h)
        }
      }.clipped()
      // The full sprite sheet extends beyond its tile, including over sibling controls.
      .allowsHitTesting(false).accessibilityHidden(true)
  }
}

struct Lumi: View {
  let mood: Mood
  @EnvironmentObject private var weather: LocalWeather
  @Environment(\.accessibilityReduceMotion) private var reduced
  var body: some View {
    let outfit = LumiOutfit(weather.reading)
    Illustration(asset: "LumiWeather", panel: outfit.rawValue)
      .id(outfit).transition(.opacity)
      .rotationEffect(.degrees(mood == .curious ? -8 : mood == .sleepy ? 7 : 0))
      .overlay(alignment: .topTrailing) {
        if mood != .happy {
          Image(
            systemName: mood == .sleepy
              ? "zzz" : mood == .curious ? "questionmark.bubble.fill" : "sparkles"
          )
          .font(.caption.bold()).foregroundStyle(.indigo).padding(3).background(
            .regularMaterial, in: Circle())
        }
      }
      .animation(reduced ? nil : .easeInOut(duration: 0.28), value: outfit)
      .accessibilityHidden(true)
  }
}

struct Reactions: ViewModifier {
  @EnvironmentObject var store: StudyStore
  @Environment(\.accessibilityReduceMotion) var reduced
  func body(content: Content) -> some View {
    content.safeAreaInset(edge: .top, spacing: 0) {
      if let item = store.banner {
        HStack {
          Lumi(mood: item.mood).frame(width: 48, height: 48)
          Text(item.text).font(.subheadline.bold())
          Spacer()
        }.padding(.horizontal).padding(.vertical, 4).background(.regularMaterial)
          .id(item.id).transition(.opacity).allowsHitTesting(false)
          .accessibilityElement(children: .combine)
          .task(id: item.id) {
            try? await Task.sleep(for: .seconds(3))
            if store.banner?.id == item.id { store.banner = nil }
          }
      }
    }.animation(reduced ? nil : .spring(duration: 0.35), value: store.banner?.id)
  }
}
