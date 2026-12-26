import SwiftUI

struct MotionServerButton: View {
  @ObservedObject var server: MotionServer
  let pad: Pad
  let games: [String]
  @State private var showing = false
  @State private var game = ""
  @AppStorage("dsu.auto") private var automatic = false

  var body: some View {
    Button(server.running ? "DSU ●" : "DSU…") { showing = true }.popover(isPresented: $showing) {
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text("DSU · Cemuhook").font(.title2.bold())
          HStack {
            Text("127.0.0.1")
            TextField(localized("Puerto"), value: $server.port, format: .number.grouping(.never))
              .frame(width: 75).disabled(server.running)
            Picker("Hz", selection: $server.rate) {
              ForEach([30, 60, 100, 120, 200], id: \.self) { Text("\($0)").tag($0) }
            }.disabled(server.running)
            Button(localized(server.running ? "Detener" : "Iniciar")) {
              if server.running { server.stop() } else { server.start() }
            }.buttonStyle(.borderedProminent)
          }
          if server.failed {
            Text(localized("Puerto no disponible. Elige otro entre 1024 y 65535.")).foregroundStyle(
              .orange)
          }
          Toggle(localized("Iniciar DSU al abrir Pulso"), isOn: $automatic)
          Picker(
            localized("Slot del mando"),
            selection: Binding(
              get: { server.assignments[pad.sharedKey] ?? -1 },
              set: { server.assign(pad.sharedKey, index: $0) })
          ) {
            Text(localized("Sin asignar")).tag(-1)
            ForEach(0..<4, id: \.self) { index in
              Text("Slot \(index)").tag(index).disabled(
                server.assignments.contains { $0.value == index && $0.key != pad.sharedKey })
            }
          }
          ForEach(server.assignments.keys.sorted(), id: \.self) { key in
            if key != pad.sharedKey, let index = server.assignments[key] {
              Button(localized("Liberar slot %ld", index)) { server.assign(key, index: -1) }
            }
          }
          if server.running {
            TimelineView(.periodic(from: .now, by: 0.2)) { _ in
              VStack(alignment: .leading) {
                Text(localized("Clientes activos") + " · \(server.clients)")
                if let s = server.monitor(pad) {
                  Text(String(format: "°/s   %7.1f  %7.1f  %7.1f", s.gx, s.gy, s.gz))
                  Text(String(format: "g     %7.2f  %7.2f  %7.2f", s.ax, s.ay, s.az))
                } else {
                  Text(localized("Esperando datos del mando")).foregroundStyle(.secondary)
                }
              }.font(.system(.caption, design: .monospaced))
            }
          }
          Divider()
          Picker(localized("Aplicación"), selection: $game) {
            Text(localized("Predeterminado")).tag("")
            ForEach(games, id: \.self) { path in
              Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
            }
          }
          Text(localized("El perfil del juego se activa al pasar a primer plano.")).font(.caption)
          MotionOptions(server: server, pad: pad, game: game).id(
            MotionRoute.key(pad.sharedKey, game))
        }.padding().frame(width: 420)
      }.frame(width: 420, height: 530)
    }
  }
}
