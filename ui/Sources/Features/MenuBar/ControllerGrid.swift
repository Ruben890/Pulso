import SwiftUI

struct ControllerGrid: View {
  @EnvironmentObject private var hub: Hub
  private let rowHeight: CGFloat = 76
  private let spacing: CGFloat = 8

  var body: some View {
    let devices = hub.pads
    let visible = CGFloat(min(devices.count, 4))
    ScrollViewReader { proxy in
      ScrollView {
        LazyVStack(spacing: spacing) {
          ForEach(Array(devices.enumerated()), id: \.element.id) { index, device in
            let duplicate = devices.contains { $0.id != device.id && $0.title == device.title }
            row(device, selected: device.id == hub.pad.id, number: duplicate ? index + 1 : nil)
              .id(device.id)
          }
        }
      }
      .frame(height: visible * rowHeight + max(0, visible - 1) * spacing)
      .scrollBounceBehavior(.basedOnSize)
      .onChange(of: hub.pad.id, initial: true) {
        if devices.count > 4 { proxy.scrollTo(hub.pad.id) }
      }
    }
  }

  private func row(_ device: Pad, selected: Bool, number: Int?) -> some View {
    let status = device.menuConnection
    let level = hub.batteryLevel(for: device)
    let showBattery = !device.isOffline
    let charge =
      level.map {
        localized(CommonMessage.battery) + DisplayFormat.space + DisplayFormat.percent($0)
      }
      ?? localized(CommonMessage.batteryUnavailable)
    let spokenStatus =
      showBattery && (device.isBluetooth || level != nil) ? status + " · " + charge : status
    let name = device.title + (number.map { DisplayFormat.detailValue($0) } ?? "")
    return Button {
      if !selected { hub.select(device.id) }
    } label: {
      HStack(spacing: 10) {
        Art(device, compact: true).frame(width: 64, height: 46)
        VStack(alignment: .leading, spacing: 4) {
          Text(name).font(.callout.weight(.semibold)).lineLimit(2)
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
          HStack(spacing: 5) {
            Circle().fill(device.isOffline ? Color.secondary : Color.green).frame(
              width: 7, height: 7)
            Text(status).lineLimit(1).foregroundStyle(.secondary)
            if showBattery {
              Spacer(minLength: 2)
              MenuBattery(pad: device)
            }
          }.font(.caption)
        }.frame(maxWidth: .infinity, alignment: .leading)
        Image(systemName: SystemSymbol.checkmarkCircleFill.rawValue).foregroundStyle(
          Color.accentColor
        )
        .opacity(selected ? 1 : 0).accessibilityHidden(true)
      }
      .padding(.horizontal, 12).frame(height: rowHeight)
      .background(
        selected ? Color.accentColor.opacity(0.12) : Color.primary.opacity(0.055),
        in: RoundedRectangle(cornerRadius: 12)
      )
      .overlay {
        RoundedRectangle(cornerRadius: 12).strokeBorder(
          selected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: selected ? 1.5 : 1)
      }.contentShape(Rectangle())
    }
    .buttonStyle(.plain).disabled(hub.saving).help(name + " · " + spokenStatus)
    .accessibilityLabel(name).accessibilityValue(spokenStatus)
    .accessibilityAddTraits(selected ? .isSelected : [])
  }
}
