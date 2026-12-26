import SwiftUI
import UniformTypeIdentifiers

struct ThemePicker: View {
  @Binding var theme: Data
  @Binding var shell: Int
  @Binding var grip: Int
  @Binding var custom: Bool
  @AppStorage("themes.imported") private var imports = Data()
  @State private var failure = false

  private var saved: [ControllerTheme] {
    (try? JSONDecoder().decode([ControllerTheme].self, from: imports)) ?? []
  }

  private func apply(_ item: ControllerTheme) {
    guard let body = ControllerTheme.rgb(item.shell), let handles = ControllerTheme.rgb(item.grip),
      let data = try? JSONEncoder().encode(item)
    else { return }
    shell = body
    grip = handles
    theme = data
    custom = true
    failure = false
  }

  private func load() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.json]
    guard panel.runModal() == .OK, let url = panel.url else { return }
    do {
      let file = try FileHandle(forReadingFrom: url)
      defer { try? file.close() }
      let item = try ControllerTheme.decode(
        file.read(upToCount: ControllerTheme.maxBytes + 1) ?? Data())
      let list = saved.filter { $0.name != item.name } + [item]
      imports = try JSONEncoder().encode(list)
      apply(item)
    } catch { failure = true }
  }

  var body: some View {
    let selected = try? ControllerTheme.decode(theme)
    HStack {
      Text(localized("Temas")).font(.headline)
      Spacer()
      Button(localized("Importar tema…"), action: load)
    }
    if failure {
      Text(localized("Tema no válido. Elige un JSON de Pulso de hasta 16 KB.")).foregroundStyle(
        .orange)
    }
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
      ForEach(ControllerTheme.included + saved, id: \.self) { item in
        Button {
          apply(item)
        } label: {
          VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 0) {
              ForEach([item.shell, item.grip, item.accent].indices, id: \.self) { index in
                Color(
                  nsColor: Finish.color(
                    ControllerTheme.rgb([item.shell, item.grip, item.accent][index]) ?? 0))
              }
            }.frame(height: 18).clipShape(Capsule())
            Text(ControllerTheme.included.contains(item) ? localized(item.name) : item.name).font(
              .caption
            ).lineLimit(2).frame(height: 30, alignment: .topLeading)
          }.padding(8).background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            .overlay(
              RoundedRectangle(cornerRadius: 10).stroke(
                custom && selected == item ? Color.accentColor : .clear, lineWidth: 2))
        }.buttonStyle(.plain)
      }
    }
  }
}
