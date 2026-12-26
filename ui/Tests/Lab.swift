func labTests() {
  precondition(LabSample("0 0") == nil)
  precondition(LabSample("1 2 0 0 0 0 1 0 0 0 0 1 9 0 0") == nil)
  let extended = LabSample("1 0 0 0 0 0 1 0 0 0 0 0 8 0 0 2 140737488355328 1")!
  var many = LabCoverage()
  many.record(extended)
  precondition(
    many.testedButtons(64) == 2 && many.testedButtons(63) == 1 && extended.mapped == 65536)
  precondition(LabSample("1 0 0 0 0 0 1 0 0 0 0 0 8 0 0 2 281474976710656 0") == nil)
  let idle = LabSample("1 1000 0 0 0 0 0 0 0 0 0 0 8 0 0")!
  let later = LabSample("2 2000 0 0 0 0 0 0 0 0 0 0 8 0 0")!
  let pressed = LabSample("1 1000 0 0 0 0 0 0 0 0 0 0 8 0 1")!
  precondition(idle.sameInput(as: later) && !idle.sameInput(as: pressed))
  var partial = LabCoverage()
  partial.record(idle)
  precondition(partial.sameIndicators(as: LabCoverage()))
  var center = CenterCheck()
  center.record(LabSample("1 0 370 -2055 1099 -2242 0 0 0 0 0 0 8 0 0")!)
  precondition(center.verdict == .stable)
  center.record(LabSample("1 0 0 -32768 0 0 0 0 -32768 0 0 0 8 0 0")!)
  precondition(center.verdict == .moving)
  var coverage = LabCoverage()
  for i in 0..<4 {
    let v = i.isMultiple(of: 2) ? 32767 : -32768
    let sample = LabSample("125 125000 0 1 2 3 1023 \(v) \(v) \(v) \(v) 1023 \(i*2) 1023 1023")!
    precondition(sample.raw == [0, 1, 2, 3])
    coverage.record(sample)
  }
  precondition(coverage.rate == 1000 && coverage.complete(10) && !coverage.complete(11))
  precondition(coverage.jitter == nil)
  var timed = LabCoverage()
  for interval in [100000, 150000, 100000, 150000] {
    timed.record(LabSample("1 \(interval) 0 0 0 0 1 0 0 0 0 0 8 0 0")!)
  }
  precondition(timed.rate == 8 && timed.jitter == 25)
  timed.record(LabSample("1 2000000 0 0 0 0 0 0 0 0 0 0 8 0 0")!)
  precondition(timed.rate == 0 && timed.jitter == nil && timed.buttons == 1)
  coverage.buttons = 0b111_11111110
  precondition(coverage.testedButtons(10) == 9 && !coverage.complete(10))
  coverage.buttons |= 1
  precondition(coverage.testedButtons(10) == 10 && coverage.complete(10))
  precondition(!coverage.complete(0) && !coverage.complete(Int.max))
  precondition(LabSample("1 0 0 0 0 0 -1 0 0 0 0 0 8 0 0") == nil)
  precondition(LabSample("1 0 0 0 0 0 0 0 0 0 0 65536 8 0 0") == nil)
  precondition(LabSample("1 \(Int.max) 0 0 0 0 0 0 0 0 0 0 8 0 0") == nil)
}
