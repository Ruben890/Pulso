import SwiftUI

enum MotionPalette {
  static let axes: [Color] = [.red, .green, .blue]
  static let labels = ["X", "Y", "Z"]
}

extension View {
  func motionCard() -> some View {
    background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
      .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.primary.opacity(0.12)))
  }
}

struct MotionReadout: View {
  let title: String
  let vector: SIMD3<Double>?

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      Text(title).font(.headline)
      HStack(spacing: 0) {
        ForEach(0..<3, id: \.self) { i in
          if i != 0 { Divider().frame(height: 42) }
          VStack(spacing: 4) {
            Text(MotionPalette.labels[i]).bold().foregroundStyle(MotionPalette.axes[i])
            Text(vector.map { String(format: "%.2f", $0[i]) } ?? "—")
              .font(.system(size: 24, weight: .semibold, design: .rounded)).monospacedDigit()
              .minimumScaleFactor(0.55).lineLimit(1)
          }.frame(maxWidth: .infinity)
        }
      }
    }.padding(16).frame(maxHeight: .infinity).motionCard()
  }
}
