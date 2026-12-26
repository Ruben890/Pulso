import SwiftUI

struct ControllerGrid: View {
  @EnvironmentObject private var hub: Hub
  private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 2)

  var body: some View {
    let devices = hub.pads
    ScrollViewReader { proxy in
      ScrollView {
        LazyVGrid(columns: columns, spacing: 8) {
          ForEach(devices) { device in
            tile(device, selected: device.id == hub.pad.id).id(device.id)
          }
        }
      }.frame(height: devices.count > 2 ? 184 : 88)
        .scrollBounceBehavior(.basedOnSize)
        .onChange(of: hub.pad.id, initial: true) {
          if devices.count > 4 { proxy.scrollTo(hub.pad.id) }
        }
    }
  }

  private func tile(_ device: Pad, selected: Bool) -> some View {
    Button {
      if !selected { hub.select(device.id) }
    } label: {
      VStack(spacing: 4) {
        Art(device, compact: true).frame(width: 72, height: 48)
        Text(device.title).font(.callout.weight(.medium)).lineLimit(1)
          .truncationMode(.tail)
      }.padding(.horizontal, 6).frame(maxWidth: .infinity).frame(height: 88)
        .background(
          selected ? Color.accentColor.opacity(0.16) : Color.primary.opacity(0.055),
          in: RoundedRectangle(cornerRadius: 12)
        )
        .overlay {
          RoundedRectangle(cornerRadius: 12).strokeBorder(
            selected ? Color.accentColor : Color.primary.opacity(0.08),
            lineWidth: selected ? 1.5 : 1)
        }
        .overlay(alignment: .topLeading) {
          Circle().fill(.green).frame(width: 7, height: 7).padding(10)
        }
        .overlay(alignment: .topTrailing) {
          if selected {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.accentColor)
              .padding(7)
          }
        }.contentShape(Rectangle())
    }.buttonStyle(.plain).disabled(hub.saving).help(
      device.title + " · " + localized("USB conectado")
    )
    .accessibilityLabel(device.title).accessibilityValue(localized("USB conectado"))
    .accessibilityAddTraits(selected ? .isSelected : [])
  }
}
