import Foundation

func tiltRouteTests() {
  let original = MotionRoute()
  let encoded = try! JSONEncoder().encode(original)
  let legacy = try! JSONDecoder().decode(MotionRoute.self, from: encoded)
  precondition(legacy.absoluteTilt == nil && legacy.verticalStart == nil && legacy.valid)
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
