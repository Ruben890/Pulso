import Foundation

func motionArchiveTests() throws {
  var route = MotionPreset.sports.settings
  route.gate = UInt64.max
  let text = MotionArchive.encode(route)!
  precondition(MotionArchive.decode(text) == route)
  let version = try JSONEncoder().encode(MotionArchive(version: 2, route: route))
  precondition(MotionArchive.decode(String(decoding: version, as: UTF8.self)) == nil)
  precondition(MotionArchive.decode(String(repeating: "x", count: 4097)) == nil)
  route.gain = []
  precondition(MotionArchive.encode(route) == nil)
  var trace = MotionTrace()
  for index in 0...120 {
    trace.append(.init(milliseconds: UInt64(index), gyro: .zero, acceleration: SIMD3(0, 1, 0)))
  }
  trace.append(.init(milliseconds: 121, gyro: SIMD3(.nan, 0, 0), acceleration: .zero))
  precondition(trace.points.count == 120 && trace.points.first?.milliseconds == 1)
  precondition(trace.csv.split(separator: "\n").count == 121)
  precondition(trace.csv.contains("\n0,0.0,0.0,0.0,0.0,1.0,0.0"))
}
