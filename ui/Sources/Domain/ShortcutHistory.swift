import Foundation

struct ShortcutHistory {
  struct Event {
    let time: Date
    let action: ShortcutAction
  }

  private(set) var events = [Event]()

  mutating func record(_ action: ShortcutAction, at time: Date = Date()) {
    if events.count == 32 { events.removeFirst() }
    events.append(Event(time: time, action: action))
  }
}
