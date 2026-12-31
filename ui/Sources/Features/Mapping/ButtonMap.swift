import SwiftUI

struct LegendView: View {
  let item: ButtonLegend
  var color: Color {
    switch item.ink {
    case .green: .green
    case .red: .red
    case .yellow: .yellow
    case .blue: .cyan
    case .pink: .pink
    case .purple: .purple
    case .white: .primary
    }
  }
  var body: some View {
    Label {
      Text(item.name).fontWeight(.medium).lineLimit(1).minimumScaleFactor(0.8)
    } icon: {
      Image(
        systemName: NSImage(systemSymbolName: item.symbol, accessibilityDescription: nil) == nil
          ? SystemSymbol.circle.rawValue : item.symbol
      ).foregroundStyle(color).font(.title3).frame(width: 23)
    }
  }
}

struct ButtonMap: View {
  @EnvironmentObject private var hub: Hub
  let pad: Pad
  @Binding var draft: Settings
  @Binding var highlight: Int
  @Binding var saved: Bool
  @AppStorage private var glyph: String

  init(pad: Pad, draft: Binding<Settings>, highlight: Binding<Int>, saved: Binding<Bool>) {
    self.pad = pad
    _draft = draft
    _highlight = highlight
    _saved = saved
    _glyph = AppStorage(
      wrappedValue: pad.defaultGlyph.rawValue, pad.artworkPrefix + ArtworkField.icon.rawValue)
  }
  var body: some View {
    let model = Glyph(rawValue: glyph) ?? pad.defaultGlyph
    let legends = model.buttons
    let editable = pad.editable && legends.count == draft.buttons.count
    HStack {
      Text(
        editable
          ? localized(MappingMessage.buttonMapping) : localized(MappingMessage.controllerButtons)
      ).font(
        .title2.bold())
      HelpIcon(.mapping)
      Spacer()
      let store = ShortcutStore(pad: pad, profile: hub.profiles.activeName)
      ShortcutEditor(
        pad: pad,
        buttons: Array(0..<pad.buttonCount)
          + Settings.observedExtraButtons(hub.lab.coverage.buttons).filter { $0 >= pad.buttonCount },
        names: legends, store: store, showLabel: true
      ).id(store.key)
    }
    Text(
      editable
        ? localized(MappingMessage.chooseAnActionToSwapTwoButtons)
        : model.label + localized(MappingMessage.visualReferenceThisProfileDoesNotSupport)
    ).foregroundStyle(.secondary)
    ScrollView {
      ForEach(legends.indices, id: \.self) { i in
        HStack {
          LegendView(item: legends[i]).frame(width: 106, alignment: .leading)
          if editable {
            Image(systemName: SystemSymbol.arrowRight.rawValue).foregroundStyle(.secondary)
            Picker(
              localized(MappingMessage.actionForText) + legends[i].name,
              selection: Binding(
                get: { draft.buttons[i] },
                set: { value in
                  draft.assign(i, to: value)
                  highlight = i
                  saved = false
                })
            ) {
              ForEach(legends.indices, id: \.self) { j in
                Label(legends[j].name, systemImage: legends[j].symbol).tag(j)
              }
            }.labelsHidden().frame(maxWidth: .infinity)
          } else {
            Spacer()
          }
        }.padding(6).background(
          highlight == i ? Color.mint.opacity(0.11) : .clear, in: RoundedRectangle(cornerRadius: 8)
        ).onHover { if $0 { highlight = i } }
      }
    }
    if editable {
      Button {
        draft.buttons = Settings().buttons
        saved = false
      } label: {
        Text(localized(MappingMessage.resetButtons)).frame(maxWidth: .infinity)
      }.controlSize(.large)
    }
  }
}
