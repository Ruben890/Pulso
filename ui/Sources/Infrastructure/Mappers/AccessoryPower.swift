import Foundation

struct AccessoryPower {
  private struct Reading {
    let name: String
    let id: UInt64
    let level: Int

    init?(_ line: Substring) {
      let trimmed = line.trimmingCharacters(in: .whitespaces)
      guard trimmed.hasPrefix(PowerReport.entry),
        let start = trimmed.range(of: PowerReport.identifier, options: .backwards),
        let end = trimmed[start.upperBound...].firstIndex(of: PowerReport.closing),
        let id = UInt64(trimmed[start.upperBound..<end]), id > 0
      else { return nil }
      let suffix = trimmed[trimmed.index(after: end)...].drop(while: { $0.isWhitespace })
      guard let percent = suffix.firstIndex(of: PowerReport.percent),
        let value = Int(suffix[..<percent]),
        (0...100).contains(value)
      else { return nil }
      name = trimmed[..<start.lowerBound].dropFirst().trimmingCharacters(in: .whitespaces)
      self.id = id
      level = value
    }
  }

  private var matches = [String: UInt64]()

  mutating func levels(_ output: String, devices: [Pad]) -> [String: Int] {
    let rows = output.split(whereSeparator: { $0.isNewline }).compactMap(Reading.init)
    let groups = Dictionary(
      grouping: devices.filter { $0.isBluetooth && !$0.isOffline }, by: \.product)
    var next = [String: UInt64]()
    var result = [String: Int]()
    for (name, pads) in groups where !name.isEmpty {
      let values = rows.filter { $0.name == name }
      guard values.count == pads.count, Set(values.map(\.id)).count == values.count else {
        continue
      }
      var available = Dictionary(uniqueKeysWithValues: values.map { ($0.id, $0.level) })
      for pad in pads {
        if let id = matches[pad.id], let value = available.removeValue(forKey: id) {
          result[pad.id] = value
          next[pad.id] = id
        }
      }
      let unresolved = pads.filter { next[$0.id] == nil }
      if unresolved.count == 1, available.count == 1, let pair = available.first {
        next[unresolved[0].id] = pair.key
        result[unresolved[0].id] = pair.value
      }
    }
    matches = next
    return result
  }
}

extension Pad {
  func currentBattery(_ live: [String: Int]) -> Int? {
    guard !isOffline else { return nil }
    return live[id] ?? batteryLevel
  }
}
