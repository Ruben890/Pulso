import SwiftUI

struct NintendoMotionButton: View {
  let pad: Pad
  let model: NintendoDevice
  let pads: [Pad]
  let games: [String]
  @AppStorage(JoyConGrouping.preference) private var paired = true
  @State private var open = false
  @State private var game = ""
  @State private var busy = false
  @State private var result = ""

  private func setMotion(_ enabled: Bool) {
    guard model.direct, pad.isBluetooth, let id = pad.connection, !busy else { return }
    busy = true
    result = ""
    Task {
      defer { busy = false }
      do {
        if enabled { _ = try await Bridge.run(DriverCommand.motion(.full, id)) }
        _ = try await Bridge.run(DriverCommand.motion(enabled ? .enable : .disable, id))
        result = localized(
          enabled ? LabMessage.imuEnabled.rawValue : LabMessage.imuDisabled.rawValue)
      } catch { result = localized(LabMessage.theControllerDidNotAcknowledgeTheCommand) }
    }
  }

  var body: some View {
    Button(MotionLabel.imu) { open = true }.popover(isPresented: $open) {
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized(LabMessage.nintendoMotion)).font(.headline)
          if model.direct && pad.isBluetooth && pad.connection != nil {
            HStack {
              Button(localized(LabMessage.enableImu)) { setMotion(true) }
              Button(localized(LabMessage.disableImu)) { setMotion(false) }
              if busy { ProgressView().controlSize(.small) }
            }.disabled(busy)
            if !result.isEmpty { Text(result).font(.caption) }
          }
          Divider()
          Text(localized(LabMessage.sdl3GameProfile)).font(.headline)
          Picker(localized(CommonMessage.application), selection: $game) {
            Text(localized(CommonMessage.defaultLabel)).tag("")
            ForEach(games, id: \.self) { path in
              Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
            }
          }
          let key = NintendoMotion.registration(pad, pads: pads, paired: paired)
          NintendoOptions(
            registration: key, game: game,
            combined: model.joyCon && paired && JoyConGrouping.available(pads)
          ).id(NintendoMotion.key(key, game: game))
          Text(localized(LabMessage.changesApplyTheNextTimeYouOpen)).font(
            .caption
          ).foregroundStyle(.secondary)
        }.padding()
      }.frame(width: 380, height: 490)
    }
  }
}

private struct NintendoOptions: View {
  let registration: String
  let game: String
  let combined: Bool
  @State private var profile = NintendoMotion()

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      if combined {
        Picker(localized(LabMessage.primarySensor), selection: $profile.left) {
          Text(LogicalController.left.title).tag(true)
          Text(LogicalController.right.title).tag(false)
        }.pickerStyle(.segmented)
      }
      ForEach(0..<3, id: \.self) { i in
        HStack {
          Text(MotionLabel.axes[i]).bold()
          Slider(
            value: Binding(
              get: { Double(profile.sensitivity[i]) }, set: { profile.sensitivity[i] = Int($0) }),
            in: 0...300, step: 5)
          Text(DisplayFormat.percent(profile.sensitivity[i])).monospacedDigit()
          Toggle(localized(LabMessage.invert), isOn: $profile.inverted[i])
        }
      }
      Slider(
        value: Binding(get: { Double(profile.smoothing) }, set: { profile.smoothing = Int($0) }),
        in: 0...95, step: 5
      ) {
        Text(
          localized(CommonMessage.smoothing) + DisplayFormat.space
            + DisplayFormat.percent(profile.smoothing))
      }
      Text(localized(LabMessage.holdAllSelectedSdlButtonsLeaveEmpty)).font(
        .caption)
      LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 8)) {
        ForEach(0..<32, id: \.self) { index in
          let mask = UInt32(1) << index
          Toggle(
            String(index),
            isOn: Binding(
              get: { profile.buttons & mask != 0 },
              set: { enabled in
                if enabled { profile.buttons |= mask } else { profile.buttons &= ~mask }
              })
          ).toggleStyle(.button)
        }
      }
      Button(localized(LabMessage.reset)) { profile = NintendoMotion() }
    }.onAppear { profile = NintendoMotion.load(registration, game: game) }
      .onChange(of: profile) {
        if profile != NintendoMotion.load(registration, game: game) {
          profile.save(registration, game: game)
        }
      }
  }
}
