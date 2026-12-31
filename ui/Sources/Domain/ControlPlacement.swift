import Foundation

struct ControlPlacement: Identifiable, Equatable {
  var id: Int
  var label: String
  var angle: Angle
  var x = 0.5
  var y = 0.5

  var valid: Bool {
    (10..<64).contains(id) && (0.08...0.92).contains(x) && (0.08...0.92).contains(y)
      && (1...8).contains(label.count) && label.utf8.count <= 32
      && label.rangeOfCharacter(from: .controlCharacters) == nil
      && !label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
  }
}
