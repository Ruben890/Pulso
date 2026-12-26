import SwiftUI

struct AddControllerButton: View {
  let action: () -> Void
  @State private var hovering = false

  var body: some View {
    let outline = RoundedRectangle(cornerRadius: 16, style: .continuous)
    Button(action: action) {
      VStack(spacing: 10) {
        Image(systemName: "plus.circle")
          .font(.system(size: 32, weight: .medium))
          .accessibilityHidden(true)
        Text(localized("Añadir mando")).font(.title3.weight(.semibold))
      }
      .foregroundStyle(Color.accentColor)
      .frame(maxWidth: .infinity, minHeight: 150)
      .background(Color.accentColor.opacity(hovering ? 0.11 : 0.04), in: outline)
      .overlay {
        outline.strokeBorder(
          Color.accentColor.opacity(hovering ? 0.95 : 0.55),
          style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [6, 5]))
      }
      .contentShape(outline)
    }
    .buttonStyle(.plain)
    .onHover { hovering = $0 }
  }
}
