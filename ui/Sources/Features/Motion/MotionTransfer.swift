import SwiftUI

struct MotionTransfer: View {
  @Binding var route: MotionRoute
  @State private var candidate: MotionRoute?
  @State private var confirm = false
  @State private var invalid = false

  static func copy(_ text: String) {
    let board = NSPasteboard.general
    board.clearContents()
    board.setString(text, forType: .string)
  }

  var body: some View {
    Menu(localized("Transferir perfil")) {
      Button(localized("Copiar perfil DSU")) {
        if let text = MotionArchive.encode(route) { Self.copy(text) }
      }
      Button(localized("Pegar perfil DSU…")) {
        guard let text = NSPasteboard.general.string(forType: .string),
          let value = MotionArchive.decode(text)
        else {
          invalid = true
          return
        }
        candidate = value
        confirm = true
      }
    }.alert(localized("¿Reemplazar el perfil DSU?"), isPresented: $confirm) {
      Button(localized("Cancelar"), role: .cancel) {}
      Button(localized("Reemplazar"), role: .destructive) { if let candidate { route = candidate } }
    } message: {
      if let candidate {
        Text(
          localized(candidate.representation.rawValue) + " · "
            + candidate.gain.map { String(Int($0)) }.joined(separator: " / ") + " °/s")
      }
    }.alert(localized("Perfil DSU incompatible o dañado."), isPresented: $invalid) {
      Button(localized("Aceptar")) {}
    }
  }
}
