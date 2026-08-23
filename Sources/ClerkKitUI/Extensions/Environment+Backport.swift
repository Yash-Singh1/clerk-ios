#if os(iOS) || os(macOS)
import ClerkKit
import Combine
import SwiftUI

protocol EnvironmentSource: DynamicProperty {
  associatedtype StoredValue
  @MainActor var wrappedValue: StoredValue { get }
}

extension SwiftUI.Environment: EnvironmentSource {}
extension EnvironmentObject: EnvironmentSource {}

/// On iOS 16, typed environment reads need EnvironmentObject to subscribe to model changes.
@propertyWrapper
struct Environment<Value, Source: EnvironmentSource>: DynamicProperty where Value == Source.StoredValue {
  private var source: Source

  init(_ path: KeyPath<EnvironmentValues, Value>) where Source == SwiftUI.Environment<Value> {
    source = .init(path)
  }

  @MainActor
  init(_: Value.Type) where Value: ObservableObject, Source == EnvironmentObject<Value> {
    source = .init()
  }

  init<Model: ObservableObject>(_: Model.Type) where Value == Model?, Source == SwiftUI.Environment<Value> {
    self.init(\.[ModelKey<Model>()])
  }

  init(_: Clerk.Type) where Value == Clerk?, Source == SwiftUI.Environment<Value> {
    self.init(\.clerkInstance)
  }

  @MainActor var wrappedValue: Value {
    source.wrappedValue
  }
}

typealias Bindable = ObservedObject

/// EnvironmentObject traps on missing values. ClerkUIContext needs optional reads
/// to forward just the models present when a sheet or destination is created.
private struct ModelKey<Model: ObservableObject>: EnvironmentKey, Hashable {
  static var defaultValue: Model? {
    nil
  }
}

extension EnvironmentValues {
  fileprivate subscript<Model>(_: ModelKey<Model>) -> Model? {
    get { self[ModelKey<Model>.self] }
    set { self[ModelKey<Model>.self] = newValue }
  }
}

extension View {
  @ViewBuilder
  nonisolated func environment<Model: ObservableObject>(_ model: Model?) -> some View {
    if let model {
      environmentObject(model).environment(\.[ModelKey<Model>()], model)
    } else {
      self
    }
  }
}
#endif
