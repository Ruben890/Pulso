import SwiftUI

struct Route: View {
  @Environment(\.openWindow) var show
  let screen: Screen
  let title: String
  let glyph: String
  var open: ((Screen) -> Void)?

  var body: some View {
    Button {
      NSApp.activate(ignoringOtherApps: true)
      if let open { open(screen) } else { show(id: screen.rawValue) }
    } label: {
      Label(title, systemImage: glyph).frame(maxWidth: .infinity)
    }
  }
}

struct Status: View {
  @EnvironmentObject var hub: Hub
  var body: some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack(spacing: 6) {
        Circle().fill(hub.active ? Color.green : .secondary).frame(width: 9, height: 9)
        Text(hub.status)
      }.foregroundStyle(.secondary)
      if hub.active && hub.pad.published != 1 && hub.pad.nativeHID != 1 {
        Label(hub.output, systemImage: "info.circle").font(.caption).foregroundStyle(.secondary)
      }
    }
  }
}

struct Notice: View {
  @EnvironmentObject var hub: Hub
  var body: some View {
    if !hub.error.isEmpty {
      HStack {
        Text(hub.error).font(.callout).foregroundStyle(.orange)
        Button {
          hub.error = ""
        } label: {
          Image(systemName: "xmark.circle")
        }.buttonStyle(.plain)
      }
    }
  }
}
