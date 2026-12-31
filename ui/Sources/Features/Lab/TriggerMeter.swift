import SwiftUI

struct TriggerMeter: View {
  let index: Int
  let raw: Int
  let output: Int
  let compare: Bool

  var body: some View {
    let name = index == 0 ? localized(LabMessage.leftTrigger) : localized(LabMessage.rightTrigger)
    let percent = Int((Double(output) * 100 / 1023).rounded())
    VStack(alignment: .leading, spacing: 5) {
      HStack {
        Text(name)
        Spacer()
        if compare {
          Text(localized(LabMessage.input) + DisplayFormat.space + String(raw)).font(.caption)
            .foregroundStyle(.orange)
        }
        Text(DisplayFormat.spacedPercent(percent)).monospacedDigit()
      }
      GeometryReader { geo in
        ZStack(alignment: .leading) {
          Capsule().fill(.quaternary)
          if output > 0 {
            Rectangle().fill(.mint).frame(width: geo.size.width * Double(output) / 1023)
          }
        }.clipShape(Capsule())
      }.frame(height: 7)
    }.transaction { $0.animation = nil }
  }
}
