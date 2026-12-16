import SwiftUI

enum Mood { case happy, playful, curious, sleepy }
struct Reaction: Identifiable {
  let id = UUID()
  let mood: Mood
  let text: String
}

struct Lumi: View {
  let mood: Mood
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
      ctx.fill(spikes, with: .color(.brown))
      let cream = Color(red: 1, green: 0.86, blue: 0.69)
      oval(18, 30, 64, 58, cream)
      for x: CGFloat in [32, 61] {
        let closed = mood == .sleepy || (mood == .playful && x > 40)
        oval(x, 52, 8, closed ? 2 : 9, ink)
        if !closed { oval(x + 2, 53, 3, 3, .white) }
        oval(x - 2, 63, 12, 6, .pink.opacity(0.35))
      }
      oval(45, 62, 10, 7, ink)
      if mood == .happy { oval(49, 1, 25, 12, .green) }
      if mood == .curious { oval(60, 43, 12, 3, ink) }
      if mood == .playful || mood == .happy { oval(46, 71, 8, 6, .pink) }
    }.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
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
