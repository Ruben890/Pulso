import Foundation

func calibrationTests() throws {
  try quietCenterTests()
  try malformedCalibrationTests()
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

private func quietCenterTests() throws {
  var value = Settings()
  let quiet = String(repeating: "1567 -685 831 -1375 \n", count: 19)
  try value.center(Data(quiet.utf8))
  precondition(value.percent == [9, 8])
  do {
    try value.center(Data("0 0 0 0\n".utf8))
    preconditionFailure()
  } catch CenterFailure.insufficient {}
  for movement in ["-5000 0 0 0", "0 0 0 16000"] {
    do {
      try value.center(Data((quiet + movement).utf8))
      preconditionFailure()
    } catch CenterFailure.unstable {}
  }
  precondition(value.percent == [9, 8])
}

private func malformedCalibrationTests() throws {
  var value = Settings()
  let original = value.percent
  for raw in ["0 x 0 0 0", "0 0 0 0 65536", "-32769 1 2 3", "1 2 3", "0 0 0 0 0"] {
    do {
      try value.center(Data(String(repeating: raw + "\n", count: 10).utf8))
      preconditionFailure()
    } catch CenterFailure.insufficient {}
  }
  precondition(value.percent == original)
  precondition(CalibrationSample.axes("-32768 32767 0 0 ") == [-32768, 32767, 0, 0])
}
