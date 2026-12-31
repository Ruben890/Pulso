import Foundation

extension NintendoMotion {
  static func key(_ registration: String, game: String) -> String {
    PreferenceKey.nintendoMotion + Data(registration.utf8).base64EncodedString() + "."
      + Data(game.utf8).base64EncodedString()
  }

  static func load(_ registration: String, game: String, defaults: UserDefaults = .standard) -> Self
  {
    guard
      let data = defaults.data(forKey: key(registration, game: game))
        ?? defaults.data(forKey: key(registration, game: "")),
      data.count <= 2048, let value = try? JSONDecoder().decode(Self.self, from: data),
      value.sensitivity.count == 3, value.inverted.count == 3,
      value.sensitivity.allSatisfy({ (0...300).contains($0) }),
      (0...95).contains(value.smoothing)
    else { return Self() }
    return value
  }

  func save(_ registration: String, game: String, defaults: UserDefaults = .standard) {
    if let data = try? JSONEncoder().encode(self) {
      defaults.set(data, forKey: Self.key(registration, game: game))
    }
  }

  func row(_ id: UInt64) -> String {
    let gain = sensitivity.indices.map { String(inverted[$0] ? -sensitivity[$0] : sensitivity[$0]) }
      .joined(separator: ",")
    return StorageContract.nintendoRow(id, gain, smoothing, buttons, left)
  }

  static func registration(_ pad: Pad, pads: [Pad], paired: Bool) -> String {
    if paired, NintendoDevice(pad)?.joyCon == true, JoyConGrouping.available(pads) {
      return StorageContract.pairPrefix
        + pads.filter { NintendoDevice($0)?.joyCon == true }.map(\.sharedKey).sorted().joined(
          separator: "|")
    }
    return pad.sharedKey
  }

  static func options(_ pads: [Pad], game: String, paired: Bool, defaults: UserDefaults = .standard)
    -> [String: String]
  {
    var result = JoyConGrouping.options(pads, paired: paired)
    var rows = [UInt64: String]()
    for pad in pads {
      guard let model = NintendoDevice(pad) else { continue }
      let registration = registration(pad, pads: pads, paired: paired)
      let profile = load(registration, game: game, defaults: defaults)
      guard profile != Self() else { continue }
      if model.joyCon && paired && JoyConGrouping.available(pads) {
        rows[0] = profile.row(0)
      } else if let token = pad.isBluetooth ? pad.connection : pad.hapticRegistry,
        let id = UInt64(token), id > 0
      {
        rows[id] = profile.row(id)
      }
    }
    if !rows.isEmpty && rows.count <= 16 {
      result[DriverEnvironment.imu] = rows.sorted { $0.key < $1.key }.map(\.value).joined()
    }
    return result
  }
}
