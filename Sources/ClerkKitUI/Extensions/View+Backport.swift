//
//  View+Backport.swift
//  Clerk
//

#if os(iOS) || os(macOS)

import SwiftUI

enum ClerkSensoryFeedbackStyle {
  case error
  case selection
}

extension View {
  @ViewBuilder
  func clerkRemoveSidebarToggle() -> some View {
    if #available(iOS 17, macOS 14, *) {
      toolbar(removing: .sidebarToggle)
    } else {
      self
    }
  }

  @ViewBuilder
  func clerkAnimatedOpacity(
    _ opacity: Double,
    animation: Animation,
    value: some Equatable
  ) -> some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      self.animation(animation) {
        $0.opacity(opacity)
      }
    } else {
      self
        .opacity(opacity)
        .animation(animation, value: value)
    }
  }

  #if os(iOS)
  @ViewBuilder
  func presentationBackground(_ color: Color) -> some View {
    if #available(iOS 16.4, *) {
      presentationBackground(AnyShapeStyle(color))
    } else {
      background(color)
    }
  }
  #endif

  @ViewBuilder
  func clerkErrorShake(trigger: Bool) -> some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      phaseAnimator(
        [0, 10, -10, 10, -5, 5, 0],
        trigger: trigger,
        content: { content, offset in
          content.offset(x: offset)
        },
        animation: { _ in
          .linear(duration: 0.06)
        }
      )
    } else {
      self
    }
  }

  @ViewBuilder
  func clerkLastUsedBadgeOffset() -> some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      visualEffect { content, proxy in
        content.offset(y: -proxy.size.height / 2)
      }
    } else {
      offset(y: -12)
    }
  }

  @ViewBuilder
  func clerkSymbolReplaceTransition() -> some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      contentTransition(.symbolEffect(.replace))
    } else {
      self
    }
  }

  @ViewBuilder
  func clerkSymbolReplaceOffUpTransition() -> some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      contentTransition(.symbolEffect(.replace.offUp))
    } else {
      self
    }
  }

  @ViewBuilder
  func clerkPasskeyBounce(value: Bool) -> some View {
    if #available(iOS 17.0, macOS 14.0, *) {
      symbolEffect(.bounce.down, options: .nonRepeating, value: value)
    } else {
      self
    }
  }

  #if os(iOS)
  @ViewBuilder
  func sensoryFeedback<Value: Equatable>(
    _ feedback: ClerkSensoryFeedbackStyle,
    trigger: Value,
    condition: @escaping (Value, Value) -> Bool = { _, _ in true }
  ) -> some View {
    if #available(iOS 17, *) {
      let style: SwiftUI.SensoryFeedback = feedback == .error ? .error : .selection
      sensoryFeedback(style, trigger: trigger, condition: condition)
    } else {
      self
    }
  }

  @ViewBuilder
  func onChange<Value: Equatable>(
    of value: Value,
    initial: Bool = false,
    perform action: @escaping (Value, Value) -> Void
  ) -> some View {
    if #available(iOS 17, *) {
      onChange(of: value, initial: initial, action)
    } else {
      onFirstAppear { if initial { action(value, value) } }
        .onChange(of: value, perform: { [value] newValue in action(value, newValue) })
    }
  }

  func onChange(
    of value: some Equatable,
    initial: Bool = false,
    perform action: @escaping () -> Void
  ) -> some View {
    onChange(of: value, initial: initial) { _, _ in action() }
  }
  #endif

  @ViewBuilder
  func clerkScrollBounceBasedOnSize() -> some View {
    if #available(iOS 16.4, *) {
      scrollBounceBehavior(.basedOnSize)
    } else {
      self
    }
  }
}

#if os(iOS)
extension AnyTransition {
  @MainActor static var blurReplace: AnyTransition {
    if #available(iOS 17, *) {
      AnyTransition(.blurReplace(.downUp))
    } else {
      .opacity
    }
  }
}
#endif
#endif
