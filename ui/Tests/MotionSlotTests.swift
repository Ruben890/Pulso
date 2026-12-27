import Foundation

func motionSlotTests() {
  let suite = "motion-slots-" + UUID().uuidString
  let defaults = UserDefaults(suiteName: suite)!
  defer { defaults.removePersistentDomain(forName: suite) }
  defaults.set("Xbox", forKey: "dsu.slot.0")
  defaults.set("PowerA", forKey: "dsu.slot.1")
  var slots = MotionSlots(defaults: defaults)
  slots.reconcile(["PowerA"])
  precondition(slots.active == ["PowerA": 0])
  precondition(defaults.string(forKey: "dsu.slot.0") == "PowerA")
  precondition(defaults.object(forKey: "dsu.slot.1") == nil)
  slots.reconcile(["Xbox", "PowerA"])
  precondition(slots.active == ["PowerA": 0, "Xbox": 1])
  slots.reconcile(["Xbox"])
  precondition(slots.active == ["Xbox": 1])
  slots.reconcile(["Xbox", "B", "C", "D", "E"])
  precondition(slots.active == ["Xbox": 1, "B": 0, "C": 2, "D": 3])
  slots.reconcile(["E", "D", "B", "Xbox"])
  precondition(slots.active == ["Xbox": 1, "B": 0, "E": 2, "D": 3])
  slots.select("Xbox", index: 0)
  precondition(slots.active["Xbox"] == 1)
  slots.select("Xbox", index: -1)
  slots = MotionSlots(defaults: defaults)
  slots.reconcile(["Xbox", "B"])
  precondition(slots.active == ["B": 0])
  slots.select("Xbox", index: 3)
  slots.reconcile(["Xbox", "B"])
  precondition(slots.active["Xbox"] == 3)
  slots.reconcile([])
  precondition(slots.active.isEmpty)
  slots.reconcile(["Xbox"])
  precondition(slots.active == ["Xbox": 0])
}
