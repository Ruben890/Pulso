import SwiftUI

struct AddControllerButton: View {
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Label(localized(CommonMessage.addController), systemImage: SystemSymbol.plus.rawValue)
    }.buttonStyle(.borderedProminent)
  }
}
