import Foundation

extension ShortcutHistory {
  var text: String {
    events.map { $0.time.ISO8601Format() + " · " + localized($0.action.rawValue) }.joined(
      separator: "\n")
  }
}
