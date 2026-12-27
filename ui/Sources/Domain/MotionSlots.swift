import Foundation

struct MotionSlots {
  static let range = 0..<4
  private let defaults: UserDefaults
  private let disabledKey = "dsu.unassigned"
  private var disabled: Set<String>
  private var order: [String]
  private(set) var active = [String: Int]()

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
    disabled = Set(defaults.stringArray(forKey: disabledKey) ?? [])
    order = Self.range.compactMap { defaults.string(forKey: "dsu.slot.\($0)") }
  }

  mutating func reconcile(_ connected: [String]) {
    let available = Set(connected).subtracting(disabled)
    var next = active.filter { available.contains($0.key) }
    // Saved slots break ties at startup. A disconnected owner never blocks a new arrival.
    for key in order + connected where available.contains(key) && next[key] == nil {
      guard let free = Self.range.first(where: { !next.values.contains($0) }) else { break }
      next[key] = free
    }
    if next != active || (!available.isEmpty && !order.isEmpty) {
      order.removeAll()
      update(next)
    }
  }

  mutating func select(_ key: String, index: Int) {
    guard !key.isEmpty, index == -1 || Self.range.contains(index),
      !active.contains(where: { $0.value == index && $0.key != key })
    else { return }
    if index == -1 { disabled.insert(key) } else { disabled.remove(key) }
    defaults.set(disabled.sorted(), forKey: disabledKey)
    var next = active
    next[key] = index < 0 ? nil : index
    update(next)
  }

  mutating func forget(_ key: String) {
    if disabled.remove(key) != nil {
      defaults.set(disabled.sorted(), forKey: disabledKey)
    }
    order.removeAll { $0 == key }
    if active[key] != nil { update(active.filter { $0.key != key }) }
  }

  private mutating func update(_ next: [String: Int]) {
    active = next
    for index in Self.range {
      let key = "dsu.slot.\(index)"
      let owner = next.first { $0.value == index }?.key
      if defaults.string(forKey: key) != owner { defaults.set(owner, forKey: key) }
    }
  }
}
