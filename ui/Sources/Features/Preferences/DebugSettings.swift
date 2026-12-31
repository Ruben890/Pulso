import SwiftUI

struct DebugSettings: View {
  @ObservedObject var debug: LocalDebug
  var body: some View {
    Section(localized(PreferencesMessage.tcpDiagnostics)) {
      HStack {
        HelpIcon(.debug)
        Toggle(
          localized(PreferencesMessage.localDebugging),
          isOn: Binding(
            get: { debug.enabled }, set: { if $0 { debug.start() } else { debug.stop() } }))
      }
      TextField(localized(CommonMessage.port), value: $debug.port, format: .number.grouping(.never))
        .disabled(
          debug.enabled)
      Text(debug.status)
      Text(
        localized(
          PreferencesMessage.readOnlyHint
        )
      ).foregroundStyle(.secondary)
    }
  }
}
