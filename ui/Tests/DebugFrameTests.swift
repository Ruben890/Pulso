import Foundation

func debugFrameTests() throws {
  let frame = LabSample(
    count: 1, micros: 1, buttons: 8, axes: [1, 2, 3, 4], hat: 2, triggers: [0, 1023])
  let dto = DebugFrameDTO(frame: frame, pad: .empty, curve: TriggerCurve.standard, time: 42.5)
  let payload = try dto.encodedLine()
  precondition(payload.last == 10 && payload.filter { $0 == 10 }.count == 1)
  let object = try JSONSerialization.jsonObject(with: payload) as? NSDictionary
  let expected: NSDictionary = [
    "vid": 0, "pid": 0, "time": 42.5, "usb": [1, 2, 3, 4], "axes": [1, 2, 3, 4], "buttons": 8,
    "mapped": 8, "hat": 2, "rawTriggers": [0, 1023], "triggers": [0, 1023],
  ]
  precondition(object == expected)
}
