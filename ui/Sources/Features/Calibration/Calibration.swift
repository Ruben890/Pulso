import SwiftUI

struct Calibration: View {
  @EnvironmentObject var hub: Hub
  @Binding var draft: Settings
  @Binding var saved: Bool
  @State private var method = Method.auto
  @State private var left: Settings?
  @State private var started: Date?
  @State private var notice = ""
  var stick: Stick { left == nil ? .left : .right }

  var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: 14) {
        Text(localized(CalibrationMessage.calibration)).font(.title2.bold())
        Picker(localized(CalibrationMessage.method), selection: $method) {
          ForEach(Method.allCases, id: \.self) { Text(localized($0.rawValue)) }
        }.labelsHidden().pickerStyle(.segmented).disabled(hub.saving).onChange(of: method) {
          left = nil
          notice = ""
        }
        if method == .auto {
          Text(
            localized(CalibrationMessage.releaseSticksHint))
          Button(
            hub.calibrated
              ? localized(CalibrationMessage.measureCenterAgain)
              : localized(CalibrationMessage.measureCenter)
          ) {
            Task {
              notice = ""
              saved = false
              notice = await hub.calibrate()
              if notice.isEmpty {
                draft = hub.settings
                saved = true
              }
            }
          }.frame(maxWidth: .infinity, alignment: .leading).disabled(
            hub.saving || !hub.canEdit || (hub.service != nil && !hub.pad.isBluetooth)
              || draft != hub.settings)
          if hub.saving {
            ProgressView(localized(CalibrationMessage.measuringCenter))
          } else if !notice.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
              Label(notice, systemImage: SystemSymbol.exclamationmarkTriangle.rawValue)
                .foregroundStyle(.orange)
              Text(
                hub.calibrated
                  ? localized(CalibrationMessage.previousCalibrationRetained)
                  : localized(CalibrationMessage.previousSettingsRetained)
              ).foregroundStyle(.secondary)
            }.fixedSize(horizontal: false, vertical: true)
          }
        } else {
          Label(
            left == nil
              ? localized(CalibrationMessage.value1Of2Left)
              : localized(CalibrationMessage.value2Of2Right),
            systemImage: SystemSymbol.arrowTriangle2Circlepath.rawValue
          ).font(.headline)
          Text(
            localized(CalibrationMessage.moveOnlyTheText) + stick.name
              + localized(CalibrationMessage.inWideCirclesForEightSecondsReach))
          if let started {
            ProgressView(timerInterval: started...started.addingTimeInterval(8), countsDown: false)
          } else {
            Button(localized(CalibrationMessage.measureText) + stick.name) {
              Task { await measure() }
            }.disabled(
              !hub.canEdit || (hub.service != nil && !hub.pad.isBluetooth))
          }
          if !notice.isEmpty { Text(notice).foregroundStyle(.secondary) }
          if left != nil && !hub.saving {
            Button(localized(CalibrationMessage.restartTravel)) {
              left = nil
              notice = ""
            }
          }
        }
        Divider()
        HStack {
          Text(localized(CalibrationMessage.deadZones)).font(.headline)
          HelpIcon(.deadzone)
        }
        ForEach(Stick.allCases, id: \.self) { s in
          let i = s.rawValue
          Text(
            s.name.capitalized + DisplayFormat.detail
              + DisplayFormat.spacedPercent(draft.percent[i]))
          Slider(
            value: Binding(
              get: { Double(draft.percent[i]) },
              set: {
                draft.percent[i] = Int($0)
                saved = false
              }), in: 0...35, step: 1
          ).disabled(hub.saving || left != nil)
        }
      }
    }
  }

  func measure() async {
    guard hub.canEdit, hub.pad.isBluetooth || hub.service == nil else { return }
    hub.lab.stop()
    hub.saving = true
    saved = false
    started = Date()
    notice = ""
    defer {
      hub.saving = false
      started = nil
    }
    do {
      let copy = try await hub.measureCircle(stick, from: left ?? draft)
      if left == nil {
        left = copy
        notice = localized(CalibrationMessage.leftStickCompleteContinueWithTheRight)
      } else {
        draft = copy
        left = nil
        notice = localized(CalibrationMessage.measurementReady)
      }
    } catch is CalibrationError {
      notice =
        localized(CalibrationMessage.incompleteTravelRotateOnlyTheText) + stick.name
        + localized(CalibrationMessage.toTheEdgesAndTryAgain)
    } catch { notice = localized(CalibrationMessage.cannotAccessTheControllerCheckTheConnection) }
  }
}
