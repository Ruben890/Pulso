import GameController
import SwiftUI

struct ControllerBattery: View {
  @EnvironmentObject private var hub: Hub
  @StateObject private var reader = BatteryService()
  @State private var systemLevel: Int?
  let pad: Pad

  private var level: Int? {
    pad.batteryLevel ?? hub.batteryLevels[pad.id] ?? systemLevel ?? reader.percent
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
      if let level {
        Image(systemName: symbol)
        Text("\(level)%").monospacedDigit()
      } else {
        Text(localized("Batería no disponible")).font(.caption)
      }
    }.foregroundStyle((level ?? 100) <= 15 ? Color.orange : .secondary)
      .help(localized("Batería"))
      .task(id: hub.detected.map(\.id).sorted()) {
        reader.stop()
        systemLevel = nil
        while !Task.isCancelled {
          let controllers = GCController.controllers()
          if hub.detected.count == 1, controllers.count == 1,
            let battery = controllers.first?.battery, battery.batteryState != .unknown
          {
            systemLevel = BatteryReading.percent(battery.batteryLevel)
          } else {
            systemLevel = nil
          }
          if pad.batteryLevel == nil && hub.batteryLevels[pad.id] == nil && systemLevel == nil {
            reader.read(
              pad,
              unique: hub.detected.filter { $0.isBluetooth && $0.product == pad.product }.count == 1
            )
          }
          try? await Task.sleep(for: .seconds(30))
        }
      }.onDisappear { reader.stop() }
  }
}
