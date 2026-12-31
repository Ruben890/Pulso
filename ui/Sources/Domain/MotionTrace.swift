struct MotionTrace {
  struct Point {
    let milliseconds: UInt64
    let gyro, acceleration: SIMD3<Double>
  }
  private(set) var points = [Point]()
  static let capacity = 120

  mutating func append(_ point: Point) {
    if let previous = points.last, previous.milliseconds >= point.milliseconds { return }
    for index in 0..<3 {
      guard point.gyro[index].isFinite, point.acceleration[index].isFinite else { return }
    }
    if points.count == Self.capacity { points.removeFirst() }
    points.append(point)
  }
}
