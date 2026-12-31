import SwiftUI

struct ShortcutRecorder: View {
  @ObservedObject var lab: LabSession
  let pad: Pad
  @Binding var draft: ShortcutRule
  @Binding var recording: Bool
  @State private var token = UUID()
  @State private var ownsReader = false

  var body: some View {
    VStack(alignment: .leading) {
      Button {
        if lab.captureID == token {
          finish()
        } else {
          ownsReader = !lab.matches(pad)
          if ownsReader { lab.start(pad) }
          guard lab.matches(pad) else { return }
          draft.buttons = []
          var capture = ShortcutCapture()
          let binding = $draft
          lab.beginCapture(token) { buttons in
            var rule = binding.wrappedValue
            capture.record(buttons, into: &rule)
            if rule != binding.wrappedValue { binding.wrappedValue = rule }
          }
        }
      } label: {
        Label(
          localized(
            lab.captureID == token
              ? LabMessage.finishRecording.rawValue : LabMessage.recordButtons.rawValue),
          systemImage: SystemSymbol.recordCircle.rawValue)
      }.disabled(lab.captureID != nil && lab.captureID != token)
      if lab.captureID == token {
        Text(localized(LabMessage.buttonCaptureInstructions)).foregroundStyle(
          .secondary)
      } else if let failure = lab.failure {
        Text(failure).foregroundStyle(.orange)
      }
    }
    .onChange(of: lab.captureID) { recording = lab.captureID == token }
    .onDisappear { finish() }
    .onReceive(
      NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.willSleepNotification)
    ) { _ in finish() }
    .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification))
    { _ in finish() }
  }

  private func finish() {
    guard lab.captureID == token else { return }
    lab.endCapture()
    if ownsReader { lab.stop() }
    ownsReader = false
  }
}
