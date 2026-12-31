import SwiftUI
import UniformTypeIdentifiers

struct GestureTestsPanel: View {
  @ObservedObject var preview: SensorPreview
  let route: MotionRoute
  let recenter: () -> Void
  @State private var exportFailed = false

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(localized(LabMessage.gestureTest)).font(.headline)
      Grid(horizontalSpacing: 6, verticalSpacing: 8) {
        GridRow {
          gesture(.shake, CommonMessage.shake.rawValue, SystemSymbol.waveform.rawValue)
          gesture(.pitch, LabMessage.tiltGesture.rawValue, SystemSymbol.angle.rawValue)
        }
        GridRow {
          gesture(.turn, CommonMessage.turn.rawValue, SystemSymbol.arrowClockwise.rawValue)
          gesture(.throwing, CommonMessage.throwLabel.rawValue, SystemSymbol.arrowUpRight.rawValue)
        }
        GridRow {
          gesture(.oscillate, CommonMessage.swing.rawValue, SystemSymbol.arrowLeftAndRight.rawValue)
          Button(action: recenter) {
            Label(localized(CommonMessage.recenter), systemImage: SystemSymbol.scope.rawValue)
              .frame(
                maxWidth: .infinity)
          }.disabled(preview.reading == nil)
        }
      }.controlSize(.large)
      Spacer(minLength: 0)
      Divider()
      HStack {
        Button(localized(CommonMessage.copyCsv)) { MotionTransfer.copy(preview.trace.csv) }
        Spacer()
        Button(action: export) {
          Label(
            localized(LabMessage.exportCsv), systemImage: SystemSymbol.squareAndArrowUp.rawValue)
        }
      }.buttonStyle(.link).disabled(preview.trace.points.isEmpty)
    }.padding(14).motionCard().alert(
      localized(LabMessage.couldNotSaveTheCsv), isPresented: $exportFailed
    ) {
      Button(localized(CommonMessage.ok)) {}
    }
  }

  private func gesture(_ kind: MotionGesture, _ title: String, _ icon: String) -> some View {
    Button {
      preview.gesture(kind, route: route)
    } label: {
      Label(localized(title), systemImage: icon).frame(maxWidth: .infinity)
    }.disabled(preview.physical || preview.reading == nil)
  }

  private func export() {
    let csv = preview.trace.csv
    let panel = NSSavePanel()
    panel.allowedContentTypes = [.commaSeparatedText]
    panel.nameFieldStringValue = ExportFile.traceName
    panel.begin { result in
      guard result == .OK, let url = panel.url else { return }
      do { try ExportFile.saveTrace(csv, to: url) } catch { exportFailed = true }
    }
  }
}
