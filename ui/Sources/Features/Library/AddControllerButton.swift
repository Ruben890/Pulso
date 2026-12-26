import SwiftUI

struct AddControllerButton: View {
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      Label(localized("Añadir mando"), systemImage: "plus")
    }.buttonStyle(.borderedProminent)
  }
}
