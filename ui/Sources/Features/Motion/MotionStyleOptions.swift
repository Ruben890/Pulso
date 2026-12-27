import SwiftUI

struct MotionStyleOptions: View {
  @Binding var route: MotionRoute

  var body: some View {
    ForEach(MotionStyle.allCases, id: \.self) { style in
      let selected = style.matches(route)
      Button {
        style.apply(to: &route)
      } label: {
        HStack {
          VStack(alignment: .leading, spacing: 4) {
            Label(localized(style.rawValue), systemImage: style.icon).font(.headline)
            Text(localized(style.detail)).font(.caption).foregroundStyle(.secondary)
              .fixedSize(horizontal: false, vertical: true)
          }
          Spacer()
          Image(systemName: selected ? "checkmark.circle.fill" : "circle")
            .foregroundStyle(selected ? Color.accentColor : Color.secondary)
        }.padding(6).contentShape(Rectangle())
      }.buttonStyle(.bordered).accessibilityAddTraits(selected ? .isSelected : [])
    }
  }
}

extension MotionStyle {
  fileprivate var icon: String {
    switch self {
    case .balance: return "scalemass.fill"
    case .adventure: return "scope"
    }
  }

  fileprivate var detail: String {
    switch self {
    case .balance:
      return
        "Mario Party y minijuegos de equilibrio. Precisión de 20° y hasta 45° al borde."
    case .adventure:
      return
        "Super Mario Galaxy y otros juegos de aventura. Inclinación normal de 45° con el stick elegido."
    }
  }
}
