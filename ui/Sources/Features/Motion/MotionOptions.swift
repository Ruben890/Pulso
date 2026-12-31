import SwiftUI

struct MotionOptions: View {
  let server: MotionServer
  let pad: Pad
  let game: String
  @State private var route = MotionRoute()
  private let gestures = [
    MotionMessage.none.rawValue, CommonMessage.shake.rawValue, MotionMessage.forward.rawValue,
    MotionMessage.back.rawValue, MotionMessage.left.rawValue, MotionMessage.right.rawValue,
    CommonMessage.turn.rawValue, MotionMessage.verticalTurn.rawValue,
    MotionMessage.sideRoll.rawValue, MotionMessage.up.rawValue, MotionMessage.down.rawValue,
    CommonMessage.circle.rawValue, CommonMessage.swing.rawValue, CommonMessage.throwLabel.rawValue,
    MotionMessage.alternate.rawValue, CommonMessage.recenter.rawValue,
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Menu(localized(MotionMessage.applyPreset)) {
          ForEach(MotionPreset.allCases) { preset in
            Button(preset.title) { route = preset.settings }
          }
        }
        MotionTransfer(route: $route)
      }
      MotionStyleOptions(route: $route)
      Picker(localized(MotionMessage.logicalProfile), selection: $route.representation) {
        ForEach(LogicalController.allCases, id: \.self) { Text($0.title).tag($0) }
      }
      Text(localized(MotionMessage.matchEmulatorController)).font(.caption)
      Picker(localized(CommonMessage.source), selection: $route.source) {
        Text(localized(CommonMessage.automatic)).tag(MotionMode.automatic)
        Text(MotionLabel.stick).tag(MotionMode.stick)
        Text(localized(CommonMessage.physicalSensor)).tag(MotionMode.physical)
        Text(localized(CommonMessage.hybrid)).tag(MotionMode.hybrid)
      }
      if route.source != .physical {
        Picker(MotionLabel.stick, selection: $route.right) {
          Text(localized(CommonMessage.leftSide)).tag(false)
          Text(localized(CommonMessage.rightSide)).tag(true)
        }.pickerStyle(.segmented)
        TiltOptions(route: $route)
        if route.absoluteTilt != true {
          Picker(localized(MotionMessage.axes), selection: $route.plane) {
            Text(MotionLabel.pitchYaw).tag(RotationPlane.pitchYaw)
            Text(MotionLabel.pitchRoll).tag(RotationPlane.pitchRoll)
            Text(MotionLabel.yawRoll).tag(RotationPlane.yawRoll)
          }
          ForEach(0..<3, id: \.self) { i in
            HStack {
              Text(MotionLabel.rotation[i]).frame(width: 42, alignment: .leading)
              Slider(value: $route.gain[i], in: -720...720, step: 10)
              Text(DisplayFormat.angularSpeed(Int(route.gain[i]))).monospacedDigit().frame(
                width: 78)
            }
          }
        }
        Toggle(localized(CommonMessage.quadraticCurve), isOn: $route.quadratic)
        Slider(value: $route.deadzone, in: 0...0.8, step: 0.01) {
          Text(
            localized(CommonMessage.deadZone) + DisplayFormat.space
              + DisplayFormat.percent(Int(route.deadzone * 100)))
        }
        Slider(value: $route.smoothing, in: 0...0.5, step: 0.01) {
          Text(
            localized(CommonMessage.smoothing) + DisplayFormat.space
              + DisplayFormat.milliseconds(Int(route.smoothing * 1000)))
        }
        buttons(CommonMessage.trigger.rawValue, mask: $route.gate)
        if route.absoluteTilt != true {
          buttons(MotionMessage.switchToThirdAxis.rawValue, mask: $route.modifier)
        }
        Divider()
        Picker(localized(MotionMessage.gesture), selection: $route.gesture) {
          ForEach(MotionGesture.allCases, id: \.self) { gesture in
            Text(localized(gestures[Int(gesture.rawValue)])).tag(gesture)
          }
        }
        if !game.isEmpty {
          Button(localized(MotionMessage.copyGestureAndButtonsFromDefaultProfile)) {
            route.copyGesture(from: MotionRoute.load(pad.sharedKey, game: ""))
          }
        }
        buttons(MotionMessage.gestureButtons.rawValue, mask: $route.trigger)
        HStack {
          Toggle(localized(MotionMessage.gestureWithLt), isOn: $route.triggerLeft)
          Toggle(localized(MotionMessage.gestureWithRt), isOn: $route.triggerRight)
        }
        Toggle(localized(MotionMessage.triggerGestureAtStickEdge), isOn: $route.triggerStick)
        Slider(value: $route.cooldown, in: 0...3, step: 0.05) {
          Text(
            localized(MotionMessage.cooldown) + DisplayFormat.space
              + DisplayFormat.milliseconds(Int(route.cooldown * 1000)))
        }
        Slider(value: $route.duration, in: 0.1...4, step: 0.05) {
          Text(
            localized(CommonMessage.duration) + DisplayFormat.space
              + DisplayFormat.milliseconds(Int(route.duration * 1000)))
        }
        Slider(value: $route.intensity, in: 0...3, step: 0.1) {
          Text(
            localized(MotionMessage.intensity) + DisplayFormat.space
              + DisplayFormat.percent(Int(route.intensity * 100)))
        }
        Stepper(
          localized(MotionMessage.cycles) + DisplayFormat.space + String(Int(route.cycles)),
          value: $route.cycles,
          in: 1...12)
        HStack {
          Button(localized(MotionMessage.testGesture)) { server.gesture(pad) }
          Button(localized(CommonMessage.recenter)) { server.center(pad) }
        }.disabled(server.slot(pad) == nil)
      }
    }.onAppear { route = MotionRoute.load(pad.sharedKey, game: game) }
      .onChange(of: route) {
        if route != MotionRoute.load(pad.sharedKey, game: game) {
          route.save(pad.sharedKey, game: game)
          server.refresh()
        }
      }
  }

  private func buttons(_ label: String, mask: Binding<UInt64>) -> some View {
    let titles = pad.motionButtonTitles
    return DisclosureGroup(
      localized(label) + DisplayFormat.detailValue(mask.wrappedValue.nonzeroBitCount)
    ) {
      LazyVGrid(columns: [GridItem(.adaptive(minimum: 86))]) {
        ForEach(titles.indices, id: \.self) { i in
          let bit = UInt64(1) << i
          Toggle(
            titles[i],
            isOn: Binding(
              get: { mask.wrappedValue & bit != 0 },
              set: { on in
                if on { mask.wrappedValue |= bit } else { mask.wrappedValue &= ~bit }
              })
          ).toggleStyle(.button).help(titles[i])
        }
      }
    }
  }
}
