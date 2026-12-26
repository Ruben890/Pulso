import Foundation

struct DeviceProfile: Decodable {
  let vid, pid: Int
  let enabled: Bool
  let model: String?
  let `protocol`: Transport
  let stickRadii: [Int]?
  let appearance: Appearance?
  var zones: [Int] {
    guard let values = stickRadii, values.count == 2 else { return [0, 0] }
    return values.map { min(35, max(0, Int((Double($0) / 327.68).rounded()))) }
  }
}

struct Appearance: Decodable {
  let name, model: String?
  let theme: FactoryTheme?
}
