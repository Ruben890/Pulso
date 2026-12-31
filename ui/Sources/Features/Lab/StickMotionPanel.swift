import SwiftUI

struct StickMotionPanel: View {
  @ObservedObject var lab: LabSession
  let pad: Pad
  let games: [String]
  @State private var game = ""
  @State private var enabled = false

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 10) {
        Text(localized(LabMessage.stickMotion)).font(.headline)
        Text(localized(LabMessage.chooseAShortcutThatDoesNotInterfere))
          .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        Picker(localized(CommonMessage.application), selection: $game) {
          Text(localized(CommonMessage.defaultLabel)).tag("")
          ForEach(games, id: \.self) { path in
            Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
          }
        }
        Toggle(localized(LabMessage.enablePreview), isOn: $enabled)
        StickOptions(lab: lab, pad: pad, game: game, enabled: enabled).id(
          StickMotion.key(pad.sharedKey, game: game))
      }.padding().frame(width: 360)
    }.frame(width: 360, height: 480)
  }
}

private struct StickOptions: View {
  @ObservedObject var lab: LabSession
  let enabled: Bool
  let count: Int
  let canSend: Bool
  let canConsume: Bool
  @AppStorage private var saved: Data
  @State private var profile = StickMotion()

  init(lab: LabSession, pad: Pad, game: String, enabled: Bool) {
    self.lab = lab
    self.enabled = enabled
    count = min(10, pad.buttonCount)
    canConsume = pad.isBluetooth && pad.editable
    canSend = (pad.isBluetooth && pad.editable) || GameMotorPower.registry(pad) != nil
    let key = StickMotion.key(pad.sharedKey, game: game)
    _saved = AppStorage(wrappedValue: Data(), key)
  }

  var body: some View {
    Toggle(
      localized(CommonMessage.quadraticCurve),
      isOn: Binding(get: { profile.quadratic == true }, set: { profile.quadratic = $0 }))
    if canSend {
      Toggle(
        localized(LabMessage.sendAsGyroscopeWhenLaunchingWithSdl3),
        isOn: Binding(get: { profile.gameOutput == true }, set: { profile.gameOutput = $0 }))
      if profile.gameOutput == true {
        Toggle(
          localized(LabMessage.smoothMotionInGame),
          isOn: Binding(get: { profile.smoothOutput == true }, set: { profile.smoothOutput = $0 }))
        if canConsume {
          Toggle(
            localized(LabMessage.reserveStickHint),
            isOn: Binding(get: { profile.consumeStick == true }, set: { profile.consumeStick = $0 })
          )
        }
      }
      if profile.activation != 0 {
        Toggle(
          localized(LabMessage.toggleWhenPressingTheCombinationInGame),
          isOn: Binding(get: { profile.toggle == true }, set: { profile.toggle = $0 }))
      }
    }
    Picker(MotionLabel.stick, selection: $profile.stick) {
      Text(localized(CommonMessage.leftSide)).tag(StickMotion.Side.left)
      Text(localized(CommonMessage.rightSide)).tag(StickMotion.Side.right)
    }.pickerStyle(.segmented)
    HStack {
      Toggle(localized(CommonMessage.invertX), isOn: $profile.invertX)
      Toggle(localized(CommonMessage.invertY), isOn: $profile.invertY)
    }
    HStack {
      Text(localized(LabMessage.sensitivity) + DisplayFormat.space + MotionLabel.x)
      Slider(value: $profile.sensitivity, in: 30...720, step: 5)
        .accessibilityLabel(localized(LabMessage.sensitivity))
        .accessibilityValue(DisplayFormat.angularSpeed(Int(profile.sensitivity)))
      Text(DisplayFormat.angularSpeed(Int(profile.sensitivity)))
    }
    HStack {
      Text(localized(LabMessage.sensitivity) + DisplayFormat.space + MotionLabel.y)
      Slider(
        value: Binding(
          get: { profile.verticalSensitivity ?? profile.sensitivity },
          set: { profile.verticalSensitivity = $0 }), in: 30...720, step: 5
      )
      .accessibilityLabel(localized(LabMessage.sensitivity) + DisplayFormat.space + MotionLabel.y)
      Text(DisplayFormat.angularSpeed(Int(profile.verticalSensitivity ?? profile.sensitivity)))
    }
    HStack {
      Text(localized(CommonMessage.deadZone))
      Slider(value: $profile.deadzone, in: 0...0.8, step: 0.01)
        .accessibilityLabel(localized(CommonMessage.deadZone))
        .accessibilityValue(profile.deadzone.formatted(.percent.precision(.fractionLength(0))))
      Text(profile.deadzone, format: .percent.precision(.fractionLength(0)))
    }
    Menu(
      localized(LabMessage.holdButtons)
        + DisplayFormat.detailValue(profile.activation.nonzeroBitCount)
    ) {
      ForEach(0..<count, id: \.self) { index in
        Button {
          profile.activation ^= 1 << index
          if profile.activation == 0 { profile.toggle = false }
        } label: {
          if profile.activation & (1 << index) != 0 {
            Label(DisplayFormat.button(index), systemImage: SystemSymbol.checkmark.rawValue)
          } else {
            Text(DisplayFormat.button(index))
          }
        }
      }
    }
    Button(localized(CommonMessage.restore)) { profile = StickMotion() }
    let velocity = lab.sample.map { profile.velocity($0, enabled: enabled && lab.active) } ?? .zero
    Text(String(format: DisplayFormat.velocity, velocity.x, velocity.y))
      .monospacedDigit()
      .onAppear {
        if let initial = try? PreferenceData.decode(StickMotion.self, from: saved), initial.valid {
          profile = initial
        }
      }
      .onChange(of: profile) {
        if let value = try? PreferenceData.encode(profile) { saved = value }
      }
  }
}
