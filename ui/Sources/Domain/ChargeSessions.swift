struct ChargeSessions {
  private var notified = [String: String]()
  private var chargingDevices = Set<String>()

  mutating func retain(_ active: [String]) {
    let ids = Set(active)
    notified = notified.filter { ids.contains($0.key) }
    chargingDevices.formIntersection(ids)
  }

  mutating func shouldNotify(
    device: String, profile: String, threshold: ChargeReminder, level: Int,
    wired: Bool, charging: Bool
  ) -> Bool {
    guard (0...100).contains(level) else { return false }
    // A controller can leave the charging state on reaching full capacity.
    let completed = level == 100 && chargingDevices.contains(device)
    if charging {
      chargingDevices.insert(device)
    } else if !wired && !completed {
      chargingDevices.remove(device)
      notified.removeValue(forKey: device)
      return false
    }
    guard threshold != .disabled else {
      notified.removeValue(forKey: device)
      return false
    }
    let token = profile + "." + String(threshold.rawValue)
    guard threshold.reached(level), notified[device] != token else { return false }
    notified[device] = token
    return true
  }
}
