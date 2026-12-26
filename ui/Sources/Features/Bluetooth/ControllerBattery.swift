import SwiftUI

struct ControllerBattery: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad

  private var level: Int? { hub.batteryLevel(for: pad) }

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
      if let level {
        Image(systemName: symbol)
        Text("\(level)%").monospacedDigit()
      } else {
        Text(localized("Batería no disponible")).font(.caption)
      }
    }.foregroundStyle((level ?? 100) <= 15 ? Color.orange : .secondary)
      .help(localized("Batería"))
  }
}
