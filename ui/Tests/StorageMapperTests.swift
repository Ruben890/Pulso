import Foundation

private func roundTrip<T: Codable>(_ type: T.Type, _ fixture: String) throws -> T {
  let input = Data(fixture.utf8)
  let model = try JSONDecoder().decode(type, from: input)
  func canonical(_ data: Data) throws -> Data {
    try JSONSerialization.data(
      withJSONObject: JSONSerialization.jsonObject(with: data), options: [.sortedKeys])
  }

  let expected = try canonical(input)
  let output = try canonical(JSONEncoder().encode(model))
  precondition(expected == output)
  return model
}

func storageMapperTests() throws {
  let shortcut = try roundTrip(ShortcutRule.self, LegacyStorage.shortcut)
  precondition(shortcut.valid && shortcut.trigger == .sequence && shortcut.action == .nextProfile)
  let route = try roundTrip(MotionRoute.self, LegacyStorage.route)
  precondition(route.valid && route.gate == UInt64.max && route.source == .hybrid)
  let settings = try roundTrip(Settings.self, LegacyStorage.settings)
  try settings.validate()
  precondition(settings.vibrationPattern?.high == 30 && settings.vibrationEnabled == nil)
}
