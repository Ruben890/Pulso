import Foundation

@MainActor final class LabShortcuts {
  var perform: (ShortcutAction) -> Void = { _ in }
  private var engine = ShortcutEngine()
  private var generation = UUID()
  private var held = 0
  private var timer: Task<Void, Never>?
  private var rules = [ShortcutRule]()

  func configure(_ rules: [ShortcutRule]) {
    self.rules = rules
    reset()
  }

  func reset() {
    generation = UUID()
    timer?.cancel()
    timer = nil
    held = 0
    engine = ShortcutEngine(rules)
  }

  func read(_ buttons: Int) {
    guard !rules.isEmpty else { return }
    evaluate(buttons)
    guard held != buttons else { return }
    held = buttons
    timer?.cancel()
    guard held != 0, rules.contains(where: { $0.trigger == .hold }) else { return }
    timer = Task { [weak self] in
      for _ in 0..<155 {
        do { try await Task.sleep(for: .milliseconds(20)) } catch { return }
        guard let self, !Task.isCancelled else { return }
        self.evaluate(self.held)
      }
    }
  }

  private func evaluate(_ buttons: Int) {
    let now = Int(DispatchTime.now().uptimeNanoseconds / 1_000_000)
    let actions = engine.sample(buttons, milliseconds: now)
    guard !actions.isEmpty else { return }
    let token = generation
    Task { [weak self] in
      for action in actions {
        guard let self, self.generation == token else { return }
        self.perform(action)
      }
    }
  }
}

extension Hub {
  func configureShortcuts() {
    lab.shortcuts.configure(ShortcutStore(pad: pad, profile: profiles.activeName).load())
  }

  func performShortcut(_ action: ShortcutAction) {
    guard active, lab.active, !saving, !invalid else { return }
    switch action {
    case .recenter: lab.recenter()
    case .vibration:
      var updated = settings
      updated.vibrationEnabled = updated.vibrationEnabled == false
      save(updated, profiles: profiles)
    case .nextProfile, .previousProfile:
      let names = profiles.names
      guard names.count > 1, let active = profiles.activeName,
        let index = names.firstIndex(of: active)
      else { return }
      let offset = action == .nextProfile ? 1 : names.count - 1
      activateProfile(names[(index + offset) % names.count])
    }
    lab.message = localized(action.rawValue)
  }
}
