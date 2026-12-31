import AppKit
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class DiagnosticExport: ObservableObject {

  @Published private(set) var state = State.idle

  func save() async {
    guard state != .preparing else { return }
    state = .preparing
    do {
      let raw = try await Bridge.run(DriverCommand.diagnostics)
      let report = try DiagnosticReport.sanitized(raw)
      let panel = NSSavePanel()
      panel.allowedContentTypes = [.json]
      panel.nameFieldStringValue = ExportFile.diagnosticName
      guard await panel.begin() == .OK, let destination = panel.url else {
        state = .idle
        return
      }
      try ExportFile.saveReport(report, to: destination)
      state = .saved
    } catch {
      state = .failed
    }
  }
}

struct DiagnosticExportSection: View {
  @StateObject private var export = DiagnosticExport()

  var body: some View {
    Section(localized(PreferencesMessage.diagnosticReport)) {
      Text(
        localized(
          PreferencesMessage.includesModelsConnectionsAndToolPermissionsExcludes
        )
      )
      .foregroundStyle(.secondary)
      HStack {
        Button(localized(PreferencesMessage.exportReport)) { Task { await export.save() } }
          .disabled(export.state == .preparing)
        switch export.state {
        case .idle: EmptyView()
        case .preparing: ProgressView().controlSize(.small)
        case .saved:
          Label(
            localized(PreferencesMessage.reportSaved),
            systemImage: SystemSymbol.checkmarkCircle.rawValue)
        case .failed: Text(localized(PreferencesMessage.unableToSaveTheReportTryAgain))
        }
      }
    }
  }
}
