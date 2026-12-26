import SwiftUI

struct DebugSettings: View {
  @ObservedObject var debug: LocalDebug
  var body: some View {
    Section(localized("Diagnóstico TCP")) {
      HStack {
        HelpIcon(.debug)
        Toggle(
          localized("Debug local"),
          isOn: Binding(
            get: { debug.enabled }, set: { if $0 { debug.start() } else { debug.stop() } }))
      }
      TextField(localized("Puerto"), value: $debug.port, format: .number.grouping(.never)).disabled(
        debug.enabled)
      Text(debug.status)
      Text(
        localized(
          "Solo lectura en este Mac. Durante la prueba, un cliente local puede leer los ejes, gatillos y botones en JSON por línea. Se apaga al salir de Pulso."
        )
      ).foregroundStyle(.secondary)
    }
  }
}
