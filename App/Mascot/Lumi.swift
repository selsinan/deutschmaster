import SwiftUI

enum Mood { case happy, playful, curious, sleepy }
struct Reaction: Identifiable {
  let id = UUID()
  let mood: Mood
  let text: String
}

struct Lumi: View {
  let mood: Mood
  var weather: SkyCondition? = nil
  var body: some View {
    Canvas { ctx, size in
      ctx.scaleBy(x: size.width / 100, y: size.height / 100)
      func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
        ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)), with: .color(color))
      }
      let ink = Color(red: 0.22, green: 0.11, blue: 0.08)
      var spikes = Path()
      for n in 0..<32 {
        let t = Double(n) * .pi / 16
        let r = n.isMultiple(of: 2) ? 46.0 : 38.0
        let p = CGPoint(x: 50 + r * cos(t), y: 54 + r * sin(t) * 0.88)
        if n == 0 { spikes.move(to: p) } else { spikes.addLine(to: p) }
      }
      spikes.closeSubpath()
      ctx.fill(
        spikes,
        with: .linearGradient(
          Gradient(colors: [Color(red: 0.64, green: 0.38, blue: 0.23), ink]),
          startPoint: CGPoint(x: 30, y: 8), endPoint: CGPoint(x: 55, y: 95)))
      let cream = Color(red: 1, green: 0.87, blue: 0.72)
      for x: CGFloat in [20, 64] {
        oval(x, 27, 17, 18, cream)
        oval(x + 3, 30, 11, 11, .pink.opacity(0.35))
      }
      oval(17, 34, 66, 55, cream)
      oval(21, 32, 31, 42, cream)
      oval(48, 32, 31, 42, cream)
      oval(30, 60, 40, 26, Color(red: 1, green: 0.94, blue: 0.85))
      for x: CGFloat in [31, 60] {
        let closed = mood == .sleepy || (mood == .playful && x > 40)
        if closed {
          var blink = Path()
          blink.move(to: CGPoint(x: x, y: 55))
          blink.addQuadCurve(
            to: CGPoint(x: x + 9, y: 55), control: CGPoint(x: x + 5, y: mood == .sleepy ? 61 : 49))
          ctx.stroke(blink, with: .color(ink), lineWidth: 2.5)
        } else {
          oval(x, 49, 10, 12, ink)
          oval(x + 2, 50, 4, 4, .white)
          oval(x + 6, 56, 2, 2, .white)
        }
        oval(x - 3, 62, 15, 7, .pink.opacity(0.35))
        oval(x - 3, 82, 16, 10, cream)
      }
      oval(44, 61, 12, 8, ink)
      oval(46, 62, 4, 2, .white.opacity(0.75))
      var smile = Path()
      smile.move(to: CGPoint(x: 43, y: 72))
      smile.addQuadCurve(
        to: CGPoint(x: 57, y: 72), control: CGPoint(x: 50, y: mood == .happy ? 84 : 78))
      ctx.stroke(smile, with: .color(ink), lineWidth: 2)
      if mood == .curious { oval(61, 42, 11, 3, ink) }
      if mood == .happy || mood == .playful {
        oval(49, 4, 23, 11, .green)
        oval(36, 9, 16, 8, .mint)
      }
    }.aspectRatio(1, contentMode: .fit)
      .overlay(alignment: .topTrailing) {
        if let weather {
          Image(systemName: weather.rawValue).symbolRenderingMode(.multicolor).font(.title2)
        }
      }.accessibilityHidden(true)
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
