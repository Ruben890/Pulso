enum MotionStyle: String, CaseIterable {
  case balance = "Equilibrio"
  case adventure = "Aventura"

  func apply(to route: inout MotionRoute) {
    route.source = .stick
    route.edgeBoost = nil
    route.verticalStart = false
    switch self {
    case .balance:
      switch route.representation {
      case .left: route.tiltOrientation = .left
      case .paired: route.tiltOrientation = .pair
      default: route.tiltOrientation = .right
      }
      TiltResponse.precision.apply(to: &route)
    case .adventure:
      route.tiltOrientation = .flat
      route.representation = .generic
      TiltResponse.normal.apply(to: &route)
    }
  }

  func matches(_ route: MotionRoute) -> Bool {
    var candidate = route
    apply(to: &candidate)
    return candidate == route
  }
}
