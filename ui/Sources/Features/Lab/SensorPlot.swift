import SwiftUI

struct SensorPlot: View {
  let trace: MotionTrace
  let angular: Bool

  var body: some View {
    let points = trace.points
    let values = points.map { angular ? $0.gyro : $0.acceleration }
    let maximum = values.reduce(angular ? 30.0 : 1.5) {
      max($0, max(abs($1.x), abs($1.y), abs($1.z)))
    }
    VStack(spacing: 12) {
      HStack {
        Text(
          localized(
            angular ? CommonMessage.gyroscope.rawValue : CommonMessage.acceleration.rawValue)
            + MotionLabel.unit(angular)
        )
        .font(.headline)
        Spacer()
        ForEach(0..<3, id: \.self) { i in
          Capsule().fill(MotionPalette.axes[i]).frame(width: 13, height: 3)
          Text(MotionPalette.labels[i]).font(.caption)
        }
      }
      HStack(spacing: 8) {
        VStack(alignment: .trailing) {
          Text(String(format: DisplayFormat.oneDecimal, maximum))
          Spacer()
          Text(DisplayFormat.zero)
          Spacer()
          Text(String(format: DisplayFormat.oneDecimal, -maximum))
        }.font(.caption2).monospacedDigit().foregroundStyle(.secondary)
        Canvas { context, size in
          var grid = Path()
          for i in 0...6 {
            let x = size.width * CGFloat(i) / 6
            grid.move(to: CGPoint(x: x, y: 0))
            grid.addLine(to: CGPoint(x: x, y: size.height))
          }
          for i in 0...4 {
            let y = size.height * CGFloat(i) / 4
            grid.move(to: CGPoint(x: 0, y: y))
            grid.addLine(to: CGPoint(x: size.width, y: y))
          }
          context.stroke(grid, with: .color(.secondary.opacity(0.26)), lineWidth: 0.7)
          guard let last = points.last else { return }
          for axis in 0..<3 {
            var line = Path()
            for i in values.indices {
              let age = Double(last.milliseconds - points[i].milliseconds)
              let pt = CGPoint(
                x: size.width * (1 - age / 6000),
                y: size.height * (1 - values[i][axis] / maximum) / 2)
              if i == 0 { line.move(to: pt) } else { line.addLine(to: pt) }
            }
            context.stroke(line, with: .color(MotionPalette.axes[axis]), lineWidth: 1.7)
          }
        }.clipped()
      }
      HStack {
        Text(DisplayFormat.secondsAgo(6))
        Spacer()
        Text(DisplayFormat.secondsAgo(4))
        Spacer()
        Text(DisplayFormat.secondsAgo(2))
        Spacer()
        Text(DisplayFormat.secondsAgo(0))
      }.padding(.leading, 35).font(.caption2).foregroundStyle(.secondary)
    }.padding(14).motionCard()
  }
}
