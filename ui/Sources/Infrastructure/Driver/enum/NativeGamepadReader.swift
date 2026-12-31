import Foundation
import GameController

@MainActor
enum NativeGamepadReader {
  private static var monitors = 0
  private static var previous = false

  static func monitor(_ enabled: Bool) {
    if enabled {
      if monitors == 0 { previous = GCController.shouldMonitorBackgroundEvents }
      monitors += 1
      GCController.shouldMonitorBackgroundEvents = true
    } else if monitors > 0 {
      monitors -= 1
      if monitors == 0 { GCController.shouldMonitorBackgroundEvents = previous }
    }
  }

  static func match(_ pad: Pad, devices: [Pad]) -> GCController? {
    guard !pad.product.isEmpty,
      devices.filter({ !$0.isOffline && $0.product == pad.product }).count == 1
    else { return nil }
    let candidates = GCController.controllers().filter {
      $0.vendorName == pad.product && $0.extendedGamepad != nil
    }
    return candidates.count == 1 ? candidates.first : nil
  }

  static func read(_ controller: GCController, count: Int, micros: Int) -> LabSample? {
    guard let input = controller.extendedGamepad else { return nil }
    let buttons: [GCControllerButtonInput?] = [
      input.buttonA, input.buttonB, input.buttonX, input.buttonY,
      input.leftShoulder, input.rightShoulder, input.leftThumbstickButton,
      input.rightThumbstickButton, input.buttonMenu, input.buttonOptions,
    ]
    var mask = 0
    for (index, button) in buttons.enumerated() where button?.isPressed == true {
      mask |= 1 << index
    }
    let dpad = input.dpad
    let hat = NativeGamepad.hat(
      up: dpad.up.isPressed, down: dpad.down.isPressed,
      left: dpad.left.isPressed, right: dpad.right.isPressed)
    let axes = [
      input.leftThumbstick.xAxis, input.leftThumbstick.yAxis,
      input.rightThumbstick.xAxis, input.rightThumbstick.yAxis,
    ].map { NativeGamepad.axis($0.value) }
    return LabSample(
      count: count, micros: micros, buttons: mask, axes: axes, hat: hat,
      triggers: [
        NativeGamepad.trigger(input.leftTrigger.value),
        NativeGamepad.trigger(input.rightTrigger.value),
      ])
  }
}
