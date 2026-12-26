import Foundation

func transportTests() {
  var usb = Pad(
    id: "120", vid: 1118, pid: 2834, approved: 0, product: "Controller", serial: nil,
    leftYToRightXPermille: nil, protocol: .gamepad)
  usb.nativeHID = 1
  usb.hid = NativeCapabilities(buttons: 0, axes: 0, hat: 0, transport: "USB", batteryPercent: nil)
  precondition(usb.needsGameController)
  let wireless = Pad(
    id: "one", medium: .bluetooth, vid: 1118, pid: 2835, approved: 0,
    product: "Xbox Wireless Controller", serial: "one", leftYToRightXPermille: nil,
    protocol: .gamepad)
  precondition(usb.acceptsWirelessKey(wireless.key))
  precondition(!usb.acceptsWirelessKey("1118-2835-bt-../outside"))
  precondition(!usb.acceptsWirelessKey("1118-2836-bt-abcdef"))
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  defaults.set(wireless.key, forKey: usb.transportLinkKey)
  precondition(usb.linkedKey(in: defaults) == nil)
  var membership = ControllerMembership.load(from: defaults)
  membership.set(wireless, included: true, in: defaults)
  precondition(usb.linkedKey(in: defaults) == wireless.key)
  var selection = TransportSelection()
  let now = Date()
  precondition(
    selection.replacement(
      previous: wireless, devices: [], running: true, now: now, defaults: defaults) == nil)
  precondition(
    selection.replacement(
      previous: .empty, devices: [usb], running: false, now: now.addingTimeInterval(1),
      defaults: defaults) == usb)
  precondition(selection.resume)
  precondition(
    selection.replacement(
      previous: usb, devices: [wireless], running: false, now: now.addingTimeInterval(2),
      defaults: defaults) == wireless)
  precondition(!selection.resume)
  precondition(
    selection.replacement(
      previous: wireless, devices: [], running: true, now: now, defaults: defaults) == nil)
  precondition(
    selection.replacement(
      previous: .empty, devices: [usb], running: false, now: now.addingTimeInterval(31),
      defaults: defaults) == nil)
  membership.set(wireless, included: false, in: defaults)
  precondition(usb.linkedKey(in: defaults) == nil)
  precondition(NativeGamepad.axis(-1) == -32768 && NativeGamepad.axis(1) == 32767)
  precondition(NativeGamepad.trigger(1) == 1023 && NativeGamepad.axis(.nan) == 0)
  precondition(NativeGamepad.hat(up: true, down: false, left: false, right: true) == 1)
  precondition(!ChargeReminder.disabled.reached(100))
  precondition(ChargeReminder.preserve.reached(80) && !ChargeReminder.preserve.reached(79))
  precondition(ChargeReminder.full.reached(100) && !ChargeReminder.full.reached(nil))
  precondition(ChargeReminder.key(usb, profile: "A") != ChargeReminder.key(usb, profile: "B"))
}
