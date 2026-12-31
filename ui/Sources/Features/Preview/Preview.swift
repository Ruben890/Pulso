import SwiftUI

struct Preview: View {
  let pad: Pad
  let focus: Int
  @State private var angle = Angle.front

  var body: some View {
    VStack(spacing: 10) {
      Picker(localized(CommonMessage.view), selection: $angle) {
        ForEach(Angle.allCases, id: \.self) { Text(localized($0.rawValue)) }
      }.labelsHidden().pickerStyle(.segmented).frame(maxWidth: 310)
      AngleImage(pad: pad, angle: angle, focus: focus).id(angle)
    }.onChange(of: focus) { angle = [4, 5].contains(focus) ? .top : .front }
  }
}
