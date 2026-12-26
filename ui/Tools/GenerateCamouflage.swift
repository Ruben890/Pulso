import Foundation

@main struct GenerateCamouflage {
  static func main() throws {
    var field = [Int16]()
    field.reserveCapacity(Camouflage.width * Camouflage.height)
    for y in 0..<Camouflage.height {
      for x in 0..<Camouflage.width {
        field.append(
          Int16(
            Camouflage.weight(
              Double(x) * 400 / Double(Camouflage.width), Double(y) * 400 / Double(Camouflage.width)
            )))
      }
    }
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])
    try field.withUnsafeBytes {
      try Data($0).write(to: folder.appendingPathComponent(Camouflage.filename), options: .atomic)
    }
  }
}
