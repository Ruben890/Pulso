import Foundation

struct ButtonLayout {
  let front: [Int: ButtonMarker]
  let leftShoulder: CGPoint

  var shoulders: [CGPoint] {
    [leftShoulder, CGPoint(x: 1 - leftShoulder.x, y: leftShoulder.y)]
  }
}
