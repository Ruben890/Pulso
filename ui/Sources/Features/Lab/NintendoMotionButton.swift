import SwiftUI

struct NintendoMotionButton: View {
  let pad: Pad
  let model: NintendoDevice
  let pads: [Pad]
  let games: [String]
  @AppStorage(JoyConGrouping.preference) private var paired = true
  @State private var open = false
  @State private var game = ""
  @State private var busy = false
  @State private var result = ""

  private func setMotion(_ enabled: Bool) {
    guard model.direct, pad.isBluetooth, let id = pad.connection, !busy else { return }
    busy = true
    result = ""
    Task {
      defer { busy = false }
      do {
        if enabled { _ = try await Bridge.run(["bluetooth", "switch-full", id]) }
        _ = try await Bridge.run(["bluetooth", enabled ? "motion-on" : "motion-off", id])
        result = localized(enabled ? "IMU activada" : "IMU desactivada")
      } catch { result = localized("El mando no confirmó la orden.") }
    }
  }

  var body: some View {
    Button("IMU") { open = true }.popover(isPresented: $open) {
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized("Movimiento Nintendo")).font(.headline)
          if model.direct && pad.isBluetooth && pad.connection != nil {
            HStack {
              Button(localized("Activar IMU")) { setMotion(true) }
              Button(localized("Desactivar IMU")) { setMotion(false) }
              if busy { ProgressView().controlSize(.small) }
            }.disabled(busy)
            if !result.isEmpty { Text(result).font(.caption) }
          }
          Divider()
          Text(localized("Perfil para juegos SDL3")).font(.headline)
          Picker(localized("Aplicación"), selection: $game) {
            Text(localized("Predeterminado")).tag("")
            ForEach(games, id: \.self) { path in
              Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
            }
          }
          let key = NintendoMotion.registration(pad, pads: pads, paired: paired)
          NintendoOptions(
            registration: key, game: game,
            combined: model.joyCon && paired && JoyConGrouping.available(pads)
          ).id(NintendoMotion.key(key, game: game))
          Text(localized("Los cambios se aplican al volver a abrir el juego con Pulso.")).font(
            .caption
          ).foregroundStyle(.secondary)
        }.padding()
      }.frame(width: 380, height: 490)
    }
  }
}

private struct NintendoOptions: View {
  let registration: String
  let game: String
  let combined: Bool
  @State private var profile = NintendoMotion()

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if combined {
        Picker(localized("Sensor principal"), selection: $profile.left) {
          Text("Joy-Con L").tag(true)
          Text("Joy-Con R").tag(false)
        }.pickerStyle(.segmented)
      }
      ForEach(0..<3, id: \.self) { i in
        HStack {
          Text(["X", "Y", "Z"][i]).bold()
          Slider(
            value: Binding(
              get: { Double(profile.sensitivity[i]) }, set: { profile.sensitivity[i] = Int($0) }),
            in: 0...300, step: 5)
          Text("\(profile.sensitivity[i])%").monospacedDigit()
          Toggle(localized("Invertir"), isOn: $profile.inverted[i])
        }
      }
      Slider(
        value: Binding(get: { Double(profile.smoothing) }, set: { profile.smoothing = Int($0) }),
        in: 0...95, step: 5
      ) {
        Text(localized("Suavizado") + " \(profile.smoothing)%")
      }
      Text(localized("Mantén todos los botones SDL marcados. Sin selección, siempre activo.")).font(
        .caption)
      LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8)) {
        ForEach(0..<32, id: \.self) { index in
          let mask = UInt32(1) << index
          Toggle(
            "\(index)",
            isOn: Binding(
              get: { profile.buttons & mask != 0 },
              set: { enabled in
                if enabled { profile.buttons |= mask } else { profile.buttons &= ~mask }
              })
          ).toggleStyle(.button)
        }
      }
      Button(localized("Restablecer")) { profile = NintendoMotion() }
    }.onAppear { profile = NintendoMotion.load(registration, game: game) }
      .onChange(of: profile) {
        if profile != NintendoMotion.load(registration, game: game) {
          profile.save(registration, game: game)
        }
      }
  }
}
