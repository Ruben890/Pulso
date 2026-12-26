import Foundation

enum BatteryHistory {
  struct Entry: Codable, Equatable {
    let date: Date
    let level: Int
    let charging: Bool
    let wired: Bool
  }

  static func storage(_ key: String) -> String { "battery.events.v1." + key }

  static func load(_ data: Data) -> [Entry] {
    guard !data.isEmpty, data.count <= 16384,
      let entries = try? JSONDecoder().decode([Entry].self, from: data),
      entries.count <= 64,
      entries.allSatisfy({ (0...100).contains($0.level) && $0.date.timeIntervalSince1970.isFinite })
    else { return [] }
    return entries
  }

  static func record(
    key: String, level: Int, charging: Bool, wired: Bool, defaults: UserDefaults = .standard
  ) {
    guard (0...100).contains(level), !key.isEmpty else { return }
    let destination = storage(key)
    var history = load(defaults.data(forKey: destination) ?? Data())
    if let last = history.last, last.level == level, last.charging == charging, last.wired == wired
    {
      return
    }
    history.append(Entry(date: Date(), level: level, charging: charging, wired: wired))
    if let data = try? JSONEncoder().encode(Array(history.suffix(64))) {
      defaults.set(data, forKey: destination)
    }
  }
}
