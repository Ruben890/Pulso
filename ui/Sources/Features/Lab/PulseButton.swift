import SwiftUI

struct PulseButton: View {
  let connection: String
  let direct: Bool
  var usbDevice: String? = nil
  var usbMotors: Int? = nil
  @State private var options = false
  @State private var capabilities: Int?
  @State private var low = 25.0
  @State private var high = 20.0
  @State private var left = 0.0
  @State private var right = 0.0
  @State private var duration = 150.0
  @State private var repeats = 1
  @State private var cancel: FileHandle?
  @State private var failed = false

  private var tool: URL {
    Bridge.bin.appendingPathComponent(
      direct || usbDevice != nil ? "controllerctl" : "pulso-haptics")
  }

  var body: some View {
    Button {
      options = true
    } label: {
      Label(localized("Probar vibración"), systemImage: "waveform")
    }
    .popover(isPresented: $options) {
      VStack(alignment: .leading, spacing: 12) {
        Text(localized("Probar vibración")).font(.headline)
        if let capabilities {
          if capabilities == 0 {
            Text(localized("Vibración no disponible"))
          } else {
            controls(capabilities)
          }
        } else {
          ProgressView().controlSize(.small)
        }
        if failed {
          Text(localized("El mando no aceptó la prueba de vibración.")).foregroundStyle(.orange)
        }
      }.padding().frame(width: 320)
        .task { await detect() }
        .onDisappear { stop() }
    }
    .onDisappear { stop() }
    .onReceive(
      NSWorkspace.shared.notificationCenter.publisher(
        for: NSWorkspace.willSleepNotification, object: nil)
    ) { _ in stop() }
  }

  @ViewBuilder
  private func controls(_ caps: Int) -> some View {
    Group {
      if caps & 1 != 0 {
        motor("Motor izquierdo", $low)
        motor("Motor derecho", $high)
      }
      if caps & 2 != 0 {
        motor("Gatillo izquierdo", $left)
        motor("Gatillo derecho", $right)
      }
      HStack {
        Text(localized("Duración"))
        Slider(value: $duration, in: 50...1000, step: 10)
        Text("\(Int(duration)) ms").monospacedDigit()
      }
      Stepper(localized("Pulsos") + " · \(repeats)", value: $repeats, in: 1...3)
    }.disabled(cancel != nil)
    if cancel != nil {
      Button(localized("Detener")) { stop() }.buttonStyle(.borderedProminent)
    } else {
      Button(localized("Probar vibración")) { play(caps) }
        .disabled((caps & 1 == 0 || low + high == 0) && left + right == 0)
        .buttonStyle(.borderedProminent)
    }
  }

  private func motor(_ title: String, _ binding: Binding<Double>) -> some View {
    HStack {
      Text(localized(title)).frame(width: 115, alignment: .leading)
      Slider(value: binding, in: 0...100, step: 1).accessibilityLabel(localized(title))
      Text("\(Int(binding.wrappedValue))%").monospacedDigit().frame(width: 45)
    }
  }

  private func detect() async {
    if let usbMotors {
      capabilities = usbMotors
      return
    }
    if direct {
      capabilities = 3
      return
    }
    capabilities = nil
    let data = try? await Bridge.run([connection], tool: tool)
    guard !Task.isCancelled else { return }
    capabilities = data.flatMap { Int(String(decoding: $0, as: UTF8.self)) } ?? 0
  }

  private func stop() {
    try? cancel?.close()
  }

  private func play(_ caps: Int) {
    guard cancel == nil else { return }
    failed = false
    let process = Process()
    let input = Pipe()
    process.executableURL = tool
    let values = [caps & 1 == 0 ? 0 : low, caps & 1 == 0 ? 0 : high, left, right, duration]
    let parameters = [connection] + values.map { String(Int($0)) } + [String(repeats)]
    if let usbDevice {
      process.arguments = ["usb-pulse"] + parameters + ["--device", usbDevice]
    } else {
      process.arguments = (direct ? ["bluetooth", "pulse"] : []) + parameters
    }
    process.standardInput = input
    process.terminationHandler = { child in
      DispatchQueue.main.async {
        cancel = nil
        failed = child.terminationStatus != 0
      }
    }
    do {
      cancel = input.fileHandleForWriting
      try process.run()
    } catch {
      cancel = nil
      failed = true
    }
  }
}
