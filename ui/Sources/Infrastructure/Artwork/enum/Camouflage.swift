import Foundation

enum Camouflage {
  static let width = 768
  static let height = 512
  static let filename = "Camouflage.bin"

  static let weights: [Int16]? = {
    guard let url = Bundle.main.url(forResource: filename, withExtension: nil),
      let data = try? Data(contentsOf: url), data.count == width * height * 2
    else { return nil }
    return data.withUnsafeBytes { Array($0.bindMemory(to: Int16.self)) }
  }()

  static func weight(_ x: Double, _ y: Double) -> Int {
    // Warp two independent fields so islands wrap around the grips without repeating stripes.
    let u = x + 6 * sin(y * 0.13 + x * 0.05) + 4 * cos(y * 0.18 - x * 0.08)
    let v = y + 7 * cos(x * 0.115) + 3 * sin(y * 0.21 + x * 0.14)
    let shadow =
      sin(u * 0.08 + v * 0.115) + cos(u * 0.052 - v * 0.14) + 0.5 * sin(u * 0.17 + v * 0.03)
    let light =
      cos(u * 0.095 + v * 0.09) + sin(v * 0.166 - u * 0.039) + 0.45 * cos(u * 0.17 - v * 0.11)
    func edge(_ value: Double) -> Double {
      let t = max(0, min(1, 0.5 + value * 5))
      return t * t * (3 - 2 * t)
    }
    let dark = edge(shadow - 0.42)
    let bright = edge(light - 1.04)
    return Int(224 * bright - (1 - bright) * (153 * dark + 37 * edge(shadow + 0.48)))
  }
}
