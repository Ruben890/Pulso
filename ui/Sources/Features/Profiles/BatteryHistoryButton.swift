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
      Image(systemName: SystemSymbol.clockArrowCirclepath.rawValue)
    }
    .help(localized(ProfilesMessage.batteryHistory))
    .accessibilityLabel(localized(ProfilesMessage.batteryHistory))
    .popover(isPresented: $showing) {
      let entries = BatteryHistory.load(stored)
      VStack(alignment: .leading, spacing: 10) {
        Text(localized(ProfilesMessage.batteryHistory)).font(.headline)
        Text(localized(ProfilesMessage.batteryHistoryHint)).font(.caption)
          .foregroundStyle(.secondary)
        if entries.isEmpty {
          Text(localized(ProfilesMessage.noReadingsRecorded))
        } else {
          ScrollView {
            ForEach(entries.indices.reversed(), id: \.self) { index in
              let item = entries[index]
              HStack {
                Text(item.date, format: .dateTime.month().day().hour().minute())
                Spacer()
                if item.charging { Text(localized(CommonMessage.charging)).foregroundStyle(.green) }
                Text(item.wired ? DisplayFormat.usb : DisplayFormat.bluetooth)
                Text(DisplayFormat.percent(item.level)).frame(width: 48, alignment: .trailing)
              }.monospacedDigit()
              Divider()
            }
          }.frame(height: 220)
          Button(localized(CommonMessage.clearHistory)) { clear = true }
            .alert(
              localized(ProfilesMessage.clearHistoryForThisControllerQuestion), isPresented: $clear
            ) {
              Button(localized(CommonMessage.cancel), role: .cancel) {}
              Button(localized(CommonMessage.clearHistory), role: .destructive) { stored = Data() }
            }
        }
      }.frame(width: 360).padding()
    }
  }
}
