import Foundation

enum PreviewStick {
  case automatic, left, right

  func rightHand(_ axes: [Int]) -> Bool {
    guard axes.count >= 4 else { return false }
    switch self {
    case .left: return false
    case .right: return true
    case .automatic:
      return hypot(Double(axes[2]), Double(axes[3])) >= hypot(Double(axes[0]), Double(axes[1]))
    }
  }
}
