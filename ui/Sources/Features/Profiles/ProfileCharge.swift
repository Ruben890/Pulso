import SwiftUI

struct ProfileCharge: View {
  @AppStorage private var threshold: ChargeReminder

  init(device: Pad, profile: String?) {
    _threshold = AppStorage(wrappedValue: .disabled, ChargeReminder.key(device, profile: profile))
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      Picker(localized("Aviso de carga"), selection: $threshold) {
        Text(localized("Desactivado")).tag(ChargeReminder.disabled)
        Text("80 %").tag(ChargeReminder.preserve)
        Text("100 %").tag(ChargeReminder.full)
      }.pickerStyle(.segmented)
      Text(
        localized(
          "Si el mando informa la carga, Pulso te avisa para desconectar el cable. El mando controla la carga."
        )
      )
      .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
