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
