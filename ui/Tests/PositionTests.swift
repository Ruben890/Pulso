import Foundation

func positionTests() {
  for limit in [70.0, 74.0] {
    for x in [-32768, 0, 32767] {
      for y in [-32768, 0, 32767] {
        let point = StickPosition.offset([x, y], at: 0, limit: limit)
        precondition(hypot(point.width, point.height) <= limit + 0.00001)
      }
    }
  }
}
