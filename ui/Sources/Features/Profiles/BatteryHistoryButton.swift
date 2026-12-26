import SwiftUI

struct BatteryHistoryButton: View {
  @AppStorage private var stored: Data
  @State private var showing = false
  @State private var clear = false

  init(device: Pad) {
    _stored = AppStorage(wrappedValue: Data(), BatteryHistory.storage(device.sharedKey))
  }

  var body: some View {
    Button {
      showing = true
    } label: {
      Image(systemName: "clock.arrow.circlepath")
    }
    .help(localized("Historial de batería"))
    .accessibilityLabel(localized("Historial de batería"))
    .popover(isPresented: $showing) {
      let entries = BatteryHistory.load(stored)
      VStack(alignment: .leading, spacing: 10) {
        Text(localized("Historial de batería")).font(.headline)
        Text(localized("Cambios de nivel y carga informados por el mando.")).font(.caption)
          .foregroundStyle(.secondary)
        if entries.isEmpty {
          Text(localized("Sin lecturas registradas"))
        } else {
          ScrollView {
            ForEach(entries.indices.reversed(), id: \.self) { index in
              let item = entries[index]
              HStack {
                Text(item.date, format: .dateTime.month().day().hour().minute())
                Spacer()
                if item.charging { Text(localized("Cargando")).foregroundStyle(.green) }
                Text(item.wired ? "USB" : "Bluetooth")
                Text("\(item.level)%").frame(width: 48, alignment: .trailing)
              }.monospacedDigit()
              Divider()
            }
          }.frame(height: 220)
          Button(localized("Borrar historial")) { clear = true }
            .alert(localized("¿Borrar el historial de este mando?"), isPresented: $clear) {
              Button(localized("Cancelar"), role: .cancel) {}
              Button(localized("Borrar historial"), role: .destructive) { stored = Data() }
            }
        }
      }.frame(width: 360).padding()
    }
  }
}
