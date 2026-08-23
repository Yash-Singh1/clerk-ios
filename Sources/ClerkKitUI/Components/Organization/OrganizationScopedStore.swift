//
//  OrganizationScopedStore.swift
//

#if os(iOS) || os(macOS)

import Combine
import Foundation

@MainActor
protocol OrganizationScopedContent: ObservableObject where ObjectWillChangePublisher == ObservableObjectPublisher {
  associatedtype Scope: Equatable & Sendable

  var scope: Scope { get }
  func start()
  func retire()
}

@MainActor
final class OrganizationScopedStore<Content: OrganizationScopedContent>: ObservableObject {
  @Published private var content: Content?
  private var changes: AnyCancellable?
  private let make: @MainActor (Content.Scope) -> Content

  init(make: @escaping @MainActor (Content.Scope) -> Content) {
    self.make = make
  }

  var boundScope: Content.Scope? {
    content?.scope
  }

  func bind(_ scope: Content.Scope?) {
    guard scope != content?.scope else { return }

    changes = nil
    content?.retire()
    content = scope.map(make)
    changes = content?.objectWillChange.sink { [weak self] in self?.objectWillChange.send() }
    content?.start()
  }

  func content(for scope: Content.Scope?) -> Content? {
    guard let scope, let content, content.scope == scope else { return nil }
    return content
  }
}

#endif
