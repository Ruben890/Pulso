struct ControllerMembership {
  private(set) var keys: Set<String>

  func wirelessKeys(for pad: Pad) -> [String] {
    keys.filter(pad.allowsManualLink).sorted()
  }

  func contains(_ device: Pad) -> Bool {
    keys.contains(device.registrationKey)
  }

  func sharesModel(_ device: Pad) -> Bool {
    let prefix = device.modelPrefix
    return keys.contains { $0 != device.registrationKey && $0.hasPrefix(prefix) }
  }

  func canDelete(_ device: Pad) -> Bool {
    contains(device) && (!(device.serial ?? "").isEmpty || !sharesModel(device))
  }

  mutating func update(_ device: Pad, included: Bool) {
    if included { keys.insert(device.registrationKey) } else { keys.remove(device.registrationKey) }
  }
}
