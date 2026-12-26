import Foundation

func universalTransportTests() {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  var membership = ControllerMembership.load(from: defaults)
  func controller(
    _ id: String, _ product: Int, vendor: Int = 1234, serial: String = "serial-A",
    cable: Bool = false
  ) -> Pad {
    Pad(
      id: id, transportSerial: cable ? serial : nil, medium: cable ? .usb : .bluetooth,
      vid: vendor, pid: product, approved: 0, product: "Gamepad", nativeHID: 1,
      serial: cable ? nil : serial, leftYToRightXPermille: nil, protocol: .gamepad)
  }

  let usb = controller("1", 20, cable: true)
  let radio = controller("2", 30)
  membership.set(radio, included: true, in: defaults)
  precondition(usb.linkedKey(in: defaults) == radio.key)
  precondition(controller("3", 20, vendor: 1235, cable: true).linkedKey(in: defaults) == nil)
  let other = controller("4", 30, serial: "serial-B")
  membership.set(other, included: true, in: defaults)
  let live = ControllerInventory(scanned: [radio, usb, other], defaults: defaults)
  precondition(live.connected == [usb, other])
  var session = TransportSelection()
  precondition(
    session.replacement(previous: usb, devices: [other, radio], running: true, defaults: defaults)
      == radio)
  precondition(session.resume)
  let collision = ControllerInventory(
    scanned: [usb, controller("5", 20, cable: true)], defaults: defaults)
  precondition(
    collision.connected.count == 2
      && collision.connected.allSatisfy { $0.linkedKey(in: defaults) == nil })
  membership.set(controller("6", 40), included: true, in: defaults)
  precondition(usb.linkedKey(in: defaults) == nil)
  defaults.set(radio.key, forKey: usb.transportLinkKey)
  precondition(usb.linkedKey(in: defaults) == radio.key)
  defaults.set("", forKey: usb.transportLinkKey)
  precondition(usb.linkedKey(in: defaults) == nil)
  membership.set(controller("7", 50, serial: "00000000"), included: true, in: defaults)
  precondition(controller("8", 50, serial: "00000000", cable: true).linkedKey(in: defaults) == nil)
}
