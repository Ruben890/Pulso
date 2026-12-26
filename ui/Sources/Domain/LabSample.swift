import Foundation

struct LabSample {
  let count, micros, buttons, mapped, hat: Int
  var pitch = 0.0, roll = 0.0
  var sensors: LabSensors?
  let raw, axes, triggers: [Int]

  func sameInput(as other: LabSample) -> Bool {
    buttons == other.buttons && mapped == other.mapped && hat == other.hat
      && raw == other.raw && axes == other.axes && triggers == other.triggers
      && sensors == other.sensors && pitch == other.pitch && roll == other.roll
  }

  init(count: Int, micros: Int, buttons: Int, axes: [Int], hat: Int, triggers: [Int]) {
    self.count = count
    self.micros = micros
    self.buttons = buttons
    mapped = buttons
    raw = axes
    self.axes = axes
    self.hat = hat
    self.triggers = triggers
  }

  init?(_ line: String) {
    let parts = line.split(separator: " ")
    let v = parts.compactMap { Int($0) }
    guard parts.count == v.count, [15, 18, 27, 29].contains(v.count), v[0] > 0,
      UInt32(exactly: v[0]) != nil,
      UInt32(exactly: v[1]) != nil, UInt16(exactly: v[6]) != nil, UInt16(exactly: v[11]) != nil,
      (0...8).contains(v[12]), v[13...14].allSatisfy({ (0...1023).contains($0) }),
      [2, 3, 4, 5, 7, 8, 9, 10].allSatisfy({ Int16(exactly: v[$0]) != nil })
    else { return nil }
    var inputHigh = 0
    var outputHigh = 0
    if v.count >= 18 {
      guard v[15] == 2, v[16...17].allSatisfy({ (0..<(1 << 48)).contains($0) }) else { return nil }
      inputHigh = v[16] << 16
      outputHigh = v[17] << 16
    }
    if v.count >= 27 {
      guard let reading = LabSensors(v[18...]) else { return nil }
      sensors = reading
    }
    count = v[0]
    micros = v[1]
    raw = Array(v[2...5])
    buttons = v[6] | inputHigh
    axes = Array(v[7...10])
    mapped = v[11] | outputHigh
    hat = v[12]
    triggers = Array(v[13...14])
  }
}

struct LabCoverage {
  var buttons = 0
  var directions = Set<Int>()
  var triggers = Set<Int>()
  var travel = Set<Int>()
  var rate = 0
  var interval = 0.0
  private(set) var jitter: Double?
  private var timing = ReportTiming()
  private var elapsed = 0
  private var packets = 0

  mutating func resetTiming() {
    timing = ReportTiming()
    elapsed = 0
    packets = 0
    rate = 0
    interval = 0
    jitter = nil
  }

  func sameIndicators(as other: LabCoverage) -> Bool {
    buttons == other.buttons && directions == other.directions && triggers == other.triggers
      && travel == other.travel && rate == other.rate && interval == other.interval
      && jitter == other.jitter
  }

  mutating func record(_ sample: LabSample) {
    buttons |= sample.buttons
    if sample.hat < 8 && sample.hat.isMultiple(of: 2) { directions.insert(sample.hat) }
    for i in 0..<2 where sample.triggers[i] > 800 { triggers.insert(i) }
    for (i, value) in sample.axes.enumerated() where abs(value) > 23000 {
      travel.insert(i * 2 + (value > 0 ? 1 : 0))
    }
    if sample.micros > 1_000_000 {
      resetTiming()
      return
    }
    guard sample.micros > 0 else { return }
    timing.record(micros: sample.micros, count: sample.count)
    elapsed += sample.micros
    packets += sample.count
    if elapsed >= 500000 {
      interval = Double(elapsed) / Double(packets) / 1000
      rate = Int(1000 / interval)
      jitter = timing.jitter
      timing = ReportTiming()
      elapsed = 0
      packets = 0
    }
  }

  func testedButtons(_ total: Int) -> Int {
    guard (1...64).contains(total) else { return 0 }
    return (UInt(bitPattern: buttons) & (UInt.max >> (64 - total))).nonzeroBitCount
  }

  func complete(_ total: Int) -> Bool {
    total > 0 && testedButtons(total) == total && directions.count == 4 && triggers.count == 2
      && travel.count == 8
  }
}

extension Pad {
  var labKey: String { "lab.result." + key }
  var buttonCount: Int {
    if self.protocol == .xbox || self.protocol == .gip { return 11 }
    if vid == 0x045e && pid == 0x0b13 { return 10 }
    guard let count = hid?.buttons, count > 0 else { return 10 }
    return min(64, count)
  }
}

struct CenterCheck {
  private var peak = 0
  private var minimum = Array(repeating: 32768, count: 4)
  private var maximum = Array(repeating: -32768, count: 4)

  mutating func record(_ sample: LabSample) {
    for (i, axis) in sample.axes.enumerated() {
      minimum[i] = min(minimum[i], axis)
      maximum[i] = max(maximum[i], axis)
      peak = max(peak, abs(axis))
    }
  }

  enum Verdict: Equatable {
    case moving, stable
    case drift(Int)
  }

  var verdict: Verdict {
    if peak > 8192 || minimum.indices.contains(where: { maximum[$0] - minimum[$0] > 2400 }) {
      return .moving
    }
    if peak > 1600 { return .drift(peak * 100 / 32768) }
    return .stable
  }
}
