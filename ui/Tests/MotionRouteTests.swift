import Foundation

func motionRouteTests() {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  for preset in MotionPreset.allCases {
    var route = preset.settings
    route.trigger = 1 << 63
    route.save("first", game: "", defaults: defaults)
    precondition(MotionRoute.load("first", game: "Game", defaults: defaults) == route)
    precondition(MotionRoute.load("second", game: "Game", defaults: defaults) == MotionRoute())
  }
  let sports = MotionPreset.sports.settings
  sports.save("first", game: "Game", defaults: defaults)
  precondition(MotionRoute.load("first", game: "Game", defaults: defaults) == sports)
  precondition(MotionRoute.load("first", game: "Other", defaults: defaults) != sports)
  var invalid = MotionRoute()
  invalid.gain = [901]
  invalid.save("first", game: "Game", defaults: defaults)
  precondition(MotionRoute.load("first", game: "Game", defaults: defaults) == MotionRoute())
}
