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
    if hub.charging.contains(pad.id) { return localized("Cargando") }
    if !pad.isBluetooth { return localized("Alimentación USB") }
    return level == nil ? localized("Batería no disponible") : localized("Batería")
  }

  private var symbol: String {
    guard let level else { return "battery.0percent" }
    switch level {
    case 0...10: return "battery.0percent"
    case 11...37: return "battery.25percent"
    case 38...62: return "battery.50percent"
    case 63...87: return "battery.75percent"
    default: return "battery.100percent"
    }
  }

  var body: some View {
    HStack(spacing: 4) {
      if hub.charging.contains(pad.id) {
        Image(systemName: "battery.100percent.bolt").foregroundStyle(.green)
          .accessibilityLabel(localized("Cargando"))
      } else if !pad.isBluetooth {
        Image(systemName: "bolt.fill").accessibilityLabel(localized("Alimentación USB"))
      }
      if let level {
        if pad.isBluetooth && !hub.charging.contains(pad.id) { Image(systemName: symbol) }
        Text("\(level)%").monospacedDigit()
      } else if compact && pad.isBluetooth && !hub.charging.contains(pad.id) {
        Image(systemName: "battery.0percent")
        Text("—")
      } else if !compact && pad.isBluetooth {
        Text(localized("Batería no disponible")).font(.caption)
      }
    }.foregroundStyle(tint)
      .help(powerHint)
  }
}
