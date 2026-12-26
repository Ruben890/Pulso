import Foundation

func bluetoothGameMapTests() throws {
  var profile = Settings()
  let unchanged = try BluetoothGameMap.mapping(for: [profile])
  precondition(unchanged == nil)
  profile.assign(0, to: 1)
  profile.assign(1, to: 4)
  let map = try BluetoothGameMap.mapping(for: [profile, profile])
  precondition(map?.contains(",b:b0,leftshoulder:b1,") == true)
  precondition(map?.contains(",a:b9,") == true)
  precondition(map?.contains("lefttrigger:a4,") == true)
  do {
    _ = try BluetoothGameMap.mapping(for: [profile, Settings()])
    preconditionFailure()
  } catch BluetoothGameMap.Failure.conflictingProfiles {}
  profile.buttons[0] = 42
  do {
    _ = try BluetoothGameMap.mapping(for: [profile])
    preconditionFailure()
  } catch BluetoothGameMap.Failure.invalidButtons {}
}
