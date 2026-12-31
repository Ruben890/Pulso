extension MotionRoute {
  mutating func copyGesture(from other: MotionRoute) {
    gesture = other.gesture
    trigger = other.trigger
    triggerLeft = other.triggerLeft
    triggerRight = other.triggerRight
    triggerStick = other.triggerStick
    duration = other.duration
    cycles = other.cycles
    intensity = other.intensity
    cooldown = other.cooldown
  }
}
