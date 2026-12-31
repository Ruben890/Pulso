import ServiceManagement
import SwiftUI

@MainActor final class LoginItem: ObservableObject {
  private let service = SMAppService.mainApp
  @Published private(set) var status = SMAppService.mainApp.status
  @Published private(set) var failure: String?

  func configureOnce() {
    guard AppPreferences.standard.beginLoginSetup() else { return }
    if status == .notRegistered || status == .notFound { setEnabled(true) }
  }

  func refresh() {
    status = service.status
    if status == .enabled { failure = nil }
  }

  func setEnabled(_ enabled: Bool) {
    failure = nil
    do {
      if enabled { try service.register() } else { try service.unregister() }
    } catch {
      failure = error.localizedDescription
    }
    refresh()
  }
}

struct LoginSettings: View {
  @ObservedObject var item: LoginItem

  var body: some View {
    Toggle(
      localized(PreferencesMessage.launchPulsoAtLogin),
      isOn: Binding(
        get: { item.status == .enabled }, set: { item.setEnabled($0) }
      )
    ).disabled(item.status == .requiresApproval)
      .onAppear { item.refresh() }
      .onReceive(
        NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
      ) { _ in item.refresh() }
    if item.status == .requiresApproval || item.status == .notFound || item.failure != nil {
      Text(item.failure ?? localized(PreferencesMessage.checkPulsoSPermissionInMacosLogin))
        .foregroundStyle(.secondary)
      Button(localized(PreferencesMessage.openLoginItems)) {
        SMAppService.openSystemSettingsLoginItems()
      }
    }
  }
}
