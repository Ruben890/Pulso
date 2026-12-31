import SwiftUI

struct StickPlot: View {
  let title: String
  let offset: Int
  let sample: LabSample?
  let radius: Int
  let compare: Bool

  var body: some View {
    let raw = sample?.raw ?? [0, 0, 0, 0]
    let axes = sample?.axes ?? [0, 0, 0, 0]
    VStack(spacing: 8) {
      Text(title).font(.headline)
      ZStack {
        Circle().fill(.black.opacity(0.14)).overlay(Circle().stroke(.secondary))
        Rectangle().fill(.secondary.opacity(0.4)).frame(height: 1)
        Rectangle().fill(.secondary.opacity(0.4)).frame(width: 1)
        Circle().fill(.secondary.opacity(0.20)).frame(width: Double(radius) * 1.6)
        if compare {
          Circle().stroke(.orange, lineWidth: 2).frame(width: 17, height: 17)
            .offset(StickPosition.offset(raw, at: offset, limit: 70))
        }
        Circle().fill(.mint).frame(width: 10, height: 10)
          .offset(StickPosition.offset(axes, at: offset, limit: 74))
      }.frame(width: 160, height: 160).padding(8)
      if compare {
        Text(localized(LabMessage.input) + DisplayFormat.inputPair(raw[offset], raw[offset + 1]))
          .foregroundStyle(
            .orange)
      }
      Text(localized(LabMessage.output, axes[offset], axes[offset + 1])).foregroundStyle(.mint)
      HStack {
        Text(localized(LabMessage.deadZone, radius)).foregroundStyle(.secondary)
        HelpIcon(.deadzone)
      }
    }.monospacedDigit().frame(maxWidth: .infinity)
  }
}
