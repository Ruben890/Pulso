import Foundation

func calibrationTests() throws {
  var value = Settings()
  let center = Data(String(repeating: "100 20 -90 100\n", count: 100).utf8)
  try value.center(center)
  precondition(value.percent == [4, 4])
  do {
    try value.applyCircle(center, stick: .left)
    preconditionFailure()
  } catch CalibrationError.incomplete {}
  for stick in Stick.allCases {
    var lines = ""
    for i in 0..<360 {
      let angle = Double(i) * Double.pi / 180
      let sample = "\(Int(30000*cos(angle))) \(Int(30000*sin(angle)))"
      lines += (stick == .left ? sample + " 0 0" : "0 0 " + sample) + "\n"
    }
    try value.applyCircle(Data(lines.utf8), stick: stick)
  }
  precondition(value.travel == Array(repeating: 92, count: 8))
}
