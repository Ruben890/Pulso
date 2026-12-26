import Foundation

func batteryHistoryTests() {
  let suite = UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  func record(_ level: Int, _ charging: Bool) {
    BatteryHistory.record(
      key: "pad", level: level, charging: charging, wired: true, defaults: defaults)
  }
  func history() -> [BatteryHistory.Entry] {
    BatteryHistory.load(defaults.data(forKey: BatteryHistory.storage("pad")) ?? Data())
  }
  record(-1, false)
  record(101, true)
  precondition(history().isEmpty)
  record(80, false)
  record(80, false)
  record(80, true)
  precondition(history().count == 2 && history().last?.charging == true)
  for value in 0...100 { record(value, false) }
  precondition(history().count == 64 && history().first?.level == 37)
  precondition(BatteryHistory.load(Data([1])).isEmpty)
  MotionPreset.aim.settings.save("first", game: "game", defaults: defaults)
  MotionPreset.aim.settings.save("second", game: "game", defaults: defaults)
  MotionRoute.remove("first", defaults: defaults)
  precondition(MotionRoute.load("first", game: "game", defaults: defaults) == MotionRoute())
  precondition(
    MotionRoute.load("second", game: "game", defaults: defaults) == MotionPreset.aim.settings)
}
