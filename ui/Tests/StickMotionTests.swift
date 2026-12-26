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
  profile.gameOutput = true
  profile.verticalSensitivity = 90
  precondition(profile.record(connection: 41) == "41,0,180,12,17,5,90;")
  let vertical = LabSample("1 0 0 -32768 0 0 5 0 0 0 0 0 8 0 0")!
  precondition(profile.velocity(vertical, enabled: true).y == -90)
  profile.verticalSensitivity = 721
  precondition(profile.record(connection: 41).isEmpty)
  profile.verticalSensitivity = 90
  profile.smoothOutput = true
  profile.consumeStick = true
  precondition(profile.record(connection: 41) == "41,0,180,12,113,5,90;")
  let restored = try JSONDecoder().decode(StickMotion.self, from: JSONEncoder().encode(profile))
  precondition(restored == profile)
}
