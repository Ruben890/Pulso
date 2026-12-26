import AppKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class DiagnosticExport: ObservableObject {
  enum State { case idle, preparing, saved, failed }

  @Published private(set) var state = State.idle

  func save() async {
    guard state != .preparing else { return }
    state = .preparing
    do {
      let raw = try await Bridge.run(["export-diagnostics"])
      let report = try DiagnosticReport.sanitized(raw)
      let panel = NSSavePanel()
      panel.allowedContentTypes = [.json]
      panel.nameFieldStringValue = "Pulso.json"
      guard await panel.begin() == .OK, let destination = panel.url else {
        state = .idle
        return
      }
      try report.write(to: destination, options: .atomic)
      state = .saved
    } catch {
      state = .failed
    }
  }
}

struct DiagnosticExportSection: View {
  @StateObject private var export = DiagnosticExport()

  var body: some View {
    Section(localized("Informe de diagnóstico")) {
      Text(
        localized(
          "Incluye modelos, conexiones y permisos de la herramienta. Excluye nombres, números de serie y direcciones Bluetooth."
        )
      )
      .foregroundStyle(.secondary)
      HStack {
        Button(localized("Exportar informe…")) { Task { await export.save() } }
          .disabled(export.state == .preparing)
        switch export.state {
        case .idle: EmptyView()
        case .preparing: ProgressView().controlSize(.small)
        case .saved: Label(localized("Informe guardado"), systemImage: "checkmark.circle")
        case .failed: Text(localized("No se pudo guardar el informe. Inténtalo de nuevo."))
        }
      }
    }
  }
}
