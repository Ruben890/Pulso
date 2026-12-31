struct StorageContract {
  private init() {}

  static let controllerNames: [LogicalController: String] = [
    .generic: "Genérico", .left: "Joy-Con L", .right: "Joy-Con R",
    .paired: "Joy-Con L + R", .pro: "Switch Pro",
  ]
  static let unknownController = "Unknown logical controller"
  static let missingController = "Missing logical controller name"
  static let pairPrefix = "pair."
  static let traceHeader = "ms,gx_deg_s,gy_deg_s,gz_deg_s,ax_g,ay_g,az_g\n"

  static func traceRow(_ elapsed: UInt64, _ g: SIMD3<Double>, _ a: SIMD3<Double>) -> String {
    "\(elapsed),\(g.x),\(g.y),\(g.z),\(a.x),\(a.y),\(a.z)"
  }

  static func motorRow(_ connection: UInt64, _ percent: Int) -> String {
    "\(connection),\(percent);"
  }

  static func nintendoRow(
    _ id: UInt64, _ gain: String, _ smoothing: Int, _ buttons: UInt32, _ left: Bool
  ) -> String {
    "\(id),\(gain),\(smoothing),\(buttons),\(left ? 1:0);"
  }

  static func artworkPrefix(_ vid: Int, _ pid: Int) -> String { "art.\(vid).\(pid)." }
}
