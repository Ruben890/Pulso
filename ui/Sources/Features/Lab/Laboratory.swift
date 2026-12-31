import SwiftUI

struct Laboratory: View {
  @EnvironmentObject var hub: Hub
  @ObservedObject var lab: LabSession
  let pad: Pad
  @State private var previewMotion = false
  @State private var showTriggers = false
  @State private var compare = false
  @AppStorage var icon: String

  init(pad: Pad, lab: LabSession) {
    self.pad = pad
    self.lab = lab
    _icon = AppStorage(
      wrappedValue: pad.defaultGlyph.rawValue,
      AppearanceStore(pad: pad, angle: .front).prefix + ArtworkField.icon.rawValue)
  }

  private var idleText: String {
    pad.needsGameController && lab.active
      ? localized(LabMessage.macosInput) : localized(LabMessage.noRecentActivity)
  }

  var body: some View {
    let c = lab.coverage
    let value = lab.sample
    let names = (Glyph(rawValue: icon) ?? pad.defaultGlyph).buttons
    let displayedButtons =
      Array(0..<pad.buttonCount)
      + Settings.observedExtraButtons(c.buttons).filter { $0 >= pad.buttonCount }
    VStack(alignment: .leading, spacing: 16) {
      HStack {
        VStack(alignment: .leading) {
          Text(localized(LabMessage.controllerLab)).font(.title.bold())
          Text(pad.title).foregroundStyle(.secondary)
        }
        Spacer()
        VStack(alignment: .trailing, spacing: 3) {
          Text(
            pad.needsGameController || c.rate == 0 || !lab.active
              ? idleText
              : DisplayFormat.rate(c.rate) + DisplayFormat.rateSeparator
                + String(format: localized(LabMessage.msBetweenReports), c.interval)
          )
          .monospacedDigit()
          if !pad.needsGameController, lab.active, let jitter = c.jitter {
            Text(String(format: localized(LabMessage.jitterMs), jitter))
              .font(.caption).monospacedDigit().foregroundStyle(.secondary)
          }
        }
        HelpIcon(.rate)
        Button(localized(CommonMessage.gyroscope)) { hub.showGyroscope() }
        Button(MotionLabel.dsu) { hub.showDSU() }.disabled(!hub.active)
        Button(lab.actionTitle) {
          if lab.active { lab.stop() } else { lab.start(pad) }
        }.buttonStyle(.borderedProminent).disabled(!hub.active || hub.saving || lab.starting)
      }
      Divider()
      HStack(spacing: 16) {
        ForEach(0..<2, id: \.self) { i in
          StickPlot(
            title: i == 0 ? localized(CommonMessage.leftSide) : localized(CommonMessage.rightSide),
            offset: i * 2,
            sample: value,
            radius: hub.settings.percent[i], compare: compare)
        }
        Divider()
        VStack(alignment: .leading, spacing: 12) {
          HStack {
            Text(localized(LabMessage.buttons, c.buttons.nonzeroBitCount, displayedButtons.count))
              .font(.headline)
            if !pad.rearControls.isEmpty || !Settings.observedExtraButtons(c.buttons).isEmpty {
              RearControlPreview(pad: pad, lab: lab)
            }
            ExtraButtonMenu(pad: pad, mask: c.buttons)
            ShortcutEditor(
              pad: pad, buttons: displayedButtons, names: names,
              store: ShortcutStore(pad: pad, profile: hub.profiles.activeName)
            )
            .id(ShortcutStore(pad: pad, profile: hub.profiles.activeName).key)
          }
          ScrollView {
            LazyVGrid(
              columns: Array(
                repeating: GridItem(.flexible(), spacing: 6), count: pad.buttonCount == 10 ? 2 : 3)
            ) {
              ForEach(displayedButtons, id: \.self) { i in
                let pressed = compare && (value?.buttons ?? 0) & (1 << i) != 0
                let tested = c.buttons & (1 << i) != 0
                let mapped = (value?.mapped ?? 0) & (1 << i) != 0
                HStack(spacing: 3) {
                  if tested {
                    Image(systemName: SystemSymbol.checkmark.rawValue).font(.caption2.bold())
                  }
                  Text(pad.inputTitle(i, legends: names)).lineLimit(1).help(
                    pad.inputTitle(i, legends: names))
                }
                .frame(maxWidth: .infinity).padding(.vertical, 4)
                .background(
                  mapped ? Color.mint : Color.secondary.opacity(0.12),
                  in: RoundedRectangle(cornerRadius: 7)
                )
                .foregroundStyle(mapped ? Color.black : .primary)
                .overlay(
                  RoundedRectangle(cornerRadius: 7).stroke(
                    pressed ? Color.orange : .clear, lineWidth: 2))
              }
            }
          }.frame(maxHeight: 180)
          Text(
            localized(LabMessage.dPadText)
              + ["↑", "↗", "→", "↘", "↓", "↙", "←", "↖", "—"][value?.hat ?? 8]
              + DisplayFormat.directions(c.directions.count)
          ).font(.headline)
          ForEach(0..<2, id: \.self) { i in
            let raw = value?.triggers[i] ?? 0
            let v = TriggerCurve.output(
              raw, index: i, values: hub.settings.triggerCurve ?? TriggerCurve.standard,
              left: value?.triggers[0] ?? 0)
            TriggerMeter(index: i, raw: raw, output: v, compare: compare)
          }
        }.frame(width: 275)
      }.frame(height: 310)
      Divider()
      HStack {
        Text(
          localized(LabMessage.travel8Extremes2Triggers, c.travel.count, c.triggers.count))
        Spacer()
        if let model = NintendoDevice(pad) {
          NintendoMotionButton(
            pad: pad, model: model, pads: hub.detected, games: hub.apps.favorites)
        } else if value?.sensors?.hasMotion != true {
          Button {
            previewMotion = true
          } label: {
            Image(systemName: SystemSymbol.move3d.rawValue)
          }.help(localized(LabMessage.stickMotion))
            .accessibilityLabel(localized(LabMessage.stickMotion))
            .popover(isPresented: $previewMotion) {
              StickMotionPanel(lab: lab, pad: pad, games: hub.apps.favorites)
            }
        }
        HelpIcon(.coverage)
        FeedbackControls(pad: pad)
        ProfileVibration()
        Button(localized(LabMessage.triggers)) { showTriggers = true }.disabled(!hub.active)
        Button(localized(LabMessage.checkCenter)) { lab.center() }.disabled(
          !lab.active || value == nil)
        Button(localized(LabMessage.reportIssue)) {
          lab.result(.reportedFailure)
          lab.stop()
        }.disabled(!lab.active)
      }
      Text(
        lab.message.isEmpty
          ? localized(
            LabMessage.testInstructions
          )
          : lab.message
      )
      .foregroundStyle(lab.failure == nil ? Color.secondary : .orange).fixedSize(
        horizontal: false, vertical: true)
      HStack {
        HelpIcon(.input)
        Toggle(localized(LabMessage.compareInput), isOn: $compare).toggleStyle(.switch)
        Text(
          compare
            ? localized(LabMessage.orangeOriginalInputGreenCorrectedOutput)
            : localized(LabMessage.greenProfileOutput))
        Spacer()
        Text(localized(LabMessage.compatibleAppsCanKeepUsingThisController))
      }.font(.caption).foregroundStyle(.secondary)
    }.padding(24).frame(minWidth: 810, minHeight: 570)
      .sheet(isPresented: $showTriggers) {
        TriggerPanel(lab: lab, values: hub.settings.triggerCurve ?? TriggerCurve.standard)
          .environmentObject(hub)
      }
  }
}
