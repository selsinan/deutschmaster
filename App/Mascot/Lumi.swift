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
      drawAccessories(&ctx, ink: ink, cream: cream)
    }.aspectRatio(1, contentMode: .fit)
      .overlay(alignment: .topTrailing) {
        if let weather {
          Image(systemName: weather.rawValue).symbolRenderingMode(.multicolor).font(.title2)
        }
      }.accessibilityHidden(true)
  }
  private func drawAccessories(_ ctx: inout GraphicsContext, ink: Color, cream: Color) {
    func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ color: Color) {
      ctx.fill(Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h)), with: .color(color))
    }
    // German tricolour on a short pole held in the left paw.
    var pole = Path()
    pole.move(to: CGPoint(x: 7, y: 6))
    pole.addLine(to: CGPoint(x: 19, y: 85))
    ctx.stroke(pole, with: .color(ink), lineWidth: 3.6)
    ctx.stroke(pole, with: .color(Color(red: 0.96, green: 0.71, blue: 0.37)), lineWidth: 1.8)
    let gold = Color(red: 1, green: 0.8, blue: 0)
    for (i, stripe) in [Color.black, Color(red: 0.87, green: 0, blue: 0), gold].enumerated() {
      let y = 8 + CGFloat(i) * 6
      let x = 7 + CGFloat(i)
      var cloth = Path()
      cloth.move(to: CGPoint(x: x, y: y))
      cloth.addCurve(
        to: CGPoint(x: x + 26, y: y - 2),
        control1: CGPoint(x: x + 12, y: y - 7), control2: CGPoint(x: x + 17, y: y + 3))
      cloth.addLine(to: CGPoint(x: x + 27, y: y + 4.3))
      cloth.addCurve(
        to: CGPoint(x: x + 1, y: y + 6.3),
        control1: CGPoint(x: x + 18, y: y + 9.3), control2: CGPoint(x: x + 13, y: y - 0.7))
      cloth.closeSubpath()
      ctx.fill(cloth, with: .color(stripe))
    }
    oval(5, 3, 4.5, 4.5, gold)
    oval(13, 74, 12, 10, cream)
    oval(73, 76, 14, 11, cream)
    // One continuous loop of dough with crossed ends and coarse salt.
    var dough = Path()
    dough.move(to: CGPoint(x: 74, y: 90))
    dough.addCurve(
      to: CGPoint(x: 95, y: 77), control1: CGPoint(x: 86, y: 83), control2: CGPoint(x: 89, y: 61))
    dough.addCurve(
      to: CGPoint(x: 82, y: 94), control1: CGPoint(x: 101, y: 90), control2: CGPoint(x: 90, y: 94))
    dough.addCurve(
      to: CGPoint(x: 69, y: 77), control1: CGPoint(x: 74, y: 94), control2: CGPoint(x: 63, y: 90))
    dough.addCurve(
      to: CGPoint(x: 90, y: 90), control1: CGPoint(x: 75, y: 61), control2: CGPoint(x: 78, y: 83))
    for (width, color) in [
      (7.0, ink), (5.4, Color(red: 0.75, green: 0.31, blue: 0.07)),
      (3.0, Color(red: 0.96, green: 0.59, blue: 0.18)),
    ] {
      ctx.stroke(
        dough, with: .color(color), style: StrokeStyle(lineWidth: CGFloat(width), lineCap: .round))
    }
    for (x, y) in [(68, 81), (73, 72), (80, 81), (89, 71), (95, 79), (76, 92), (85, 93)] {
      oval(CGFloat(x), CGFloat(y), 2, 1.6, .white)
    }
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
