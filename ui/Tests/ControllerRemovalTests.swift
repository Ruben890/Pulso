import Foundation

func controllerRemovalTests() throws {
  let manager = FileManager.default
  let root = manager.temporaryDirectory.resolvingSymlinksInPath().appendingPathComponent(
    UUID().uuidString)
  defer { try? manager.removeItem(at: root) }
  let pad = Pad(
    id: "demo", vid: 1, pid: 2, approved: 1, product: "Demo", serial: "test",
    leftYToRightXPermille: nil, protocol: .gip)
  var files = [URL]()
  for folder in [root, root.appendingPathComponent("Drafts"), root.appendingPathComponent("Local")]
  {
    try manager.createDirectory(at: folder, withIntermediateDirectories: true)
    let file = folder.appendingPathComponent(pad.key + ".json")
    try Data().write(to: file)
    files.append(file)
  }
  let other = root.appendingPathComponent("1-2-00.json")
  try Data().write(to: other)
  try ControllerRemoval(device: pad, folder: root).removeFiles { try manager.removeItem(at: $0) }
  precondition(files.allSatisfy { !manager.fileExists(atPath: $0.path) })
  precondition(manager.fileExists(atPath: other.path))
}
