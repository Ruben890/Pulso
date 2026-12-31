import SwiftUI

struct VibrationChart: View {
  let pattern: VibrationPattern
  let levels: [Int]
  private let labels = [LabMessage.leftMotor.rawValue, LabMessage.rightMotor.rawValue]
  private let colors: [Color] = [.blue, .mint]

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(localized(LabMessage.expectedOutput)).font(.headline)
      ForEach(labels.indices, id: \.self) { index in
        HStack {
          Text(localized(labels[index]))
          Spacer()
          Text(DisplayFormat.percent(levels[index])).monospacedDigit()
        }.font(.caption).accessibilityElement(children: .combine)
        GeometryReader { geometry in
          let unit = geometry.size.width / CGFloat(pattern.elapsed)
          ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 4).fill(Color.secondary.opacity(0.10))
            ForEach(0..<pattern.repeats, id: \.self) { pulse in
              RoundedRectangle(cornerRadius: 3)
                .fill(colors[index].gradient)
                .frame(
                  width: unit * CGFloat(pattern.duration),
                  height: geometry.size.height * CGFloat(levels[index]) / 100
                )
                .offset(x: unit * CGFloat(pulse * (pattern.duration + 100)))
            }
          }
        }.frame(height: 26).accessibilityHidden(true)
      }
      HStack {
        Text(DisplayFormat.milliseconds(0))
        Spacer()
        Text(DisplayFormat.milliseconds(pattern.elapsed))
      }.font(.caption).monospacedDigit().foregroundStyle(.secondary)
      Text(localized(LabMessage.percentageAfterApplyingProfileStrength)).font(.caption)
        .foregroundStyle(.secondary)
    }.padding(14).background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 12))
  }
}
