import ServiceManagement
import SwiftUI

@MainActor final class LoginItem: ObservableObject {
  private let service = SMAppService.mainApp
  private let initialized = "loginItemConfigured"
  @Published private(set) var status = SMAppService.mainApp.status
  @Published private(set) var failure: String?

  func configureOnce() {
    let defaults = UserDefaults.standard
    guard !defaults.bool(forKey: initialized) else { return }
    defaults.set(true, forKey: initialized)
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
      localized("Iniciar Pulso al iniciar sesión"),
      isOn: Binding(
        get: { item.status == .enabled }, set: { item.setEnabled($0) }
      )
    ).disabled(item.status == .requiresApproval)
      .onAppear { item.refresh() }
      .onReceive(
        NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
      ) { _ in item.refresh() }
    if item.status == .requiresApproval || item.status == .notFound || item.failure != nil {
      Text(item.failure ?? localized("Revisa el permiso de Pulso en Ítems de inicio de macOS."))
        .foregroundStyle(.secondary)
      Button(localized("Abrir ítems de inicio")) { SMAppService.openSystemSettingsLoginItems() }
    }
  }
}
