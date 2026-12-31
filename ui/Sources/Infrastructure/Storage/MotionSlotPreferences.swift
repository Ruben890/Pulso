import Foundation

private struct MotionSlotPreferences: MotionSlotStore {
  let defaults: UserDefaults

  var disabledControllers: [String] {
    defaults.stringArray(forKey: PreferenceKey.disabledSlots) ?? []
  }

  func saveDisabled(_ keys: [String]) {
    defaults.set(keys, forKey: PreferenceKey.disabledSlots)
  }

  func owner(at index: Int) -> String? {
    defaults.string(forKey: PreferenceKey.slot(index))
  }

  func assign(_ owner: String?, at index: Int) {
    if self.owner(at: index) != owner {
      defaults.set(owner, forKey: PreferenceKey.slot(index))
    }
  }
}

extension MotionSlots {
  init(defaults: UserDefaults = .standard) {
    self.init(store: MotionSlotPreferences(defaults: defaults))
  }
}
