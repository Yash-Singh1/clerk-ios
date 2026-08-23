#if canImport(SwiftUI)
import SwiftUI

extension View {
  @ViewBuilder
  public nonisolated func environment(_ clerk: Clerk?) -> some View {
    if let clerk {
      environmentObject(clerk).environment(\.clerkInstance, clerk)
    } else {
      self
    }
  }
}

extension EnvironmentValues {
  @Entry package var clerkInstance: Clerk?
}
#endif
