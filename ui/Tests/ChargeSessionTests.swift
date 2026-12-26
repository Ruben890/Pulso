func chargeSessionTests() {
  var sessions = ChargeSessions()
  func notify(
    _ id: String, _ level: Int, wired: Bool = false, charging: Bool = false,
    threshold: ChargeReminder = .preserve
  ) -> Bool {
    sessions.shouldNotify(
      device: id, profile: "A", threshold: threshold, level: level, wired: wired, charging: charging
    )
  }

  precondition(!notify("one", 100))
  precondition(!notify("one", 79, wired: true))
  precondition(notify("one", 80, wired: true))
  precondition(notify("two", 85, charging: true))
  sessions.retain(["one", "two"])
  precondition(!notify("one", 79, wired: true))
  precondition(!notify("one", 80, wired: true))
  precondition(!notify("two", 99, charging: true, threshold: .full))
  precondition(notify("two", 100, threshold: .full))
  precondition(!notify("two", 100, threshold: .full))
  sessions.retain(["two"])
  precondition(notify("one", 81, wired: true))
  precondition(!notify("two", 101, wired: true))
  precondition(!notify("one", 91, wired: true, threshold: .disabled))
}
