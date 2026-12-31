import Foundation

@MainActor
func driverSessionTests() async throws {
  let reader = DriverSession(executable: URL(fileURLWithPath: "/bin/echo"), arguments: ["reading"])
  var received = [String]()
  for try await line in try reader.readLines() { received.append(line) }
  precondition(received == ["reading"])

  let service = DriverSession(executable: URL(fileURLWithPath: "/bin/sleep"), arguments: ["3"])
  var stopped = false
  try service.launch { session in stopped = session === service }
  service.terminate()

  let vibration = VibrationSession()
  var completed = false
  try vibration.start(tool: URL(fileURLWithPath: "/bin/cat"), arguments: []) { completed = $0 }
  vibration.cancel()
  for _ in 0..<100 {
    if completed && stopped { break }
    try await Task.sleep(for: .milliseconds(20))
  }
  precondition(completed && stopped)
}
