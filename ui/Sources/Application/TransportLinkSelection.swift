import Foundation

struct TransportSelection {
  private var waiting: String?
  private var until = Date.distantPast
  private(set) var resume = false

  mutating func replacement(
    previous: Pad, devices: [Pad], running: Bool, now: Date = Date(),
    store: any ControllerLinks
  ) -> Pad? {
    if now >= until {
      waiting = nil
      resume = false
    }
    if waiting == nil && !previous.id.isEmpty && !devices.contains(where: { $0.id == previous.id })
    {
      if previous.isBluetooth || store.linkedKey(for: previous) != nil {
        waiting = store.linkedKey(for: previous) ?? previous.registrationKey
        resume = running
        until = now.addingTimeInterval(30)
      }
    }
    guard now < until, let waiting else { return nil }
    let matches = devices.filter { (store.linkedKey(for: $0) ?? $0.registrationKey) == waiting }
    guard matches.count == 1 else { return nil }
    self.waiting = nil
    return matches.first
  }
}
