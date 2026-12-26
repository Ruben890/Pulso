import SwiftUI

struct MotionReadout: View {
  let reading: LabSensors
  let pitch, roll: Double

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      HStack {
        Text(localized("Sensores")).font(.headline)
        Spacer()
        if let battery = reading.battery { Text("\(battery)%") }
      }
      Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 8) {
        GridRow {
          Text("")
          Text("X")
          Text("Y")
          Text("Z")
        }.foregroundStyle(.secondary)
        vector(localized("Giroscopio") + " (°/s)", reading.gyro)
        vector(localized("Aceleración") + " (g)", reading.acceleration)
      }
      Divider()
      Text(localized("Inclinación") + " · " + String(format: "%.1f°  /  %.1f°", pitch, roll))
      if let touch = reading.touch { Text(localized("Contacto") + " · \(touch.x), \(touch.y)") }
      if let touch = reading.secondTouch {
        Text(localized("Contacto") + " 2 · \(touch.x), \(touch.y)")
      }
      Text(
        localized("Lectura del laboratorio · La recepción en el juego se comprueba por separado")
      ).font(.caption).fixedSize(horizontal: false, vertical: true).foregroundStyle(
        .secondary)
    }.monospacedDigit().padding().frame(width: 398)
  }

  private func vector(_ title: String, _ values: SIMD3<Double>) -> some View {
    GridRow {
      Text(title)
      ForEach(0..<3, id: \.self) { axis in
        Text(String(format: "%.2f", values[axis])).frame(width: 65, alignment: .trailing)
      }
    }
  }
}
