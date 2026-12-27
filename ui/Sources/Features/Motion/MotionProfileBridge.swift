extension MotionRoute {
  var bridgeProfile: PulsoProfile {
    var profile = PulsoProfile()
    profile.horizontalAxis = (horizontalAxis ?? .automatic).rawValue
    profile.verticalAxis = (verticalAxis ?? .automatic).rawValue
    profile.horizontalRight = tiltOrientation == .right ? 1 : 0
    profile.horizontalLeft = tiltOrientation == .left ? 1 : 0
    profile.invertX = invertTiltX == true ? 1 : 0
    profile.invertY = invertTiltY == true ? 1 : 0
    profile.edgeBoost = boostEnabled ? 1 : 0
    profile.absoluteTilt = absoluteTilt == true ? 1 : 0
    profile.verticalStart = verticalStart == true ? 1 : 0
    profile.tiltLimit = UInt8(clamping: tiltLimit ?? 45)
    profile.gate = gate
    profile.modifier = modifier
    profile.trigger = trigger
    profile.cooldown = cooldown
    profile.triggerStick = triggerStick ? 1 : 0
    profile.triggerLeft = triggerLeft ? 1 : 0
    profile.triggerRight = triggerRight ? 1 : 0
    profile.source = source.rawValue
    profile.plane = plane.rawValue
    profile.right = right ? 1 : 0
    profile.quadratic = quadratic ? 1 : 0
    profile.gesture = gesture.rawValue
    profile.pitch = gain[0]
    profile.yaw = gain[1]
    profile.roll = gain[2]
    profile.deadzone = deadzone
    profile.smoothing = smoothing
    profile.duration = duration
    profile.intensity = intensity
    profile.cycles = cycles
    return profile
  }
}
