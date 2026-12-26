import Foundation

func profileTests() throws {
  var extended = Settings()
  let observed = (1 << 10) | (1 << 63)
  precondition(Settings.observedExtraButtons(observed) == [10, 63])
  extended.swapExtraButtons(10, 12, observed: observed)
  precondition(extended.extraButtons == nil)
  extended.swapExtraButtons(10, 63, observed: observed)
  precondition(extended.extraButtons?.first == 63 && extended.extraButtons?.last == 10)
  extended.swapExtraButtons(63, 10, observed: observed)
  precondition(extended.extraButtons == nil)
  extended.extraButtons = Array((10..<64).reversed())
  try extended.validate()
  extended.extraButtons = Array(repeating: 10, count: 54)
  do {
    try extended.validate()
    assertionFailure("Repeated targets")
  } catch CocoaError.fileReadCorruptFile {}

  let data = try Data(contentsOf: URL(fileURLWithPath: "shared/fixtures/preferences.json"))
  var profile = try JSONDecoder().decode(Settings.self, from: data)
  profile.assign(0, to: 0)
  precondition(profile.buttons == Array(0..<10) && profile.travel?[4] == 85)
}

func namedProfileTests() throws {
  let legacy = try Data(contentsOf: URL(fileURLWithPath: "shared/fixtures/preferences.json"))
  let doc = try JSONDecoder().decode(ProfileDocument.self, from: legacy)
  var book = doc.book
  precondition(book.entries.isEmpty)
  book.add("  Carrera ", settings: doc.settings)
  precondition(book.activeName == "Carrera" && !book.canAdd("carrera"))
  var edited = doc.settings
  edited.assign(1, to: 3)
  let bytes = try JSONEncoder().encode(ProfileDocument(settings: edited, book: book))
  let restored = try JSONDecoder().decode(ProfileDocument.self, from: bytes)
  let driver = try JSONDecoder().decode(Settings.self, from: bytes)
  precondition(restored.book.entries["Carrera"] == edited && driver == edited)
  book.add("Otro", settings: edited)
  book.remove("Carrera")
  precondition(book.activeName == "Otro" && book.names == ["Otro"])
  book.remove("Otro")
  let remaining = ProfileDocument(settings: edited, book: book)
  let saved = try JSONDecoder().decode(ProfileDocument.self, from: JSONEncoder().encode(remaining))
  precondition(
    saved.book.names == ["Otro"] && saved.settings == edited && saved.book.activeName == "Otro")
}
