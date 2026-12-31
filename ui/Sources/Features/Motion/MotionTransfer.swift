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
    Menu(localized(MotionMessage.transferProfile)) {
      Button(localized(MotionMessage.copyDsuProfile)) {
        if let text = MotionArchive.encode(route) { Self.copy(text) }
      }
      Button(localized(MotionMessage.pasteDsuProfile)) {
        guard let text = NSPasteboard.general.string(forType: .string),
          let value = MotionArchive.decode(text)
        else {
          invalid = true
          return
        }
        candidate = value
        confirm = true
      }
    }.alert(localized(MotionMessage.replaceDsuProfileQuestion), isPresented: $confirm) {
      Button(localized(CommonMessage.cancel), role: .cancel) {}
      Button(localized(CommonMessage.replace), role: .destructive) {
        if let candidate { route = candidate }
      }
    } message: {
      if let candidate {
        Text(
          candidate.representation.title + " · "
            + candidate.gain.map { String(Int($0)) }.joined(separator: " / ") + DisplayFormat.space
            + MotionLabel.angularUnit)
      }
    }.alert(localized(MotionMessage.invalidOrIncompatibleDsuProfile), isPresented: $invalid) {
      Button(localized(CommonMessage.ok)) {}
    }
  }
}
