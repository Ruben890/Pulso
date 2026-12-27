import Foundation

func tiltRouteTests() {
  let original = MotionRoute()
  let encoded = try! JSONEncoder().encode(original)
  let legacy = try! JSONDecoder().decode(MotionRoute.self, from: encoded)
  precondition(legacy.absoluteTilt == nil && legacy.verticalStart == nil && legacy.valid)
  for preset in TiltResponse.allCases {
    var candidate = legacy
    candidate.gate = 4
    candidate.verticalStart = true
    candidate.tiltOrientation = .right
    preset.apply(to: &candidate)
    let saved = try! JSONEncoder().encode(candidate)
    let loaded = try! JSONDecoder().decode(MotionRoute.self, from: saved)
    precondition(loaded.tiltOrientation == .right && loaded.response == preset && loaded.gate == 4)
    precondition(loaded.valid && loaded.verticalStart == false && loaded.representation == .right)
    candidate.tiltLimit = 15
    precondition(candidate.response == nil)
  }
  var styleRoute = legacy
  styleRoute.trigger = 8
  MotionStyle.balance.apply(to: &styleRoute)
  precondition(styleRoute.tiltOrientation == .right && styleRoute.response == .precision)
  precondition(MotionStyle.balance.matches(styleRoute) && styleRoute.tiltLimit == 20)
  MotionStyle.adventure.apply(to: &styleRoute)
  precondition(styleRoute.tiltOrientation == .flat && styleRoute.response == .normal)
  precondition(MotionStyle.adventure.matches(styleRoute) && styleRoute.trigger == 8)
  precondition(!MotionStyle.balance.matches(styleRoute) && styleRoute.tiltLimit == 45)
  for orientation in TiltOrientation.allCases {
    var custom = legacy
    custom.right = false
    custom.tiltOrientation = orientation
    custom.invertTiltX = true
    TiltResponse.precision.apply(to: &custom)
    let data = try! JSONEncoder().encode(custom)
    let stored = try! JSONDecoder().decode(MotionRoute.self, from: data)
    precondition(stored.tiltOrientation == orientation && !stored.right && stored.boostEnabled)
    precondition(stored.invertTiltX == true && stored.invertTiltY == nil)
  }
  var gestureSource = legacy
  gestureSource.trigger = 1 << 5
  gestureSource.gesture = .turn
  styleRoute.verticalAxis = .pitchRoll
  styleRoute.copyGesture(from: gestureSource)
  let storedData = try! JSONEncoder().encode(styleRoute)
  let savedRoute = try! JSONDecoder().decode(MotionRoute.self, from: storedData)
  precondition(savedRoute.verticalAxis == .pitchRoll && savedRoute.horizontalAxis == nil)
  precondition(
    savedRoute.gesture == .turn && savedRoute.trigger == 32 && savedRoute.tiltLimit == 45)
  var route = legacy
  route.absoluteTilt = true
  route.verticalStart = true
  route.tiltLimit = 45
  let data = try! JSONEncoder().encode(route)
  let restored = try! JSONDecoder().decode(MotionRoute.self, from: data)
  precondition(restored == route && restored.valid)
  route.tiltLimit = 91
  precondition(!route.valid)
}
