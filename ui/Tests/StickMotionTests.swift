import Foundation

func stickMotionTests() throws {
  let input = LabSample("1 0 0 100 -32768 0 5 0 0 0 0 0 8 0 0")!
  var profile = StickMotion()
  precondition(profile.velocity(input, enabled: false) == .zero)
  profile.activation = 7
  precondition(profile.velocity(input, enabled: true) == .zero)
  profile.activation = 5
  precondition(profile.velocity(input, enabled: true).x == -180)
  profile.invertX = true
  precondition(profile.velocity(input, enabled: true).x == 180)
  profile.stick = .left
  precondition(profile.velocity(input, enabled: true) == .zero)
  let restored = try JSONDecoder().decode(StickMotion.self, from: JSONEncoder().encode(profile))
  precondition(restored == profile)
}
