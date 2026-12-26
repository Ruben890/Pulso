struct ControllerPowerReadings {
  private var direct = [String: Int]()
  private var renewed = Set<String>()
  private var system = [String: Int]()

  var levels: [String: Int] {
    system.merging(direct) { _, fresh in fresh }
  }

  mutating func record(_ value: Int, for id: String) {
    direct[id] = value
    renewed.insert(id)
  }

  mutating func refresh(_ snapshot: [String: Int]) {
    // Keep the previous BLE response while its replacement is in flight for one cycle.
    direct = direct.filter { renewed.contains($0.key) }
    renewed.removeAll()
    system = snapshot
  }
}
