import Foundation

func controllerArtworkTests() throws {
  let suite = UUID().uuidString
  let store = UserDefaults(suiteName: suite)!
  defer { store.removePersistentDomain(forName: suite) }
  let pad = Pad(
    id: "bt-1", medium: .bluetooth, vid: 1118, pid: 2835, approved: 0,
    product: "Xbox Wireless Controller", serial: "one", leftYToRightXPermille: nil,
    protocol: .gamepad)
  let other = Pad(
    id: "bt-2", medium: .bluetooth, vid: 1118, pid: 2835, approved: 0, product: pad.product,
    serial: "two", leftYToRightXPermille: nil, protocol: .gamepad)
  store.set(123, forKey: "art.1118.2835.shell")
  pad.migrateArtwork(in: store)
  other.migrateArtwork(in: store)
  precondition(pad.artworkPrefix != other.artworkPrefix)
  store.set(true, forKey: "art.0.0.custom")
  store.set(Glyph.series.rawValue, forKey: "art.0.0.icon")
  store.set(0x25282c, forKey: "art.0.0.shell")
  store.set(0x25282c, forKey: "art.0.0.grip")
  let previous = UnassignedArtwork(for: pad, in: store)
  precondition(previous?.shell == 0x25282c)
  var membership = ControllerMembership.load(from: store)
  membership.set(pad, included: true, in: store)
  other.recoverArtworkIfUnique(membership: membership, in: store)
  pad.recoverArtworkIfUnique(membership: membership, in: store)
  pad.migrateArtwork(in: store)
  let reopened = UserDefaults(suiteName: suite)!
  precondition(reopened.integer(forKey: pad.artworkPrefix + "shell") == 0x25282c)
  precondition(reopened.integer(forKey: other.artworkPrefix + "shell") == 123)
}
