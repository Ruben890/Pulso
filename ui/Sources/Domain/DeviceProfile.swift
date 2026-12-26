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
  let points, shoulders: [[Double]]?
  var frontPoints: [CGPoint] { validated(points) }
  var shoulderPoints: [CGPoint] { validated(shoulders) }

  private func validated(_ values: [[Double]]?) -> [CGPoint] {
    guard let values,
      values.allSatisfy({ pair in pair.count == 2 && pair.allSatisfy { (0...1).contains($0) } })
    else { return [] }
    return values.map { CGPoint(x: $0[0], y: $0[1]) }
  }
}
