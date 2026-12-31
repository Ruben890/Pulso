import SwiftUI

struct TiltOptions: View {
  @Binding var route: MotionRoute

  private func axisPicker(_ label: String, _ selection: Binding<TiltAxis?>) -> some View {
    Picker(
      localized(label),
      selection: Binding(
        get: { selection.wrappedValue ?? .automatic },
        set: { selection.wrappedValue = $0 }
      )
    ) {
      ForEach(TiltAxis.allCases, id: \.self) { axis in
        Text(localized(axis.title)).tag(axis)
      }
    }
  }

  var body: some View {
    Menu {
      ForEach(TiltResponse.allCases, id: \.self) { preset in
        Button(preset.title) { preset.apply(to: &route) }
      }
    } label: {
      Text(
        localized(MotionMessage.response) + " · "
          + (route.response?.title ?? localized(MotionMessage.custom)))
    }
    Toggle(
      localized(MotionMessage.absoluteTilt),
      isOn: Binding(
        get: { route.absoluteTilt == true },
        set: {
          route.absoluteTilt = $0
          if !$0 { route.sideways = false }
        })
    )
    Toggle(
      localized(MotionMessage.startUpright90),
      isOn: Binding(
        get: { route.verticalStart == true },
        set: {
          route.verticalStart = $0
          if $0 { route.sideways = false }
        })
    )
    if route.absoluteTilt == true {
      if route.verticalStart != true {
        Picker(localized(MotionMessage.orientation), selection: $route.tiltOrientation) {
          ForEach(TiltOrientation.allCases, id: \.self) { orientation in
            Text(orientation.title).tag(orientation)
          }
        }
      }
      axisPicker(MotionMessage.leftAndRight.rawValue, $route.horizontalAxis)
      axisPicker(MotionMessage.upAndDown.rawValue, $route.verticalAxis)
      HStack {
        Toggle(
          localized(CommonMessage.invertX),
          isOn: Binding(get: { route.invertTiltX == true }, set: { route.invertTiltX = $0 }))
        Toggle(
          localized(CommonMessage.invertY),
          isOn: Binding(get: { route.invertTiltY == true }, set: { route.invertTiltY = $0 }))
      }
      Toggle(localized(MotionMessage.extraTiltAtTheEdge), isOn: $route.boostEnabled)
      if route.boostEnabled {
        Text(
          localized(MotionMessage.edgeLimit)
            + DisplayFormat.degreesDetail(min(90, (route.tiltLimit ?? 45) + 25))
        )
        .font(
          .caption)
      }
      Stepper(
        localized(
          route.boostEnabled ? MotionMessage.baseTilt.rawValue : MotionMessage.maximumTilt.rawValue)
          + DisplayFormat.degreesDetail(route.tiltLimit ?? 45),
        value: Binding(get: { route.tiltLimit ?? 45 }, set: { route.tiltLimit = $0 }),
        in: 5...90, step: 5
      )
      Text(localized(MotionMessage.holdTheStickToMaintainATilt))
        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
