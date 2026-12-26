import SwiftUI

struct StickMotionPanel: View {
  @ObservedObject var lab: LabSession
  let pad: Pad
  let games: [String]
  @State private var game = ""
  @State private var enabled = false

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(localized("Movimiento por stick")).font(.headline)
      Text(localized("Vista previa local. No envía datos a juegos ni cambia los ejes originales."))
        .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
      Picker(localized("Aplicación"), selection: $game) {
        Text(localized("Predeterminado")).tag("")
        ForEach(games, id: \.self) { path in
          Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
        }
      }
      Toggle(localized("Activar vista previa"), isOn: $enabled)
      StickOptions(lab: lab, pad: pad, game: game, enabled: enabled).id(game)
    }.padding().frame(width: 360)
  }
}

private struct StickOptions: View {
  @ObservedObject var lab: LabSession
  let enabled: Bool
  let count: Int
  @AppStorage private var saved: Data
  @State private var profile = StickMotion()

  init(lab: LabSession, pad: Pad, game: String, enabled: Bool) {
    self.lab = lab
    self.enabled = enabled
    count = pad.buttonCount
    let key = "stickMotion." + pad.registrationKey + "." + Data(game.utf8).base64EncodedString()
    _saved = AppStorage(wrappedValue: Data(), key)
  }

  var body: some View {
    Picker("Stick", selection: $profile.stick) {
      Text(localized("Izquierdo")).tag(StickMotion.Side.left)
      Text(localized("Derecho")).tag(StickMotion.Side.right)
    }.pickerStyle(.segmented)
    HStack {
      Toggle(localized("Invertir X"), isOn: $profile.invertX)
      Toggle(localized("Invertir Y"), isOn: $profile.invertY)
    }
    HStack {
      Text(localized("Sensibilidad"))
      Slider(value: $profile.sensitivity, in: 30...720, step: 5)
      Text("\(Int(profile.sensitivity)) °/s")
    }
    HStack {
      Text(localized("Zona muerta"))
      Slider(value: $profile.deadzone, in: 0...0.8, step: 0.01)
      Text(profile.deadzone, format: .percent.precision(.fractionLength(0)))
    }
    Menu(localized("Mantener pulsados") + " · \(profile.activation.nonzeroBitCount)") {
      ForEach(0..<count, id: \.self) { index in
        Button {
          profile.activation ^= 1 << index
        } label: {
          if profile.activation & (1 << index) != 0 {
            Label("#\(index+1)", systemImage: "checkmark")
          } else {
            Text("#\(index+1)")
          }
        }
      }
    }
    let velocity = lab.sample.map { profile.velocity($0, enabled: enabled && lab.active) } ?? .zero
    Text(String(format: "X  %+.1f °/s     Y  %+.1f °/s", velocity.x, velocity.y))
      .monospacedDigit()
      .onAppear {
        if let initial = try? JSONDecoder().decode(StickMotion.self, from: saved) {
          profile = initial
        }
      }
      .onChange(of: profile) {
        if let value = try? JSONEncoder().encode(profile) { saved = value }
      }
  }
}
