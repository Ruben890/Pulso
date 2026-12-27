import SwiftUI

struct TiltOptions: View {
  @Binding var route: MotionRoute

  var body: some View {
    Toggle(
      localized("Inclinación absoluta"),
      isOn: Binding(
        get: { route.absoluteTilt == true }, set: { route.absoluteTilt = $0 })
    )
    Toggle(
      localized("Posición inicial vertical (90°)"),
      isOn: Binding(
        get: { route.verticalStart == true }, set: { route.verticalStart = $0 })
    )
    if route.absoluteTilt == true {
      Stepper(
        localized("Inclinación máxima") + " · \(route.tiltLimit ?? 45)°",
        value: Binding(get: { route.tiltLimit ?? 45 }, set: { route.tiltLimit = $0 }),
        in: 5...90, step: 5
      )
      Text(localized("El stick fija la inclinación. Al soltarlo, vuelves a la posición inicial."))
        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
