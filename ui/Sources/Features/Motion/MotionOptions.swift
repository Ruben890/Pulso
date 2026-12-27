import SwiftUI

struct MotionOptions: View {
  let server: MotionServer
  let pad: Pad
  let game: String
  @State private var route = MotionRoute()
  private let gestures = [
    "Ninguno", "Sacudir", "Adelante", "Atrás", "Izquierda", "Derecha", "Girar", "Giro vertical",
    "Giro lateral", "Arriba", "Abajo", "Círculo", "Oscilar", "Lanzar", "Alternar", "Recentrar",
  ]

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Menu(localized("Aplicar plantilla")) {
          ForEach(MotionPreset.allCases, id: \.self) { preset in
            Button(localized(preset.rawValue)) { route = preset.settings }
          }
        }
        MotionTransfer(route: $route)
      }
      MotionStyleOptions(route: $route)
      Picker(localized("Perfil lógico"), selection: $route.representation) {
        ForEach(LogicalController.allCases, id: \.self) { Text(localized($0.rawValue)).tag($0) }
      }
      Text(localized("Elige el mismo tipo de mando dentro del emulador.")).font(.caption)
      Picker(localized("Fuente"), selection: $route.source) {
        Text(localized("Automática")).tag(MotionMode.automatic)
        Text("Stick").tag(MotionMode.stick)
        Text(localized("Sensor físico")).tag(MotionMode.physical)
        Text(localized("Híbrida")).tag(MotionMode.hybrid)
      }
      if route.source != .physical {
        Picker("Stick", selection: $route.right) {
          Text(localized("Izquierdo")).tag(false)
          Text(localized("Derecho")).tag(true)
        }.pickerStyle(.segmented)
        TiltOptions(route: $route)
        if route.absoluteTilt != true {
          Picker(localized("Ejes"), selection: $route.plane) {
            Text("Pitch / Yaw").tag(RotationPlane.pitchYaw)
            Text("Pitch / Roll").tag(RotationPlane.pitchRoll)
            Text("Yaw / Roll").tag(RotationPlane.yawRoll)
          }
          ForEach(0..<3, id: \.self) { i in
            HStack {
              Text(["Pitch", "Yaw", "Roll"][i]).frame(width: 42, alignment: .leading)
              Slider(value: $route.gain[i], in: -720...720, step: 10)
              Text("\(Int(route.gain[i])) °/s").monospacedDigit().frame(width: 78)
            }
          }
        }
        Toggle(localized("Curva cuadrática"), isOn: $route.quadratic)
        Slider(value: $route.deadzone, in: 0...0.8, step: 0.01) {
          Text(localized("Zona muerta") + " \(Int(route.deadzone*100))%")
        }
        Slider(value: $route.smoothing, in: 0...0.5, step: 0.01) {
          Text(localized("Suavizado") + " \(Int(route.smoothing*1000)) ms")
        }
        buttons("Activación", mask: $route.gate)
        if route.absoluteTilt != true {
          buttons("Cambiar al tercer eje", mask: $route.modifier)
        }
        Divider()
        Picker(localized("Gesto"), selection: $route.gesture) {
          ForEach(MotionGesture.allCases, id: \.self) { gesture in
            Text(localized(gestures[Int(gesture.rawValue)])).tag(gesture)
          }
        }
        if !game.isEmpty {
          Button(localized("Copiar gesto y botones del perfil predeterminado")) {
            route.copyGesture(from: MotionRoute.load(pad.sharedKey, game: ""))
          }
        }
        buttons("Botones del gesto", mask: $route.trigger)
        HStack {
          Toggle(localized("Gesto con LT"), isOn: $route.triggerLeft)
          Toggle(localized("Gesto con RT"), isOn: $route.triggerRight)
        }
        Toggle(localized("Gesto al llevar el stick al borde"), isOn: $route.triggerStick)
        Slider(value: $route.cooldown, in: 0...3, step: 0.05) {
          Text(localized("Pausa") + " \(Int(route.cooldown*1000)) ms")
        }
        Slider(value: $route.duration, in: 0.1...4, step: 0.05) {
          Text(localized("Duración") + " \(Int(route.duration*1000)) ms")
        }
        Slider(value: $route.intensity, in: 0...3, step: 0.1) {
          Text(localized("Intensidad") + " \(Int(route.intensity*100))%")
        }
        Stepper(localized("Ciclos") + " \(Int(route.cycles))", value: $route.cycles, in: 1...12)
        HStack {
          Button(localized("Probar gesto")) { server.gesture(pad) }
          Button(localized("Recentrar")) { server.center(pad) }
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
    return DisclosureGroup(localized(label) + " · \(mask.wrappedValue.nonzeroBitCount)") {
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
