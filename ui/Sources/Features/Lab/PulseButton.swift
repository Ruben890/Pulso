import SwiftUI

struct PulseButton: View {
  let connection: String
  @State private var running = false
  @State private var failed = false

  var body: some View {
    Button {
      Task { await pulse() }
    } label: {
      Label(localized("Probar vibración"), systemImage: "waveform")
    }
    .disabled(running)
    .alert(localized("El mando no aceptó la prueba de vibración."), isPresented: $failed) {}
  }

  @MainActor
  private func pulse() async {
    guard !running else { return }
    running = true
    defer { running = false }
    do {
      _ = try await Bridge.run(["bluetooth", "pulse", connection])
    } catch {
      failed = true
    }
  }
}
