import SwiftUI

struct ControllerBattery: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  var compact = false

  private var tint: Color {
    if let level, level <= 15 { return .orange }
    return compact ? .primary : .secondary
  }

  private var level: Int? { hub.batteryLevel(for: pad) }

  private var powerHint: String {
    if hub.charging.contains(pad.id) { return localized(CommonMessage.charging) }
    if !pad.isBluetooth { return localized(BluetoothMessage.usbPower) }
    return level == nil
      ? localized(CommonMessage.batteryUnavailable) : localized(CommonMessage.battery)
  }

  private var symbol: String {
    guard let level else { return SystemSymbol.battery0percent.rawValue }
    switch level {
    case 0...10: return SystemSymbol.battery0percent.rawValue
    case 11...37: return SystemSymbol.battery25percent.rawValue
    case 38...62: return SystemSymbol.battery50percent.rawValue
    case 63...87: return SystemSymbol.battery75percent.rawValue
    default: return SystemSymbol.battery100percent.rawValue
    }
  }

  var body: some View {
    HStack(spacing: 4) {
      if hub.charging.contains(pad.id) {
        Image(systemName: SystemSymbol.battery100percentBolt.rawValue).foregroundStyle(.green)
          .accessibilityLabel(localized(CommonMessage.charging))
      } else if !pad.isBluetooth {
        Image(systemName: SystemSymbol.boltFill.rawValue).accessibilityLabel(
          localized(BluetoothMessage.usbPower))
      }
      if let level {
        if pad.isBluetooth && !hub.charging.contains(pad.id) { Image(systemName: symbol) }
        Text(DisplayFormat.percent(level)).monospacedDigit()
      } else if compact && pad.isBluetooth && !hub.charging.contains(pad.id) {
        Image(systemName: SystemSymbol.battery0percent.rawValue)
        Text("—")
      } else if !compact && pad.isBluetooth {
        Text(localized(CommonMessage.batteryUnavailable)).font(.caption)
      }
    }.foregroundStyle(tint)
      .help(powerHint)
  }
}
