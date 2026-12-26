import Foundation

func membershipTests() {
  let sample = Data(
    #"{"id":"unit","vid":8406,"pid":8204,"approved":1,"manufacturer":"PowerA","product":"Xbox Series X EnWired Controller Camo Metallic Blue","protocol":"GIP"}"#
      .utf8)
  let physical = try! JSONDecoder().decode(Pad.self, from: sample)
  precondition(physical.brand == "PowerA" && physical.detectedTitle == physical.product)
  precondition(ControllerDesign(version: 1, name: physical.product, model: .series).valid)
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  var membership = ControllerMembership.load(from: defaults)
  let pad = Pad(
    id: "test", vid: 8406, pid: 8204, approved: 1, product: "PowerA", serial: "test",
    leftYToRightXPermille: nil, protocol: .gip)
  precondition(!membership.contains(pad) && Pad.empty.profile == nil)
  membership.set(pad, included: true, in: defaults)
  precondition(ControllerMembership.load(from: defaults).contains(pad))
  membership.set(pad, included: false, in: defaults)
  precondition(!ControllerMembership.load(from: defaults).contains(pad))
}
