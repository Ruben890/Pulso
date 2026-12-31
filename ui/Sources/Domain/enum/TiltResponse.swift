enum TiltResponse: String, CaseIterable {
  case precision
  case normal
  case fast

  private var values: (limit: Int, deadzone: Double, smoothing: Double, quadratic: Bool) {
    switch self {
    case .precision: return (20, 0.06, 0.06, true)
    case .normal: return (45, 0.12, 0.03, false)
    case .fast: return (65, 0.08, 0.01, false)
    }
  }

  func apply(to route: inout MotionRoute) {
    route.absoluteTilt = true
    route.tiltLimit = values.limit
    route.deadzone = values.deadzone
    route.smoothing = values.smoothing
    route.quadratic = values.quadratic
  }
}
