import SwiftUI

struct VibrationChart: View {
  let pattern: VibrationPattern
  let levels: [Int]
  let caps: Int
  private let labels = ["Motor izquierdo", "Motor derecho", "Gatillo izquierdo", "Gatillo derecho"]
  private let colors: [Color] = [.blue, .mint, .orange, .purple]

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(localized("Salida prevista")).font(.headline)
      ForEach(0..<4, id: \.self) { index in
        if caps & (index < 2 ? 1 : 2) != 0 {
          HStack {
            Text(localized(labels[index]))
            Spacer()
            Text("\(levels[index])%").monospacedDigit()
          }.font(.caption)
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
      }
      HStack {
        Text("0 ms")
        Spacer()
        Text("\(pattern.elapsed) ms")
      }.font(.caption).monospacedDigit().foregroundStyle(.secondary)
      Text(localized("Porcentaje tras aplicar la potencia del perfil.")).font(.caption)
        .foregroundStyle(.secondary)
    }.padding(14).background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 12))
  }
}
