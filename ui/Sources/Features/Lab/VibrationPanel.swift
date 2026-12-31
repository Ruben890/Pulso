import SwiftUI

struct VibrationPanel: View {
  @EnvironmentObject private var hub: Hub
  @Environment(\.dismiss) private var dismiss
  let pad: Pad
  @ObservedObject var lab: LabSession
  @State var draft: Settings
  @State var pattern: VibrationPattern
  @State private var capabilities: Int?
  @State private var cancel: VibrationSession?
  @State private var sonyOutput = false
  @State private var native: NativeVibration?
  @State private var playback: Task<Void, Never>?
  private var playing: Bool { cancel != nil || playback != nil }
  @State private var failed = false

  private var direct: Bool { pad.isBluetooth && pad.hid?.pulseAvailable == 1 }
  private var registry: String? {
    if pad.isBluetooth || pad.usbMotors != nil { return pad.connection }
    return pad.hapticRegistry
  }
  private var tool: URL {
    Bridge.bin.appendingPathComponent(
      direct || sonyOutput || pad.usbMotors != nil
        ? DriverCommand.executable : DriverCommand.haptics)
  }

  var body: some View {
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        VStack(alignment: .leading, spacing: 4) {
          Text(localized(LabMessage.vibration)).font(.title.bold())
          Text(pad.title + " · " + (hub.profiles.activeName ?? localized(CommonMessage.primary)))
            .lineLimit(2)
            .foregroundStyle(.secondary)
        }
        Spacer()
        Toggle(
          localized(LabMessage.vibration),
          isOn: Binding(
            get: { draft.vibrationEnabled ?? true },
            set: {
              draft.vibrationEnabled = $0
              stop()
            })
        ).labelsHidden().toggleStyle(.switch)
          .accessibilityLabel(localized(LabMessage.vibration))
          .disabled(capabilities.map { $0 & 1 == 0 } ?? true)
      }
      if let caps = capabilities {
        if caps & 1 == 0 {
          Text(localized(LabMessage.vibrationUnavailable))
        } else {
          editor(caps)
          if draft.motorPower == 0 {
            Text(localized(LabMessage.vibrationIsDisabledInTheActiveProfile)).foregroundStyle(
              .secondary)
          } else if pad.usbMotors != nil && (lab.active || lab.starting) {
            HStack {
              Text(localized(LabMessage.stopInputCaptureToTestUsbVibration))
              Button(localized(LabMessage.stopInputCapture)) { lab.stop() }
            }
          } else if playing {
            Button(localized(CommonMessage.stop)) { stop() }.buttonStyle(.borderedProminent)
          } else {
            Button(localized(LabMessage.testVibration)) { play(caps) }
              .disabled(!pattern.levels(draft, capabilities: caps).contains(where: { $0 > 0 }))
          }
        }
      } else {
        ProgressView().controlSize(.small)
      }
      if failed {
        Text(localized(LabMessage.theControllerDidNotAcceptTheVibration)).foregroundStyle(.orange)
      }
      Notice()
      Divider()
      HStack {
        Button(localized(CommonMessage.restore)) {
          pattern = VibrationPattern()
          draft.vibrationEnabled = true
          draft.vibrationStrength = 100
        }.disabled(playing || capabilities.map { $0 & 1 == 0 } ?? true)
        Spacer()
        Button(localized(CommonMessage.cancel)) {
          stop()
          dismiss()
        }.keyboardShortcut(.cancelAction)
        Button(localized(LabMessage.saveToProfile)) {
          var next = hub.settings
          next.vibrationPattern = pattern
          next.vibrationEnabled = draft.vibrationEnabled
          next.vibrationStrength = draft.vibrationStrength
          hub.save(next, profiles: hub.profiles)
          if hub.settings == next { dismiss() }
        }.buttonStyle(.borderedProminent).disabled(
          playing || hub.saving || hub.invalid || pad.id != hub.pad.id || capabilities == nil
            || (capabilities ?? 0) & 1 == 0)
      }
    }.padding(24).frame(width: 720)
      .task(id: registry) { await detect() }
      .onDisappear { stop() }
      .onReceive(
        NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.willSleepNotification)
      ) { _ in stop() }
  }

  private func editor(_ caps: Int) -> some View {
    VStack(alignment: .leading, spacing: 14) {
      HStack {
        Text(localized(LabMessage.strength)).font(.headline)
        Slider(
          value: Binding(
            get: { Double(draft.vibrationStrength ?? 100) },
            set: { draft.vibrationStrength = Int($0) }), in: 1...100, step: 1
        )
        .accessibilityLabel(localized(LabMessage.strength))
        .accessibilityValue(DisplayFormat.percent(draft.vibrationStrength ?? 100))
        Text(DisplayFormat.percent(draft.vibrationStrength ?? 100)).monospacedDigit().frame(
          width: 45)
      }
      Text(localized(LabMessage.testPattern)).font(.headline)
      HStack {
        ForEach(VibrationPreset.allCases, id: \.self) { preset in
          let option = preset.pattern
          Button {
            pattern = option
          } label: {
            HStack(spacing: 4) {
              if pattern == option {
                Image(systemName: SystemSymbol.checkmarkCircleFill.rawValue).foregroundStyle(
                  Color.accentColor)
              }
              Text(preset.title)
            }.frame(maxWidth: .infinity)
          }.accessibilityAddTraits(pattern == option ? .isSelected : [])
        }
      }
      HStack(alignment: .top, spacing: 24) {
        VStack(spacing: 14) {
          motor(LabMessage.leftMotor.rawValue, $pattern.low)
          motor(LabMessage.rightMotor.rawValue, $pattern.high)
          Divider()
          HStack {
            Text(localized(CommonMessage.duration))
            Slider(
              value: Binding(
                get: { Double(pattern.duration) }, set: { pattern.duration = Int($0) }),
              in: 50...1000, step: 10
            )
            .accessibilityLabel(localized(CommonMessage.duration))
            .accessibilityValue(DisplayFormat.milliseconds(pattern.duration))
            Text(DisplayFormat.milliseconds(pattern.duration)).monospacedDigit()
          }
          Stepper(
            localized(LabMessage.pulses) + DisplayFormat.detailValue(pattern.repeats),
            value: $pattern.repeats,
            in: 1...3)
          Text(
            localized(
              LabMessage.chooseATestPatternCompatibleGamesUse
            )
          ).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        VibrationChart(
          pattern: pattern, levels: pattern.levels(draft, capabilities: caps)
        ).frame(width: 280)
      }
    }.disabled(playing || draft.motorPower == 0)
  }

  private func motor(_ title: String, _ binding: Binding<Int>) -> some View {
    HStack {
      Text(localized(title)).frame(width: 120, alignment: .leading)
      Slider(
        value: Binding(
          get: { Double(binding.wrappedValue) }, set: { binding.wrappedValue = Int($0) }),
        in: 0...100, step: 1
      ).accessibilityLabel(localized(title))
        .accessibilityValue(DisplayFormat.percent(binding.wrappedValue))
      Text(DisplayFormat.percent(binding.wrappedValue)).monospacedDigit().frame(
        width: 45, alignment: .trailing)
    }
  }

  private func detect() async {
    stop()
    native = nil
    sonyOutput = false
    guard let registry, !pad.isOffline else {
      capabilities = 0
      return
    }
    if let motors = pad.usbMotors {
      capabilities = motors
      return
    }
    if direct {
      capabilities = 3
      return
    }
    let data = try? await Bridge.run([registry], tool: tool)
    guard !Task.isCancelled else { return }
    let detected = data.flatMap { Int(String(decoding: $0, as: UTF8.self)) }
    if detected == 0 {
      native = NativeVibration(pad: pad, inventory: hub.detected, token: registry)
    }
    if detected == 0 && native == nil && pad.vid == 0x054c {
      let probe = try? await Bridge.run(
        DriverCommand.sonyPulse + [registry],
        tool: Bridge.bin.appendingPathComponent(DriverCommand.executable)
      )
      guard !Task.isCancelled else { return }
      sonyOutput = probe == Data(DriverProtocol.enabled.utf8)
    }
    capabilities = native == nil && !sonyOutput ? (detected ?? 0) : 1
  }

  private func stop() {
    playback?.cancel()
    native?.stop()
    cancel?.cancel()
  }

  private func play(_ caps: Int) {
    guard let connection = registry, !playing, pattern.valid, draft.motorPower > 0 else {
      return
    }
    failed = false
    if let native {
      playback = Task { @MainActor in
        defer { playback = nil }
        do {
          try Task.checkCancellation()
          try await native.play(pattern, settings: draft)
        } catch {
          failed = !Task.isCancelled
        }
      }
      return
    }
    let arguments: [String]
    let parameters =
      [connection] + pattern.levels(draft, capabilities: caps).map(String.init) + [
        String(pattern.duration), String(pattern.repeats),
      ]
    if sonyOutput {
      arguments = DriverCommand.sonyPulse + parameters
    } else if pad.usbMotors != nil {
      arguments = DriverCommand.usbPulse(parameters, pad.id)
    } else {
      arguments = (direct ? DriverCommand.bluetoothPulse : []) + parameters
    }
    do {
      let session = VibrationSession()
      cancel = session
      try session.start(tool: tool, arguments: arguments) { succeeded in
        cancel = nil
        failed = !succeeded
      }
    } catch {
      cancel = nil
      failed = true
    }
  }
}
