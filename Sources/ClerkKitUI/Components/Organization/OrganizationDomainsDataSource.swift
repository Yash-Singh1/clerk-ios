//
//  OrganizationDomainsDataSource.swift
//

#if os(iOS) || os(macOS)

import ClerkKit
import Combine
import Foundation

@MainActor
final class OrganizationDomainsDataSource: OrganizationScopedContent {
  let scope: OrganizationScope
  let list: OrganizationPagedList<OrganizationDomain, Void>
  @Published var error: Error?

  private var canReadDomains: Bool {
    !scope.access.isDisjoint(with: [.readDomains, .manageDomains])
  }

  private var changes: AnyCancellable?

  init(scope: OrganizationScope, pageSize: Int = 10) {
    let organization = scope.organization
    self.scope = scope
    list = OrganizationPagedList(
      name: "domains",
      isLoading: !scope.access.isDisjoint(with: [.readDomains, .manageDomains])
    ) { _, offset, includeClient in
      try await organization.getDomains(offset: offset, pageSize: pageSize, includeClient: includeClient)
    }
    list.onError = { [weak self] error in
      self?.error = error
    }
    changes = list.objectWillChange
      .sink { [weak self] in self?.objectWillChange.send() }
  }

  func start() {
    guard canReadDomains else { return }
    list.reload()
  }

  func retire() {
    list.retire()
  }

  func domainChanged() {
    Task {
      await list.revalidate()
    }
  }

  func domainDeleted(_ domain: OrganizationDomain) async {
    try? await list.mutate(domain, as: .removing) { .remove(domain) }
  }
}

#endif
