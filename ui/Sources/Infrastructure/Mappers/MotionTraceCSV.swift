extension MotionTrace {
  var csv: String {
    let start = points.first?.milliseconds ?? 0
    return StorageContract.traceHeader
      + points.map { point in
        let g = point.gyro
        let a = point.acceleration
        return StorageContract.traceRow(point.milliseconds - start, g, a)
      }.joined(separator: "\n")
  }
}
