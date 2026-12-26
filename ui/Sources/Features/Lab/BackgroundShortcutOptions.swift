import SwiftUI

struct BackgroundShortcutOptions: View {
  @EnvironmentObject private var hub: Hub
  @AppStorage private var enabled: Bool
  @AppStorage private var application: String

  init(pad: Pad) {
    let key = ShortcutScope.preference(pad)
    _enabled = AppStorage(wrappedValue: false, key)
    _application = AppStorage(wrappedValue: "", key + ".app")
  }

  var body: some View {
    Toggle(localized("Atajos en segundo plano"), isOn: $enabled)
      .onChange(of: enabled) { hub.backgroundShortcuts.sync(reset: true) }
    if enabled {
      Picker(localized("Aplicación"), selection: $application) {
        Text(localized("Todas las aplicaciones")).tag("")
        ForEach(hub.apps.favorites, id: \.self) { path in
          Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
        }
        if !application.isEmpty && !hub.apps.favorites.contains(application) {
          Text(localized("Aplicación no disponible")).tag(application)
        }
      }.onChange(of: application) { hub.backgroundShortcuts.sync(reset: true) }
      Text(
        localized(
          "Mantén Pulso abierto. El juego conserva los botones originales. El centrado solo funciona en el laboratorio."
        )
      ).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    } else {
      Text(localized("Solo durante la prueba visible. El juego conserva las entradas originales."))
        .foregroundStyle(.secondary)
    }
  }
}
