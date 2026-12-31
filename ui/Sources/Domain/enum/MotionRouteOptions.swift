enum MotionMode: UInt8, CaseIterable {
  case stick = 0
  case physical = 1
  case hybrid = 2
  case automatic = 3
}

enum RotationPlane: UInt8, CaseIterable {
  case pitchYaw = 0
  case pitchRoll = 1
  case yawRoll = 2
}

enum TiltAxis: UInt8, CaseIterable {
  case automatic = 0
  case pitch = 1
  case yaw = 2
  case roll = 3
  case pitchRoll = 4
}

enum MotionGesture: UInt8, CaseIterable {
  case none = 0
  case shake = 1
  case forward = 2
  case back = 3
  case left = 4
  case right = 5
  case turn = 6
  case pitch = 7
  case roll = 8
  case up = 9
  case down = 10
  case circle = 11
  case oscillate = 12
  case throwing = 13
  case alternate = 14
  case center = 15
}
