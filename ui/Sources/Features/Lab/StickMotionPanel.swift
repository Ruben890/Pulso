import SwiftUI

struct StickMotionPanel: View {
  @ObservedObject var lab: LabSession
  let pad: Pad
  let games: [String]
  @State private var game = ""
  @State private var enabled = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 10) {
        Text(localized("Movimiento por stick")).font(.headline)
        Text(localized("Elige una combinación que no interfiera con el juego."))
          .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        Picker(localized("Aplicación"), selection: $game) {
          Text(localized("Predeterminado")).tag("")
          ForEach(games, id: \.self) { path in
            Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
          }
        }
        Toggle(localized("Activar vista previa"), isOn: $enabled)
        StickOptions(lab: lab, pad: pad, game: game, enabled: enabled).id(
          StickMotion.key(pad.registrationKey, game: game))
      }.padding().frame(width: 360)
    }.frame(width: 360, height: 480)
  }
}

private struct StickOptions: View {
  @ObservedObject var lab: LabSession
  let enabled: Bool
  let count: Int
  let canSend: Bool
  let canConsume: Bool
  @AppStorage private var saved: Data
  @State private var profile = StickMotion()

  init(lab: LabSession, pad: Pad, game: String, enabled: Bool) {
    self.lab = lab
    self.enabled = enabled
    count = min(10, pad.buttonCount)
    canConsume = pad.isBluetooth && pad.editable
    canSend = (pad.isBluetooth && pad.editable) || GameMotorPower.registry(pad) != nil
    let key = StickMotion.key(pad.registrationKey, game: game)
    _saved = AppStorage(wrappedValue: Data(), key)
  }

  var body: some View {
    Toggle(
      localized("Curva cuadrática"),
      isOn: Binding(get: { profile.quadratic == true }, set: { profile.quadratic = $0 }))
    if canSend {
      Toggle(
        localized("Enviar como giroscopio al abrir con SDL3"),
        isOn: Binding(get: { profile.gameOutput == true }, set: { profile.gameOutput = $0 }))
      if profile.gameOutput == true {
        Toggle(
          localized("Suavizar movimiento en el juego"),
          isOn: Binding(get: { profile.smoothOutput == true }, set: { profile.smoothOutput = $0 }))
        if canConsume {
          Toggle(
            localized("Reservar el stick para el giroscopio activo"),
            isOn: Binding(get: { profile.consumeStick == true }, set: { profile.consumeStick = $0 })
          )
        }
      }
      if profile.activation != 0 {
        Toggle(
          localized("Alternar al pulsar la combinación en el juego"),
          isOn: Binding(get: { profile.toggle == true }, set: { profile.toggle = $0 }))
      }
    }
    Picker("Stick", selection: $profile.stick) {
      Text(localized("Izquierdo")).tag(StickMotion.Side.left)
      Text(localized("Derecho")).tag(StickMotion.Side.right)
    }.pickerStyle(.segmented)
    HStack {
      Toggle(localized("Invertir X"), isOn: $profile.invertX)
      Toggle(localized("Invertir Y"), isOn: $profile.invertY)
    }
    HStack {
      Text(localized("Sensibilidad") + " X")
      Slider(value: $profile.sensitivity, in: 30...720, step: 5)
        .accessibilityLabel(localized("Sensibilidad"))
        .accessibilityValue("\(Int(profile.sensitivity)) °/s")
      Text("\(Int(profile.sensitivity)) °/s")
    }
    HStack {
      Text(localized("Sensibilidad") + " Y")
      Slider(
        value: Binding(
          get: { profile.verticalSensitivity ?? profile.sensitivity },
          set: { profile.verticalSensitivity = $0 }), in: 30...720, step: 5
      )
      .accessibilityLabel(localized("Sensibilidad") + " Y")
      Text("\(Int(profile.verticalSensitivity ?? profile.sensitivity)) °/s")
    }
    HStack {
      Text(localized("Zona muerta"))
      Slider(value: $profile.deadzone, in: 0...0.8, step: 0.01)
        .accessibilityLabel(localized("Zona muerta"))
        .accessibilityValue(profile.deadzone.formatted(.percent.precision(.fractionLength(0))))
      Text(profile.deadzone, format: .percent.precision(.fractionLength(0)))
    }
    Menu(localized("Mantener pulsados") + " · \(profile.activation.nonzeroBitCount)") {
      ForEach(0..<count, id: \.self) { index in
        Button {
          profile.activation ^= 1 << index
          if profile.activation == 0 { profile.toggle = false }
        } label: {
          if profile.activation & (1 << index) != 0 {
            Label("#\(index+1)", systemImage: "checkmark")
          } else {
            Text("#\(index+1)")
          }
        }
      }
    }
    Button(localized("Restaurar")) { profile = StickMotion() }
    let velocity = lab.sample.map { profile.velocity($0, enabled: enabled && lab.active) } ?? .zero
    Text(String(format: "X  %+.1f °/s     Y  %+.1f °/s", velocity.x, velocity.y))
      .monospacedDigit()
      .onAppear {
        if let initial = try? JSONDecoder().decode(StickMotion.self, from: saved), initial.valid {
          profile = initial
        }
      }
      .onChange(of: profile) {
        if let value = try? JSONEncoder().encode(profile) { saved = value }
      }
  }
}
