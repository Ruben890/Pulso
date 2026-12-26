import Foundation

enum StickPosition {
  static func offset(_ axes: [Int], at index: Int, limit: Double) -> CGSize {
    let x = Double(axes[index])
    let y = -Double(axes[index + 1])
    let scale = limit / max(32767, hypot(x, y))
    return CGSize(width: x * scale, height: y * scale)
  }
}
