import SwiftUI

/// Keep the same view identity and gestures when Reduce Motion changes.
struct StudyPressStyle: ButtonStyle {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .scaleEffect(configuration.isPressed && !reduceMotion ? 0.96 : 1)
      .opacity(configuration.isPressed ? 0.78 : 1)
      .animation(reduceMotion ? nil : .snappy(duration: 0.19), value: configuration.isPressed)
  }
}

private struct StudyChange<Value: Equatable>: ViewModifier {
  @Environment(\.accessibilityReduceMotion) private var reduceMotion
  let value: Value

  func body(content: Content) -> some View {
    content.animation(reduceMotion ? nil : .smooth(duration: 0.25), value: value)
  }
}

extension View {
  func studyChange<Value: Equatable>(_ value: Value) -> some View {
    modifier(StudyChange(value: value))
  }

  /// Replace only the lesson content, leaving the scroll container and its checkpoint intact.
  func studyCard<ID: Hashable>(_ id: ID) -> some View {
    self.id(id).transition(.asymmetric(
      insertion: .offset(y: 12).combined(with: .opacity),
      removal: .scale(scale: 0.97).combined(with: .opacity)))
  }

  @ViewBuilder func goalSource(in namespace: Namespace.ID) -> some View {
    if #available(iOS 18.0, *) {
      matchedTransitionSource(id: "today", in: namespace) { source in
        source.clipShape(RoundedRectangle(cornerRadius: 26))
      }
    } else {
      self
    }
  }

  @ViewBuilder func goalTransition(in namespace: Namespace.ID, reduceMotion: Bool) -> some View {
    if #available(iOS 18.0, *), !reduceMotion {
      navigationTransition(.zoom(sourceID: "today", in: namespace))
    } else {
      self
    }
  }
}
