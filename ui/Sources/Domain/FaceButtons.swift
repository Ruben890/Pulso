enum FaceButtons {
  // Front Xbox One artwork uses a 400-unit horizontal coordinate system.
  static func contains(_ u: Double, _ v: Double) -> Bool {
    guard (260...338).contains(u), (53...130).contains(v) else { return false }
    func inside(_ x: Double, _ y: Double) -> Bool {
      let dx = u - x
      let dy = v - y
      return dx * dx + dy * dy <= 11.5 * 11.5
    }
    return inside(299, 66) || inside(273, 92) || inside(324, 92) || inside(299, 117)
  }
}
