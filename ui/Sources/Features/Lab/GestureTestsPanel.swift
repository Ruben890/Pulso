import SwiftUI
import UniformTypeIdentifiers

struct GestureTestsPanel: View {
  @ObservedObject var preview: SensorPreview
  let route: MotionRoute
  let recenter: () -> Void
  @State private var exportFailed = false

  var body: some View {
    VStack(alignment: .leading, spacing: 10) {
      Text(localized("Prueba de gestos")).font(.headline)
      Grid(horizontalSpacing: 6, verticalSpacing: 8) {
        GridRow {
          gesture(.shake, "Sacudir", "waveform")
          gesture(.pitch, "Inclinar", "angle")
        }
        GridRow {
          gesture(.turn, "Girar", "arrow.clockwise")
          gesture(.throwing, "Lanzar", "arrow.up.right")
        }
        GridRow {
          gesture(.oscillate, "Oscilar", "arrow.left.and.right")
          Button(action: recenter) {
            Label(localized("Recentrar"), systemImage: "scope").frame(maxWidth: .infinity)
          }.disabled(preview.reading == nil)
        }
      }.controlSize(.large)
      Spacer(minLength: 0)
      Divider()
      HStack {
        Button(localized("Copiar CSV")) { MotionTransfer.copy(preview.trace.csv) }
        Spacer()
        Button(action: export) {
          Label(localized("Exportar CSV"), systemImage: "square.and.arrow.up")
        }
      }.buttonStyle(.link).disabled(preview.trace.points.isEmpty)
    }.padding(14).motionCard().alert(
      localized("No se pudo guardar el CSV."), isPresented: $exportFailed
    ) {
      Button(localized("Aceptar")) {}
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
    panel.nameFieldStringValue = "Pulso.csv"
    panel.begin { result in
      guard result == .OK, let url = panel.url else { return }
      do { try csv.write(to: url, atomically: true, encoding: .utf8) } catch { exportFailed = true }
    }
  }
}
