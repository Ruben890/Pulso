import Foundation

extension Pad {
  var artworkPrefix: String {
    if vid <= 0 { return legacyArtworkPrefix }
    return "art.controller." + registrationKey + "."
  }

  private var legacyArtworkPrefix: String { "art.\(vid).\(pid)." }

  func recoverArtworkIfUnique(
    membership: ControllerMembership, in defaults: UserDefaults = .standard
  ) {
    let flag = "art.recoveredUnassigned.v1"
    guard !defaults.bool(forKey: flag), membership.contains(self), !membership.sharesModel(self),
      !defaults.bool(forKey: legacyArtworkPrefix + "custom"),
      defaults.object(forKey: artworkPrefix + "custom") == nil,
      let previous = UnassignedArtwork(for: self, in: defaults)
    else { return }
    defaults.set(previous.shell, forKey: artworkPrefix + "shell")
    defaults.set(previous.grip, forKey: artworkPrefix + "grip")
    defaults.set(previous.model.rawValue, forKey: artworkPrefix + "icon")
    defaults.set(previous.theme, forKey: artworkPrefix + "theme")
    defaults.set(true, forKey: artworkPrefix + "custom")
    defaults.set(true, forKey: flag)
  }

  func migrateArtwork(in defaults: UserDefaults = .standard) {
    guard vid > 0, !isOffline, !id.isEmpty else { return }
    let fields = ["icon", "shell", "grip", "custom", "theme"]
    guard fields.allSatisfy({ defaults.object(forKey: artworkPrefix + $0) == nil }) else { return }
    for field in fields {
      if let value = defaults.object(forKey: legacyArtworkPrefix + field) {
        defaults.set(value, forKey: artworkPrefix + field)
      }
    }
  }
}

struct UnassignedArtwork {
  let model: Glyph
  let shell: Int
  let grip: Int
  let theme: Data

  init?(for pad: Pad, in defaults: UserDefaults = .standard) {
    let source = Pad.empty.artworkPrefix
    guard pad.vid > 0, !pad.isOffline, defaults.bool(forKey: source + "custom"),
      let name = defaults.string(forKey: source + "icon"), let glyph = Glyph(rawValue: name),
      glyph == pad.defaultGlyph,
      let body = defaults.object(forKey: source + "shell") as? Int,
      let handles = defaults.object(forKey: source + "grip") as? Int,
      (0...0xffffff).contains(body), (0...0xffffff).contains(handles)
    else { return nil }
    model = glyph
    shell = body
    grip = handles
    theme = defaults.data(forKey: source + "theme") ?? Data()
  }
}
