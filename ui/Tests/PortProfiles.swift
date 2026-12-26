import Foundation

func portProfileTests() throws {
  func usb(_ id: String) -> Pad {
    Pad(
      id: id, vid: 8406, pid: 8204, approved: 1, product: "PowerA", serial: nil,
      leftYToRightXPermille: nil, protocol: .gip)
  }

  let first = usb("123")
  let second = usb("456")
  precondition(
    first.editable && first.key == "8406-8204-port-123" && first.registrationKey == "8406-8204-123")
  precondition(!usb("../").editable && first.key != second.key)
  let manager = FileManager.default
  let root = manager.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(
    UUID().uuidString)
  try manager.createDirectory(at: root, withIntermediateDirectories: true)
  defer { try? manager.removeItem(at: root) }
  var settings = Settings()
  settings.vibrationStrength = 37
  var book = ProfileBook()
  book.add("Copia 1", settings: settings)
  let data = try JSONEncoder().encode(ProfileDocument(settings: settings, book: book))
  for key in [first.key, second.key, "1-2-port-123"] {
    try data.write(to: root.appendingPathComponent(key + ".json"))
  }
  try manager.createSymbolicLink(
    at: root.appendingPathComponent("8406-8204-port-789.json"),
    withDestinationURL: root.appendingPathComponent(first.key + ".json"))
  let options = ProfileRecovery.candidates(for: second, root: root)
  precondition(options.count == 1 && options[0].settings.motorPower == 37)
  let copy = options[0].copy(into: book)
  precondition(copy.entries.count == 2 && book.entries.count == 1)
}
