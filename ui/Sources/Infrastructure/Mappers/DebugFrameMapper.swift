import Foundation

struct DebugFrameDTO: Encodable {
  let vid: Int
  let pid: Int
  let time: Double
  let usb: [Int]
  let axes: [Int]
  let buttons: Int
  let mapped: Int
  let hat: Int
  let rawTriggers: [Int]
  let triggers: [Int]

  init(frame: LabSample, pad: Pad, curve: [Int], time: Double) {
    vid = pad.vid
    pid = pad.pid
    self.time = time
    usb = frame.raw
    axes = frame.axes
    buttons = frame.buttons
    mapped = frame.mapped
    hat = frame.hat
    rawTriggers = frame.triggers
    triggers = (0..<2).map {
      TriggerCurve.output(frame.triggers[$0], index: $0, values: curve, left: frame.triggers[0])
    }
  }

  func encodedLine() throws -> Data {
    var data = try JSONEncoder().encode(self)
    data.append(10)
    return data
  }
}
