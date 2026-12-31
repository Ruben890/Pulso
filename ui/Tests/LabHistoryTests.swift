import Foundation

func labHistoryTests() throws {
  let suite = UUID().uuidString
  guard let defaults = UserDefaults(suiteName: suite) else { preconditionFailure() }
  defer { defaults.removePersistentDomain(forName: suite) }
  let key = "lab.result.test"
  let results: [LabResult] = [
    .complete, .drift(7), .hid, .reportedFailure, .stable, .travel,
    .partial(buttons: 2, total: 4, travel: 1, triggers: 0, directions: 2),
  ]
  for result in results {
    let record = LabHistory(result: result, date: Date(), original: result.text)
    record.save(key, in: defaults)
    precondition(defaults.string(forKey: key) == result.text)
    guard let data = defaults.data(forKey: LabHistory.key(key)) else { preconditionFailure() }
    let decoded = try PropertyListDecoder().decode(LabHistory.self, from: data)
    precondition(decoded.result == result && decoded.date == record.date)
    precondition(LabHistory.display(data, legacy: result.text) == result.text)
    precondition(LabHistory.display(data, legacy: "older") == "older")
  }
  precondition(LabHistory.display(Data(), legacy: "legacy") == "legacy")
  precondition(LabHistory.summary("Centro estable · prueba parcial") == "Centro estable ")
  LabHistory.remove(key, from: defaults)
  precondition(
    defaults.object(forKey: key) == nil && defaults.object(forKey: LabHistory.key(key)) == nil)
}
