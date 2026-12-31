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
            Label(style.title, systemImage: style.icon).font(.headline)
            Text(localized(style.detail)).font(.caption).foregroundStyle(.secondary)
              .fixedSize(horizontal: false, vertical: true)
          }
          Spacer()
          Image(
            systemName: selected
              ? SystemSymbol.checkmarkCircleFill.rawValue : SystemSymbol.circle.rawValue
          )
          .foregroundStyle(selected ? Color.accentColor : Color.secondary)
        }.padding(6).contentShape(Rectangle())
      }.buttonStyle(.bordered).accessibilityAddTraits(selected ? .isSelected : [])
    }
  }
}

extension MotionStyle {
  fileprivate var icon: String {
    switch self {
    case .balance: return SystemSymbol.scalemassFill.rawValue
    case .adventure: return SystemSymbol.scope.rawValue
    }
  }

  fileprivate var detail: String {
    switch self {
    case .balance:
      return
        MotionMessage.marioPartyAndBalanceMinigames20Precision.rawValue
    case .adventure:
      return
        MotionMessage.superMarioGalaxyAndOtherAdventureGames.rawValue
    }
  }
}
