//
//  UpdateRequiredPresentationLoop.swift
//  Clerk
//

#if os(iOS) || os(macOS)

import ClerkKit
import Combine
import Foundation

@MainActor
final class UpdateRequiredPresentationLoop {
  private let update: @MainActor () -> Void
  private var observation: AnyCancellable?
  private var updateIsScheduled = false

  private(set) var isStarted = false

  init(update: @escaping @MainActor () -> Void) {
    self.update = update
  }

  func start(clerk: Clerk) {
    guard !isStarted else { return }
    isStarted = true
    observation = clerk.$appVersionSupportStatus.dropFirst().sink { [weak self] _ in
      self?.scheduleUpdate()
    }
    update()
  }

  func stop() {
    observation = nil
    isStarted = false
  }

  /// Window and scene notifications can arrive while the system is still changing
  /// windows, such as AppKit's beginSheet making the new sheet key, so they update
  /// once on the next main-queue turn instead of re-entering mid-change.
  func scheduleUpdate() {
    guard isStarted, !updateIsScheduled else { return }
    updateIsScheduled = true
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      updateIsScheduled = false
      if isStarted {
        update()
      }
    }
  }
}

#endif
