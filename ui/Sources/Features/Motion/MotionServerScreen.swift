import SwiftUI

struct MotionServerScreen: View {
  @ObservedObject var server: MotionServer
  let pad: Pad
  let games: [String]
  @State private var game = ""
  @AppStorage("dsu.auto") private var automatic = false

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        Text("DSU · Cemuhook").font(.title.bold())
        Text(pad.title).lineLimit(1).foregroundStyle(.secondary)
        Spacer()

      }
      Divider()
      HStack(alignment: .top, spacing: 20) {
        ScrollView {
          VStack(alignment: .leading, spacing: 12) {

            HStack {
              Text("127.0.0.1")
              TextField(
                localized("Puerto"), value: $server.port, format: .number.grouping(.never)
              )
              .frame(width: 75).disabled(server.running)
              Picker("Hz", selection: $server.rate) {
                ForEach([30, 60, 100, 120, 200], id: \.self) { Text("\($0)").tag($0) }
              }.disabled(server.running)
              Button(localized(server.running ? "Detener" : "Iniciar")) {
                if server.running { server.stop() } else { server.start() }
              }.buttonStyle(.borderedProminent)
            }
            if server.failed {
              Text(localized("Puerto no disponible. Elige otro entre 1024 y 65535."))
                .foregroundStyle(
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
            Divider()
            Picker(localized("Aplicación"), selection: $game) {
              Text(localized("Predeterminado")).tag("")
              ForEach(games, id: \.self) { path in
                Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(
                  path)
              }
            }
            Text(localized("El perfil del juego se activa al pasar a primer plano.")).font(
              .caption)
            MotionOptions(server: server, pad: pad, game: game).id(
              MotionRoute.key(pad.sharedKey, game))
          }.padding().frame(width: 420)
        }.frame(width: 420, height: 510)

        Divider()
        VStack(alignment: .leading, spacing: 16) {
          Text(localized("Salida DSU")).font(.headline)
          if server.running, server.assignments[pad.sharedKey] != nil {
            MotionTraceView(server: server, pad: pad).id(server.assignments[pad.sharedKey])
          } else {
            Text(localized("Asigna un slot e inicia DSU para ver la salida.")).foregroundStyle(
              .secondary)
          }
        }.frame(width: 350)
      }
    }.padding(20).frame(width: 860, height: 620)
  }
}
