enum NativeGamepad {
  static func axis(_ value: Float) -> Int {
    guard value.isFinite else { return 0 }
    return Int((min(1, max(-1, value)) * (value < 0 ? 32768 : 32767)).rounded())
  }

  static func trigger(_ value: Float) -> Int {
    guard value.isFinite else { return 0 }
    return Int((min(1, max(0, value)) * 1023).rounded())
  }

  static func hat(up: Bool, down: Bool, left: Bool, right: Bool) -> Int {
    let mask = (up ? 1 : 0) | (down ? 2 : 0) | (left ? 4 : 0) | (right ? 8 : 0)
    return [8, 0, 4, 8, 6, 7, 5, 8, 2, 1, 3, 8, 8, 8, 8, 8][mask]
  }
}
