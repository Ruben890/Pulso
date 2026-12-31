import SwiftUI

struct FinishEditor: View {
  @Binding var model: String
  @AppStorage var shell: Int
  @AppStorage var grip: Int
  @AppStorage var theme: Data
  @AppStorage var custom: Bool
  let original: String
  let factory: AppearanceStore

  init(pad: Pad, model: Binding<String>) {
    original = pad.defaultGlyph.rawValue
    _model = model
    let location = AppearanceStore(pad: pad, angle: .front)
    factory = location
    let key = location.prefix
    _theme = AppStorage(wrappedValue: location.data, key + ArtworkField.theme.rawValue)
    _custom = AppStorage(wrappedValue: false, key + ArtworkField.custom.rawValue)
    _shell = AppStorage(wrappedValue: location.shell, key + ArtworkField.shell.rawValue)
    _grip = AppStorage(wrappedValue: location.grip, key + ArtworkField.grip.rawValue)
  }

  var body: some View {
    Divider()
    HStack {
      Text(localized(ArtworkMessage.colors)).font(.headline)
      Spacer()
      Button(localized(CommonMessage.restore)) {
        theme = factory.data
        model = original
        custom = false
        shell = factory.shell
        grip = factory.grip
      }
    }
    if let previous = UnassignedArtwork(for: factory.pad),
      previous.shell != shell || previous.grip != grip || previous.theme != theme
    {
      Button {
        shell = previous.shell
        grip = previous.grip
        theme = previous.theme
        model = previous.model.rawValue
        custom = true
      } label: {
        HStack {
          Circle().fill(Color(nsColor: Finish.color(previous.shell))).frame(width: 16, height: 16)
          Text(localized(ArtworkMessage.restorePreviousDesign))
        }
      }
    }
    Swatches(title: localized(ArtworkMessage.shell), value: $shell, custom: $custom, theme: $theme)
    Swatches(title: localized(ArtworkMessage.grips), value: $grip, custom: $custom, theme: $theme)
    Divider()
    ThemePicker(theme: $theme, shell: $shell, grip: $grip, custom: $custom)
    Divider()
    Text(localized(CommonMessage.model)).font(.headline)
    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
      ForEach(Glyph.allCases, id: \.self) { item in
        Button {
          model = item.rawValue
          custom = true
        } label: {
          VStack {
            if let image = item.reference(.front, compact: true) {
              Image(nsImage: image).resizable().scaledToFit().frame(height: 46)
            }
            Text(item.label).font(.caption)
          }.padding(5).frame(maxWidth: .infinity)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            .overlay(
              RoundedRectangle(cornerRadius: 10).stroke(
                model == item.rawValue ? Color.accentColor : .clear, lineWidth: 2))
        }.buttonStyle(.plain)
      }
    }
    Divider()
  }
}

private struct Swatches: View {
  let title: String
  @Binding var value: Int
  @Binding var custom: Bool
  @Binding var theme: Data

  var body: some View {
    VStack(alignment: .leading) {
      Text(title)
      HStack(spacing: 9) {
        ForEach(Finish.palette, id: \.self) { rgb in
          Button {
            theme = Data()
            value = rgb
            custom = true
          } label: {
            Circle().fill(Color(nsColor: Finish.color(rgb))).frame(width: 24, height: 24)
              .overlay(Circle().stroke(.secondary.opacity(0.35)))
              .overlay(
                Circle().stroke(value == rgb ? Color.primary : .clear, lineWidth: 2).padding(-3)
              )
              .overlay {
                if value == rgb {
                  Image(systemName: SystemSymbol.checkmark.rawValue).font(.caption.bold())
                    .foregroundStyle(.white)
                    .shadow(radius: 2)
                }
              }
          }.buttonStyle(.plain).accessibilityLabel(String(format: ArtworkAsset.hexColor, rgb))
            .accessibilityAddTraits(value == rgb ? .isSelected : [])
        }
      }
    }
  }
}
