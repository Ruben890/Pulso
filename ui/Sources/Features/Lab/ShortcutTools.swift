import SwiftUI

struct ShortcutTools: View {
  @EnvironmentObject private var hub: Hub
  let rules: [ShortcutRule]
  let apply: ([ShortcutRule]) -> Void
  @State private var pending = [ShortcutRule]()
  @State private var confirm = false
  @State private var invalid = false

  private func copy(_ value: String) {
    let board = NSPasteboard.general
    board.clearContents()
    board.setString(value, forType: .string)
  }

  var body: some View {
    let trace = hub.shortcutHistory
    VStack(alignment: .leading, spacing: 6) {
      if let event = trace.events.last {
        Text(localized(LabMessage.lastMatch) + " · " + localized(event.action.rawValue)).font(
          .caption)
      }
      Menu(localized(LabMessage.transferShortcutsAndHistory)) {
        Button(localized(LabMessage.copyProfileShortcuts)) {
          if let data = try? PreferenceData.encode(ShortcutArchive(rules: rules)) {
            copy(String(decoding: data, as: UTF8.self))
          }
        }.disabled(rules.isEmpty)
        Button(localized(LabMessage.pasteShortcuts)) {
          guard let data = NSPasteboard.general.string(forType: .string)?.data(using: .utf8),
            let parsed = ShortcutArchive.decode(data)
          else {
            invalid = true
            return
          }
          pending = parsed
          confirm = true
        }
        Divider()
        Button(localized(LabMessage.copyHistory)) { copy(trace.text) }.disabled(
          trace.events.isEmpty)
        Button(localized(CommonMessage.clearHistory)) { hub.shortcutHistory = ShortcutHistory() }
          .disabled(
            trace.events.isEmpty)
      }
    }
    .alert(localized(LabMessage.replaceShortcutsForThisProfileQuestion), isPresented: $confirm) {
      Button(localized(CommonMessage.cancel), role: .cancel) {}
      Button(localized(CommonMessage.replace), role: .destructive) { apply(pending) }
    } message: {
      Text(
        pending.map { rule in
          rule.buttons.map { "#" + String($0 + 1) }.joined(separator: " · ") + " · "
            + localized(rule.trigger.rawValue) + " → " + localized(rule.action.rawValue)
        }.joined(separator: "\n"))
    }
    .alert(localized(LabMessage.theCopiedShortcutsAreInvalid), isPresented: $invalid) {
      Button(localized(CommonMessage.ok)) {}
    }
  }
}
