import Foundation

func nintendoMotionTests() {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  func unit(_ id: String, _ product: Int) -> Pad {
    Pad(
      id: id, connection: id, medium: .bluetooth, vid: 0x057e, pid: product, approved: 0,
      product: "Joy-Con", nativeHID: 1, serial: id, leftYToRightXPermille: nil, protocol: .gamepad)
  }
  let left = unit("41", 0x2006)
  let right = unit("42", 0x2007)
  precondition(left.defaultGlyph == .joyLeft && right.defaultGlyph == .joyRight)
  precondition(unit("44", 0x2067).defaultGlyph == .joy2Left)
  precondition(unit("45", 0x2066).defaultGlyph == .joy2Right)
  var profile = NintendoMotion()
  profile.sensitivity = [200, 100, 50]
  profile.inverted[1] = true
  profile.buttons = 3
  profile.smoothing = 50
  profile.save(left.sharedKey, game: "", defaults: defaults)
  func rows(_ pads: [Pad], _ game: String, _ paired: Bool) -> String? {
    NintendoMotion.options(pads, game: game, paired: paired, defaults: defaults)[
      NintendoMotion.environment]
  }
  precondition(rows([left, right], "test", false) == "41,200,-100,50,50,3,0;")
  precondition(rows([left, right], "test", true) == nil)
  precondition(rows([right], "test", false) == nil)
  let combined = NintendoMotion.registration(left, pads: [right, left], paired: true)
  profile.left = true
  profile.save(combined, game: "test", defaults: defaults)
  precondition(rows([left, right], "test", true) == "0,200,-100,50,50,3,1;")
  precondition(rows([left, right], "other", true) == nil)
  profile.sensitivity = [999]
  profile.save(left.sharedKey, game: "test", defaults: defaults)
  precondition(rows([left], "test", false) == nil)
  precondition(NintendoDevice(unit("43", 0x2069)) == nil)
}
