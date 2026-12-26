import Foundation

func shortcutArchiveTests() throws {
  let rule = ShortcutRule(buttons: [63])
  let chord = ShortcutRule(buttons: [1, 63], trigger: .chord)
  precondition(chord.overlaps(rule) && !rule.overlaps(rule))
  let data = try JSONEncoder().encode(ShortcutArchive(rules: [rule, chord]))
  precondition(ShortcutArchive.decode(data) == [rule, chord])
  precondition(!ShortcutArchive.valid([rule, ShortcutRule(buttons: [63])]))
  precondition(!ShortcutArchive.valid([chord, ShortcutRule(buttons: [63, 1], trigger: .chord)]))
  precondition(ShortcutArchive.decode(Data(repeating: 0, count: 32769)) == nil)
  precondition(ShortcutArchive.decode(Data("{}".utf8)) == nil)
  var history = ShortcutHistory()
  for i in 0..<40 { history.record(.vibration, at: Date(timeIntervalSince1970: Double(i))) }
  precondition(history.events.count == 32 && history.events.first?.time.timeIntervalSince1970 == 8)
  precondition(history.text.split(separator: "\n").count == 32)
}
