import Foundation

func profileVibrationTests() throws {
  let old = try JSONDecoder().decode(
    Settings.self,
    from: Data(#"{"buttons":[0,1,2,3,4,5,6,7,8,9],"percent":[12,15],"measured":false}"#.utf8))
  precondition(old.motorPower == 100)
  var settings = old
  settings.vibrationStrength = 45
  settings.vibrationEnabled = false
  var book = ProfileBook()
  book.add("Standard", settings: old)
  book.add("Quiet", settings: settings)
  let data = try JSONEncoder().encode(ProfileDocument(settings: settings, book: book))
  let restored = try JSONDecoder().decode(ProfileDocument.self, from: data)
  precondition(
    restored.settings.motorPower == 0 && restored.book.entries["Standard"]?.motorPower == 100)
  var copy = restored.settings
  copy.vibrationEnabled = true
  precondition(copy.motorLevel(80) == 36 && copy.motorLevel(0) == 0)
  copy.vibrationStrength = 101
  precondition((try? copy.validate()) == nil)
}
