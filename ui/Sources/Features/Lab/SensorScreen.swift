import SwiftUI

struct SensorScreen: View {
  @EnvironmentObject private var hub: Hub
  @ObservedObject var lab: LabSession
  let pad: Pad
  @StateObject private var preview = SensorPreview()
  @State private var route = MotionRoute()
  @State private var automatic = true

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Text(localized("Giroscopio")).font(.title.bold())
        Text(pad.title).foregroundStyle(.secondary).lineLimit(1)
        Spacer()
        Button(lab.actionTitle) {
          if lab.active { lab.stop() } else { lab.start(pad) }
        }.buttonStyle(.borderedProminent).disabled(!hub.active || hub.saving || lab.starting)
        if let model = NintendoDevice(pad) {
          NintendoMotionButton(
            pad: pad, model: model, pads: hub.detected, games: hub.apps.favorites)
        }
        Button("DSU…") { hub.showDSU() }.disabled(!hub.active)
      }
      Divider()
      HStack(alignment: .top, spacing: 18) {
        VStack(alignment: .leading, spacing: 12) {
          Picker(localized("Fuente"), selection: $automatic) {
            Text(localized("Automática")).tag(true)
            Text("Stick").tag(false)
          }.pickerStyle(.segmented)
          if let reading = preview.reading, lab.active {
            Label(
              localized(preview.physical ? "Sensor físico" : "Giroscopio virtual"),
              systemImage: preview.physical ? "sensor" : "gamecontroller"
            ).font(.headline)
            if !preview.physical {
              Picker("Stick", selection: $route.right) {
                Text(localized("Izquierdo")).tag(false)
                Text(localized("Derecho")).tag(true)
              }.pickerStyle(.segmented)
              Text(
                localized(
                  "Mueve el stick para girar. La aceleración representa la gravedad virtual.")
              ).font(.caption).foregroundStyle(.secondary)
            }
            MotionReadout(reading: reading, pitch: preview.pitch, roll: preview.roll)
              .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            HStack {
              if preview.physical {
                Button(localized("Calibrar giroscopio")) { lab.calibrateGyro() }
                Button(localized("Restablecer")) { lab.resetGyro() }
              }
              Button(localized("Recentrar")) {
                if preview.physical { lab.recenter() }
                preview.reset()
              }
            }
            if preview.physical { Text(lab.gyroStatus).font(.caption) }
          } else {
            Text(lab.failure ?? localized("Inicia la prueba y mueve el mando o el stick."))
              .foregroundStyle(.secondary)
          }
        }.frame(width: 398)
        Divider()
        MotionGraph(trace: preview.trace).frame(width: 350)
      }
    }.padding(20).frame(width: 840, height: 570)
      .onAppear {
        route = MotionRoute.load(pad.sharedKey, game: "")
        route.gate = 0
      }
      .onChange(of: route.right) { preview.reset() }
      .task(id: lab.active) {
        preview.reset()
        while lab.active && !Task.isCancelled {
          if let sample = lab.sample { preview.update(sample, route: route, automatic: automatic) }
          do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
        }
      }
  }
}
