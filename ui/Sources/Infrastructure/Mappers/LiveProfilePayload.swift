struct LiveProfilePayload {
  let map: String
  let power: String
  let stick: String

  init?(environment: [String: String]) {
    guard let map = environment[DriverEnvironment.ble],
      let power = environment[DriverEnvironment.haptics], !power.isEmpty,
      let stick = environment[DriverEnvironment.stick]
    else { return nil }
    self.map = map
    self.power = power
    self.stick = stick
  }

  var encoded: String {
    [map, power, stick, LiveProfile.terminator].joined(separator: LiveProfile.separator)
  }
}
