import SwiftUI

struct ProfileCharge: View {
  private let device: Pad
  @AppStorage private var threshold: ChargeReminder

  init(device: Pad, profile: String?) {
    self.device = device
    _threshold = AppStorage(wrappedValue: .disabled, ChargeReminder.key(device, profile: profile))
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Picker(localized(ProfilesMessage.chargeReminder), selection: $threshold) {
          Text(localized(ProfilesMessage.disabled)).tag(ChargeReminder.disabled)
          Text(DisplayFormat.spacedPercent(ChargeReminder.preserve.rawValue)).tag(
            ChargeReminder.preserve)
          Text(DisplayFormat.spacedPercent(ChargeReminder.full.rawValue)).tag(ChargeReminder.full)
        }.pickerStyle(.segmented)
        BatteryHistoryButton(device: device)
      }
      Text(
        localized(
          ProfilesMessage.whenTheControllerReportsItsChargePulso
        )
      )
      .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    }
  }
}
