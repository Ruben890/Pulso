import Combine
import GameController

@MainActor
final class NativeFeedback: ObservableObject {
  enum Effect { case light, left, right }
  @Published private(set) var playing = false
  @Published private(set) var failed = false
  private var timer: Task<Void, Never>?
  private var restore: (() -> Void)?

  func preview(_ effect: Effect, device: GCController) {
    stop()
    failed = true
    guard GCController.controllers().contains(where: { $0 === device }) else { return }
    switch effect {
    case .light:
      guard let light = device.light else { return }
      let original = light.color
      let preview = GCColor(red: 0.05, green: 0.4, blue: 0.8)
      light.color = preview
      restore = {
        let current = light.color
        if current.red == preview.red && current.green == preview.green
          && current.blue == preview.blue
        {
          light.color = original
        }
      }
    case .left, .right:
      guard let input = device.extendedGamepad as? GCDualSenseGamepad else { return }
      let trigger = effect == .left ? input.leftTrigger : input.rightTrigger
      guard trigger.mode == .off, !trigger.isPressed else { return }
      trigger.setModeFeedbackWithStartPosition(0.3, resistiveStrength: 0.2)
      restore = { trigger.setModeOff() }
    }
    failed = false
    playing = true
    timer = Task { [weak self] in
      do { try await Task.sleep(for: .milliseconds(750)) } catch { return }
      self?.stop()
    }
  }

  func stop() {
    timer?.cancel()
    timer = nil
    restore?()
    restore = nil
    playing = false
  }
}
