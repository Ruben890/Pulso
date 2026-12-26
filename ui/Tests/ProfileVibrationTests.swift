import Foundation

func profileVibrationTests() throws {
  let old = try JSONDecoder().decode(
    Settings.self,
    from: Data(#"{"buttons":[0,1,2,3,4,5,6,7,8,9],"percent":[12,15],"measured":false}"#.utf8))
  precondition(old.motorPower == 100)
  var settings = old
  settings.vibrationStrength = 45
  settings.vibrationEnabled = false
  for preset in VibrationPreset.allCases {
    precondition(preset.pattern.valid)
    precondition(preset.pattern.levels(old, capabilities: 2) == [0, 0, 0, 0])
    precondition(preset.pattern.levels(settings, capabilities: 3) == [0, 0, 0, 0])
  }
  settings.vibrationPattern = VibrationPreset.double.pattern
  precondition(settings.vibrationPattern?.elapsed == 700)
  let legacy = try JSONDecoder().decode(
    VibrationPattern.self,
    from: Data(#"{"low":35,"high":30,"left":100,"right":10,"duration":300,"repeats":2}"#.utf8))
  precondition(legacy == VibrationPreset.double.pattern)
  precondition(legacy.levels(old, capabilities: 3) == [35, 30, 0, 0])
  precondition(!VibrationPattern(repeats: 4).valid)
  var book = ProfileBook()
  book.add("Standard", settings: old)
  book.add("Quiet", settings: settings)
  let data = try JSONEncoder().encode(ProfileDocument(settings: settings, book: book))
  let restored = try JSONDecoder().decode(ProfileDocument.self, from: data)
  precondition(
    restored.settings.motorPower == 0 && restored.book.entries["Standard"]?.motorPower == 100)
  precondition(restored.settings.vibrationPattern == VibrationPreset.double.pattern)
  var copy = restored.settings
  copy.vibrationEnabled = true
  precondition(copy.motorLevel(80) == 36 && copy.motorLevel(0) == 0)
  copy.vibrationStrength = 101
  precondition((try? copy.validate()) == nil)
}
