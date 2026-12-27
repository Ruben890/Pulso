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
        Button(localized(preset.rawValue)) { preset.apply(to: &route) }
      }
    } label: {
      Text(localized("Respuesta") + " · " + localized(route.response?.rawValue ?? "Personalizado"))
    }
    Toggle(
      localized("Inclinación absoluta"),
      isOn: Binding(
        get: { route.absoluteTilt == true },
        set: {
          route.absoluteTilt = $0
          if !$0 { route.sideways = false }
        })
    )
    Toggle(
      localized("Posición inicial vertical (90°)"),
      isOn: Binding(
        get: { route.verticalStart == true },
        set: {
          route.verticalStart = $0
          if $0 { route.sideways = false }
        })
    )
    if route.absoluteTilt == true {
      if route.verticalStart != true {
        Picker(localized("Orientación"), selection: $route.tiltOrientation) {
          ForEach(TiltOrientation.allCases, id: \.self) { orientation in
            Text(localized(orientation.rawValue)).tag(orientation)
          }
        }
      }
      axisPicker("Izquierda y derecha", $route.horizontalAxis)
      axisPicker("Arriba y abajo", $route.verticalAxis)
      HStack {
        Toggle(
          localized("Invertir X"),
          isOn: Binding(get: { route.invertTiltX == true }, set: { route.invertTiltX = $0 }))
        Toggle(
          localized("Invertir Y"),
          isOn: Binding(get: { route.invertTiltY == true }, set: { route.invertTiltY = $0 }))
      }
      Toggle(localized("Más inclinación al borde"), isOn: $route.boostEnabled)
      if route.boostEnabled {
        Text(localized("Límite al borde") + " · \(min(90, (route.tiltLimit ?? 45) + 25))°").font(
          .caption)
      }
      Stepper(
        localized(route.boostEnabled ? "Inclinación base" : "Inclinación máxima")
          + " · \(route.tiltLimit ?? 45)°",
        value: Binding(get: { route.tiltLimit ?? 45 }, set: { route.tiltLimit = $0 }),
        in: 5...90, step: 5
      )
      Text(localized("El stick fija la inclinación. Al soltarlo, vuelves a la posición inicial."))
        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
