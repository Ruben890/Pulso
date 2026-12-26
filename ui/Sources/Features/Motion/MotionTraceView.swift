import SwiftUI

struct MotionTraceView: View {
  let server: MotionServer
  let pad: Pad
  @State private var trace = MotionTrace()
  @State private var clients = 0
  @State private var angular = true

  var body: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text(localized("Clientes activos") + " · \(clients)")
        Spacer()
        Button(localized("Copiar CSV")) { MotionTransfer.copy(trace.csv) }.disabled(
          trace.points.isEmpty)
      }
      if let point = trace.points.last {
        Picker(localized("Sensores"), selection: $angular) {
          Text(localized("Giroscopio") + " °/s").tag(true)
          Text(localized("Aceleración") + " g").tag(false)
        }.pickerStyle(.segmented)
        ForEach(0..<3, id: \.self) { axis in
          HStack {
            Text(["X", "Y", "Z"][axis])
            Canvas { context, size in
              var line = Path()
              for (index, p) in trace.points.enumerated() {
                let level = angular ? p.gyro[axis] / 720 : p.acceleration[axis] / 4
                let x = size.width * Double(index) / Double(MotionTrace.capacity - 1)
                let y = size.height * (1 - min(1, max(-1, level))) / 2
                let position = CGPoint(x: x, y: y)
                if index == 0 { line.move(to: position) } else { line.addLine(to: position) }
              }
              context.stroke(line, with: .color(.accentColor), lineWidth: 1.5)
            }.frame(height: 24).background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
            Text(String(format: "%.2f", angular ? point.gyro[axis] : point.acceleration[axis]))
              .frame(width: 68, alignment: .trailing)
          }.font(.system(.caption, design: .monospaced))
        }
      } else {
        Text(localized("Esperando datos del mando")).foregroundStyle(.secondary)
      }
    }.task {
      while !Task.isCancelled {
        clients = server.clients
        if let s = server.monitor(pad) {
          trace.append(
            .init(
              milliseconds: DispatchTime.now().uptimeNanoseconds / 1_000_000,
              gyro: SIMD3(s.gx, s.gy, s.gz), acceleration: SIMD3(s.ax, s.ay, s.az)))
        } else if !trace.points.isEmpty {
          trace = MotionTrace()
        }
        do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
      }
    }
  }
}
