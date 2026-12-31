import Foundation

func storageBoundaryTests() throws {
  let initial = ["PULSO_BLE_V1": "map", "PULSO_HAPTICS_V1": "power", "PULSO_STICK_V1": ""]
  guard let store = LiveProfileStore(initial: initial) else { preconditionFailure() }
  let folder = URL(fileURLWithPath: FixturePath.livePrefix + store.token, isDirectory: true)
  let settings = folder.appendingPathComponent("settings")
  do {
    defer { store.close() }
    let before = try Data(contentsOf: settings)
    precondition(before == Data("map\npower\n\nEND".utf8))
    var updated = initial
    updated["PULSO_STICK_V1"] = "new"
    try store.publish(updated)
    let after = try Data(contentsOf: settings)
    precondition(after == Data("map\npower\nnew\nEND".utf8))
  }
  precondition(!FileManager.default.fileExists(atPath: folder.path))

  let temporary = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  defer { try? FileManager.default.removeItem(at: temporary) }
  try ExportFile.saveTrace("sample\n", to: temporary)
  let csv = try Data(contentsOf: temporary)
  precondition(csv == Data("sample\n".utf8))
  try ExportFile.saveReport(Data("{}".utf8), to: temporary)
  let report = try Data(contentsOf: temporary)
  precondition(report == Data("{}".utf8))
}
