import Foundation

func inventoryTests() {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  let first = Pad(
    id: "one", medium: .bluetooth, vid: 1118, pid: 2835, approved: 0,
    product: "Xbox Wireless Controller", serial: "0123456789ABCD", leftYToRightXPermille: nil,
    protocol: .gamepad)
  let second = Pad(
    id: "two", medium: .bluetooth, vid: 1118, pid: 2835, approved: 0, product: first.product,
    serial: "0123456789ABCE", leftYToRightXPermille: nil, protocol: .gamepad)
  var wired = Pad(
    id: "port", transportSerial: "3031323334353637383941424344", vid: 1118, pid: 2834, approved: 0,
    product: "Controller", nativeHID: 1, serial: nil, leftYToRightXPermille: nil, protocol: .gamepad
  )
  var registered = ControllerMembership.load(from: defaults)
  registered.set(first, included: true, in: defaults)
  registered.set(second, included: true, in: defaults)
  precondition(wired.linkedKey(in: defaults) == first.registrationKey)
  let peer = Pad(
    id: "paired-one", medium: .bluetooth, vid: 1118, pid: 2835, approved: 0, product: first.product,
    serial: nil, leftYToRightXPermille: nil, protocol: .paired)
  let other = Pad(
    id: "paired-two", offline: 1, medium: .bluetooth, vid: 1118, pid: 2835, approved: 0,
    product: first.product, serial: nil, leftYToRightXPermille: nil, protocol: .paired)
  let initial = ControllerInventory(scanned: [first], paired: [peer, other], defaults: defaults)
  precondition(initial.connected == [first] && initial.offline == [other])
  var stale = peer
  stale.offline = 1
  for batch in [[first, wired], [wired, first], [wired], [first, first]] {
    let value = ControllerInventory(
      scanned: batch, paired: [stale, other, other], defaults: defaults)
    precondition(value.connected.count == 1 && value.offline == [other])
  }
  let both = ControllerInventory(scanned: [first, second, wired], defaults: defaults)
  precondition(both.connected == [second, wired])
  wired.transportSerial = "3031323334353637383941424345"
  precondition(wired.linkedKey(in: defaults) == second.registrationKey)
  precondition(
    ControllerInventory(scanned: [], paired: [stale, other], defaults: defaults).offline.count == 2)
}
