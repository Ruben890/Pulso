import SwiftUI

struct ShortcutEditor: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  let buttons: [Int]
  let names: [ButtonLegend]
  let store: ShortcutStore
  var showLabel = false
  @State private var recording = false
  @State private var showing = false
  @State private var draft = ShortcutRule()
  @State private var rules = [ShortcutRule]()

  private func name(_ index: Int) -> String {
    pad.inputTitle(index, legends: names)
  }

  private func save(_ updated: [ShortcutRule]) {
    guard
      hub.pad.id == pad.id
        && store.key == ShortcutStore(pad: pad, profile: hub.profiles.activeName).key
    else { return }
    guard hub.lab.captureID == nil else { return }
    store.save(updated)
    rules = store.load()
    hub.configureShortcuts()
    draft = ShortcutRule()
  }

  var body: some View {
    Button {
      rules = store.load()
      showing = true
    } label: {
      if showLabel {
        Label(localized(LabMessage.shortcuts), systemImage: SystemSymbol.command.rawValue)
      } else {
        Image(systemName: SystemSymbol.command.rawValue)
      }
    }
    .buttonStyle(.borderedProminent)
    .controlSize(showLabel ? .regular : .small)
    .fixedSize()
    .help(localized(LabMessage.shortcuts)).accessibilityLabel(localized(LabMessage.shortcuts))
    .popover(isPresented: $showing) {
      ScrollView {
        VStack(alignment: .leading, spacing: 12) {
          Text(localized(LabMessage.shortcuts)).font(.title2.bold())
          Text(hub.profiles.activeName ?? pad.title).font(.headline)
          BackgroundShortcutOptions(pad: pad)
          ShortcutTools(rules: rules, apply: save).disabled(recording)
          if !pad.rearControls.isEmpty {
            Text(
              localized(
                LabMessage.rearButtonInstructions
              )
            ).font(.caption).foregroundStyle(.secondary)
          }
          ForEach(rules) { rule in
            HStack {
              VStack(alignment: .leading) {
                Text(
                  rule.buttons.map(name).joined(
                    separator: rule.trigger == .sequence ? " → " : " + "))
                Text(localized(rule.trigger.rawValue) + " · " + localized(rule.action.rawValue))
                  .font(.caption)
              }
              Spacer()
              Button {
                draft = rule
              } label: {
                Image(systemName: SystemSymbol.pencil.rawValue)
              }.help(localized(LabMessage.edit))
              Button {
                save(rules.filter { $0.id != rule.id })
              } label: {
                Image(systemName: SystemSymbol.trash.rawValue)
              }.help(localized(CommonMessage.delete))
            }
          }
          Divider()
          Picker(localized(CommonMessage.trigger), selection: $draft.trigger) {
            ForEach(ShortcutTrigger.allCases, id: \.self) { Text(localized($0.rawValue)).tag($0) }
          }
          ShortcutRecorder(lab: hub.lab, pad: pad, draft: $draft, recording: $recording)
          LazyVGrid(columns: [GridItem(.adaptive(minimum: 55))]) {
            ForEach(buttons, id: \.self) { index in
              Button {
                if let position = draft.buttons.firstIndex(of: index) {
                  draft.buttons.remove(at: position)
                } else if draft.buttons.count < 6 {
                  draft.buttons.append(index)
                }
              } label: {
                Text(name(index)).frame(maxWidth: .infinity)
              }.buttonStyle(.borderedProminent).tint(
                draft.buttons.contains(index) ? .accentColor : Color.secondary)
            }
          }
          Text(
            draft.buttons.map(name).joined(separator: draft.trigger == .sequence ? " → " : " + ")
          ).font(.headline)
          Picker(localized(LabMessage.action), selection: $draft.action) {
            ForEach(ShortcutAction.allCases, id: \.self) { Text(localized($0.rawValue)).tag($0) }
          }
          if draft.trigger != .press && draft.trigger != .release {
            Stepper(
              localized(LabMessage.intervalMs, draft.window), value: $draft.window, in: 50...3000,
              step: 50)
          }
          Stepper(
            localized(LabMessage.cooldownMs, draft.cooldown), value: $draft.cooldown, in: 0...5000,
            step: 50)
          Stepper(localized(LabMessage.priority, draft.priority), value: $draft.priority, in: 0...9)
          Toggle(localized(LabMessage.excludeSimultaneousShortcuts), isOn: $draft.exclusive)
          if rules.contains(where: { $0.id != draft.id && $0.conflicts(with: draft) }) {
            Text(localized(LabMessage.thisCombinationIsAlreadyAssigned)).foregroundStyle(.orange)
          } else if rules.contains(where: { draft.overlaps($0) }) {
            Text(
              localized(
                LabMessage.sharesButtonsWithAnotherShortcutPriorityOnly
              )
            ).font(.caption).foregroundStyle(.orange)
          }
          Button(localized(LabMessage.saveShortcut)) {
            save(rules.filter { $0.id != draft.id } + [draft])
          }.buttonStyle(.borderedProminent).disabled(
            recording || !draft.valid
              || rules.contains { $0.id != draft.id && $0.conflicts(with: draft) }
              || (rules.count >= 24 && !rules.contains { $0.id == draft.id }))
        }.padding()
      }.frame(width: 360, height: 455)
    }
  }
}
