import SwiftUI

struct SensorScreen: View {
  @EnvironmentObject private var hub: Hub
  @ObservedObject var lab: LabSession
  let pad: Pad
  @StateObject private var preview = SensorPreview()
  @State private var route = MotionRoute()
  @State private var stick = PreviewStick.automatic

  var body: some View {
    VStack(alignment: .leading, spacing: 14) {
      header
      controls
      HStack(spacing: 14) {
        ControllerStage(pose: preview.pose, shake: displacement)
          .motionCard()
        VStack(spacing: 12) {
          MotionReadout(
            title: localized(CommonMessage.gyroscope) + MotionLabel.unit(true),
            vector: preview.reading?.gyro)
          MotionReadout(
            title: localized(CommonMessage.acceleration) + MotionLabel.unit(false),
            vector: preview.reading?.acceleration)
        }.frame(width: 340)
      }.frame(minHeight: 250, maxHeight: .infinity)
      HStack(spacing: 14) {
        SensorPlot(trace: preview.trace, angular: true)
        SensorPlot(trace: preview.trace, angular: false)
        GestureTestsPanel(preview: preview, route: route, recenter: recenter).frame(width: 292)
      }.frame(height: 214)
      footer
    }.padding(22).frame(minWidth: 1000, idealWidth: 1080, minHeight: 680, idealHeight: 720)
      .onAppear {
        route = MotionRoute.load(pad.sharedKey, game: "")
        route.source = .automatic
        route.gate = 0
      }
      .onChange(of: stick) { preview.reset() }
      .onChange(of: route.source) { preview.reset() }
      .onChange(of: lab.active) { preview.reset() }
      .task {
        while !Task.isCancelled {
          if lab.active, let sample = lab.motionSample {
            var local = route
            local.right = stick.rightHand(sample.raw)
            preview.update(sample, route: local)
          }
          do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
        }
      }
  }

  private var displacement: Double {
    guard !preview.physical, route.source != .hybrid, let reading = preview.reading else {
      return 0
    }
    return max(-30, min(30, (reading.acceleration.x - preview.pose.gravity.x) * 22))
  }

  private var header: some View {
    HStack(spacing: 12) {
      VStack(alignment: .leading, spacing: 4) {
        Text(localized(LabMessage.motionTest)).font(.largeTitle.bold())
        Text(pad.title).foregroundStyle(.secondary).lineLimit(1)
      }
      Spacer()
      if let model = NintendoDevice(pad) {
        NintendoMotionButton(pad: pad, model: model, pads: hub.detected, games: hub.apps.favorites)
      }
      Button(localized(CommonMessage.recenter), action: recenter).disabled(preview.reading == nil)
      Button {
        if lab.active { lab.stop() } else { lab.start(pad) }
      } label: {
        Label(
          lab.actionTitle,
          systemImage: lab.active ? SystemSymbol.stopFill.rawValue : SystemSymbol.playFill.rawValue)
      }.buttonStyle(.borderedProminent).disabled(!hub.active || hub.saving || lab.starting)
    }.controlSize(.large)
  }

  private var controls: some View {
    HStack(spacing: 14) {
      Picker(localized(CommonMessage.source), selection: $route.source) {
        Text(localized(CommonMessage.automatic)).tag(MotionMode.automatic)
        Text(localized(LabMessage.physical)).tag(MotionMode.physical)
        Text(localized(LabMessage.virtual)).tag(MotionMode.stick)
        Text(localized(CommonMessage.hybrid)).tag(MotionMode.hybrid)
      }.labelsHidden().pickerStyle(.segmented).frame(width: 345)
      if preview.physical {
        Button(localized(LabMessage.calibrateGyroscope)) { lab.calibrateGyro() }
        Button(localized(LabMessage.reset)) { lab.resetGyro() }
      } else if route.source != .physical {
        Picker(MotionLabel.stick, selection: $stick) {
          Text(localized(LabMessage.both)).tag(PreviewStick.automatic)
          Text(localized(CommonMessage.leftSide)).tag(PreviewStick.left)
          Text(localized(CommonMessage.rightSide)).tag(PreviewStick.right)
        }.frame(width: 160)
      }
      Spacer()
      SensorServerStatus(server: hub.motionServer, pad: pad) { hub.showDSU() }.disabled(!hub.active)
    }
  }

  private var footer: some View {
    HStack {
      if let failure = lab.failure {
        Text(failure).foregroundStyle(.orange)
      } else if !lab.active {
        Text(localized(LabMessage.startTheTestAndMoveTheController))
      } else if route.source == .physical && !preview.physical {
        Text(localized(LabMessage.noSensorDataTryAutomaticOrEnable))
      } else if preview.physical {
        Text(localized(CommonMessage.physicalSensor))
        Text(lab.gyroStatus)
      } else {
        Text(
          localized(
            route.source == .hybrid
              ? CommonMessage.hybrid.rawValue : LabMessage.virtualGyroscope.rawValue))
      }
      if let reading = preview.reading {
        if let battery = reading.battery { Text(DisplayFormat.percent(battery)) }
        if let touch = reading.touch {
          Text(localized(LabMessage.touch) + DisplayFormat.space + DisplayFormat.touch(touch))
        }
        if let touch = reading.secondTouch { Text(DisplayFormat.secondTouch(touch)) }
      }
      Spacer()
      Text(
        localized(LabMessage.tilt) + String(format: DisplayFormat.tilt, preview.pitch, preview.roll)
      )
      if let sample = lab.motionSample, sample.raw.count >= 4, lab.active {
        Text(String(format: DisplayFormat.sticks, level(sample.raw, 0), level(sample.raw, 2)))
      }
    }.monospacedDigit().font(.callout).foregroundStyle(.secondary)
  }

  private func level(_ axes: [Int], _ offset: Int) -> Double {
    min(100, hypot(Double(axes[offset]), Double(axes[offset + 1])) / 327.68)
  }

  private func recenter() {
    if preview.physical { lab.recenter() }
    preview.reset()
  }
}

private struct SensorServerStatus: View {
  @ObservedObject var server: MotionServer
  let pad: Pad
  let open: () -> Void

  var body: some View {
    TimelineView(.periodic(from: .now, by: 1)) { _ in
      Button(action: open) {
        HStack {
          Circle().fill(server.running ? Color.green : .secondary).frame(width: 8, height: 8)
          Text(
            localized(
              server.running ? LabMessage.dsuActive.rawValue : LabMessage.dsuInactive.rawValue))
          Text(DisplayFormat.rate(server.rate))
          if let index = server.assignments[pad.sharedKey] {
            Text(MotionLabel.slot(index))
          } else {
            Text(localized(CommonMessage.unassigned))
          }
          if server.running {
            Text(
              localized(CommonMessage.activeClients) + DisplayFormat.space + String(server.clients))
          }
          Image(systemName: SystemSymbol.arrowUpRight.rawValue)
        }
      }
    }
  }
}
