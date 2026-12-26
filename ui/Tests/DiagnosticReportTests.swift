import Foundation

func diagnosticReportTests() throws {
  let source = """
    {"schema":1,"enabledProfiles":2,"published":0,"session":"private",
    "permissions":{"scope":"controllerctl","virtualHidEntitlement":"absent","team":"private"},
    "observedInterfaces":[{"vid":1118,"pid":2835,"transport":"Bluetooth",
    "protocol":"HID Gamepad","serial":"private","address":"private"}]}
    """
  let output = try DiagnosticReport.sanitized(Data(source.utf8))
  precondition(!String(decoding: output, as: UTF8.self).contains("private"))
  let report = try JSONDecoder().decode(DiagnosticReport.self, from: output)
  precondition(report.observedInterfaces.first?.pid == 2835)
  for (key, replacement) in [
    ("Bluetooth", "private"), ("HID Gamepad", "private"),
    ("1118", "-1"), ("2835", "65536"), ("schema\":1", "schema\":2"),
  ] {
    let invalid = source.replacingOccurrences(of: key, with: replacement)
    precondition((try? DiagnosticReport.sanitized(Data(invalid.utf8))) == nil)
  }
}
