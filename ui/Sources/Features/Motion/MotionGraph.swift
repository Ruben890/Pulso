import SwiftUI

struct MotionGraph: View {
  let trace: MotionTrace
  @State private var angular = true

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      let point = trace.points.last
      Group {
        Picker(localized(MotionMessage.sensors), selection: $angular) {
          Text(localized(CommonMessage.gyroscope) + DisplayFormat.space + MotionLabel.angularUnit)
            .tag(true)
          Text(
            localized(CommonMessage.acceleration) + DisplayFormat.space + MotionLabel.gravityUnit
          ).tag(false)
        }.pickerStyle(.segmented)
        ForEach(0..<3, id: \.self) { axis in
          HStack {
            Text(MotionLabel.axes[axis])
            Canvas { context, size in
              var baseline = Path()
              baseline.move(to: CGPoint(x: 0, y: size.height / 2))
              baseline.addLine(to: CGPoint(x: size.width, y: size.height / 2))
              context.stroke(
                baseline, with: .color(.secondary.opacity(0.4)),
                style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
              var line = Path()
              for (index, p) in trace.points.enumerated() {
                let level = angular ? p.gyro[axis] / 720 : p.acceleration[axis] / 4
                let x = size.width * Double(index) / Double(MotionTrace.capacity - 1)
                let y = size.height * (1 - min(1, max(-1, level))) / 2
                let position = CGPoint(x: x, y: y)
                if index == 0 { line.move(to: position) } else { line.addLine(to: position) }
              }
              context.stroke(
                line, with: .color([Color.blue, .teal, .orange][axis]), lineWidth: 1.5)
            }.frame(height: 66).background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
            Text(
              point.map {
                String(
                  format: DisplayFormat.twoDecimals, angular ? $0.gyro[axis] : $0.acceleration[axis]
                )
              }
                ?? "—"
            )
            .frame(width: 68, alignment: .trailing)
          }.font(.system(.caption, design: .monospaced))
        }
      }
      if point == nil {
        Text(localized(MotionMessage.waitingForControllerData)).foregroundStyle(.secondary)
      }
      Text(localized(MotionMessage.last6Seconds)).font(.caption).foregroundStyle(.secondary)
    }
  }
}
