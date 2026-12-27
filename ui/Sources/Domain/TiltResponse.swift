enum TiltResponse: String, CaseIterable {
  case precision = "Precisión"
  case normal = "Normal"
  case fast = "Rápido"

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

extension MotionRoute {
  var response: TiltResponse? {
    TiltResponse.allCases.first { preset in
      var candidate = self
      preset.apply(to: &candidate)
      return candidate == self
    }
  }

  var boostEnabled: Bool {
    get { edgeBoost ?? (response == .precision) }
    set { edgeBoost = newValue }
  }

  var tiltOrientation: TiltOrientation {
    get {
      guard absoluteTilt == true, verticalStart != true else { return .flat }
      if representation == .paired { return .pair }
      guard sideways == true else { return .flat }
      switch representation {
      case .right: return .right
      case .left: return .left
      default: return .flat
      }
    }
    set {
      absoluteTilt = true
      verticalStart = false
      sideways = newValue == .left || newValue == .right
      switch newValue {
      case .right: representation = .right
      case .left: representation = .left
      case .pair: representation = .paired
      case .flat:
        if representation == .paired { representation = .generic }
      }
    }
  }
}

enum TiltOrientation: String, CaseIterable {
  case flat = "Sin rotación"
  case right = "Joy-Con derecho horizontal"
  case left = "Joy-Con izquierdo horizontal"
  case pair = "Joy-Con L + R"
}
