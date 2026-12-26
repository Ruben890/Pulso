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

  var csv: String {
    let start = points.first?.milliseconds ?? 0
    return "ms,gx_deg_s,gy_deg_s,gz_deg_s,ax_g,ay_g,az_g\n"
      + points.map { point in
        let g = point.gyro
        let a = point.acceleration
        return "\(point.milliseconds-start),\(g.x),\(g.y),\(g.z),\(a.x),\(a.y),\(a.z)"
      }.joined(separator: "\n")
  }
}
