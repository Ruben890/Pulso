import Foundation

extension Pad {
  var artworkPrefix: String {
    if vid <= 0 { return legacyArtworkPrefix }
    return PreferenceKey.controllerArtwork + sharedKey + "."
  }

  private var legacyArtworkPrefix: String { StorageContract.artworkPrefix(vid, pid) }

  func recoverArtworkIfUnique(
    membership: ControllerMembership, in defaults: UserDefaults = .standard
  ) {
    let flag = PreferenceKey.recoveredArtwork
    guard !defaults.bool(forKey: flag), membership.contains(self), !membership.sharesModel(self),
      !defaults.bool(forKey: legacyArtworkPrefix + ArtworkField.custom.rawValue),
      defaults.object(forKey: artworkPrefix + ArtworkField.custom.rawValue) == nil,
      let previous = UnassignedArtwork(for: self, in: defaults)
    else { return }
    defaults.set(previous.shell, forKey: artworkPrefix + ArtworkField.shell.rawValue)
    defaults.set(previous.grip, forKey: artworkPrefix + ArtworkField.grip.rawValue)
    defaults.set(previous.model.rawValue, forKey: artworkPrefix + ArtworkField.icon.rawValue)
    defaults.set(previous.theme, forKey: artworkPrefix + ArtworkField.theme.rawValue)
    defaults.set(true, forKey: artworkPrefix + ArtworkField.custom.rawValue)
    defaults.set(true, forKey: flag)
  }

  func migrateArtwork(in defaults: UserDefaults = .standard) {
    guard vid > 0, !isOffline, !id.isEmpty else { return }
    let fields = ArtworkField.allCases.map(\.rawValue)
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
    guard pad.vid > 0, !pad.isOffline, defaults.bool(forKey: source + ArtworkField.custom.rawValue),
      let name = defaults.string(forKey: source + ArtworkField.icon.rawValue),
      let glyph = Glyph(rawValue: name),
      glyph == pad.defaultGlyph,
      let body = defaults.object(forKey: source + ArtworkField.shell.rawValue) as? Int,
      let handles = defaults.object(forKey: source + ArtworkField.grip.rawValue) as? Int,
      (0...0xffffff).contains(body), (0...0xffffff).contains(handles)
    else { return nil }
    model = glyph
    shell = body
    grip = handles
    theme = defaults.data(forKey: source + ArtworkField.theme.rawValue) ?? Data()
  }
}
