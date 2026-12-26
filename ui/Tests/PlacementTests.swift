import Foundation

func placementTests() {
  var entry = ControlPlacement(id: 63, label: "M4", angle: .side)
  precondition(ControlPlacement.update(Data(), entry: entry, observed: 0).isEmpty)
  let saved = ControlPlacement.update(Data(), entry: entry, observed: Int.min)
  precondition(ControlPlacement.read(saved) == [entry])
  entry.angle = .front
  entry.x = 0.35
  let moved = ControlPlacement.update(saved, entry: entry, observed: Int.min)
  precondition(ControlPlacement.read(moved) == [entry])
  entry.x = .nan
  precondition(ControlPlacement.update(moved, entry: entry, observed: Int.min) == moved)
  let removed = ControlPlacement.update(moved, entry: entry, observed: 0, remove: true)
  precondition(ControlPlacement.read(removed).isEmpty)
  precondition(!ControlPlacement(id: 64, label: "M5", angle: .back).valid)
}
