import Foundation

func motionTests() {
  let prefix = "1 1000 0 0 0 0 0 0 0 0 0 0 8 0 0 2 0 0 "
  let level = LabSample(prefix + "0 0 0 0 1000 0 400 200 51")!.sensors!
  precondition(level.touch == SIMD2(400, 200) && level.battery == 51)
  precondition(LabSample(prefix + "0 0 0 0 1000 0 400 -1 51") == nil)
  precondition(LabSample(prefix + "0 0 0 0 1000 0 -1 -1 102") == nil)
  let multi = LabSample(prefix + "0 0 0 0 1000 0 400 200 51 600 300")
  precondition(multi?.sensors?.secondTouch == SIMD2(600, 300))
  precondition(LabSample(prefix + "0 0 0 0 1000 0 400 200 51 600 -1") == nil)
  let turn = LabSample(prefix + "90000 0 0 0 0 0 -1 -1 -1")!.sensors!
  var attitude = Attitude()
  attitude.update(level, micros: 0)
  for _ in 0..<1000 { attitude.update(turn, micros: 1000) }
  precondition(abs(attitude.pitch - 90) < 0.001)
  var centered = attitude
  centered.recenter()
  precondition(abs(centered.pitch) < 0.001)
  centered.update(turn, micros: 10000)
  precondition(abs(centered.pitch - 0.9) < 0.001)
  attitude.update(level, micros: 500000)
  precondition(attitude.pitch == 0)
  let noisy = LabSample(prefix + "1000 0 0 0 1000 0 -1 -1 0")!.sensors!
  var measurement = GyroCalibration()
  for _ in 0..<199 {
    guard case .collecting = measurement.record(noisy, micros: 10000) else { preconditionFailure() }
  }
  guard case .measured(let bias) = measurement.record(noisy, micros: 10000) else {
    preconditionFailure()
  }
  precondition(bias == SIMD3(1, 0, 0))
  guard case .rejected = measurement.record(turn, micros: 10000) else { preconditionFailure() }
  for _ in 0..<20000 { attitude.update(noisy, micros: 1000) }
  precondition(abs(attitude.pitch) < 0.01)
}
