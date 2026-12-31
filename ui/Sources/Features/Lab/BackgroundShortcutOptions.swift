import SwiftUI

struct BackgroundShortcutOptions: View {
  @EnvironmentObject private var hub: Hub
  @AppStorage private var enabled: Bool
  @AppStorage private var application: String

  init(pad: Pad) {
    let key = ShortcutScope.preference(pad)
    _enabled = AppStorage(wrappedValue: false, key)
    _application = AppStorage(wrappedValue: "", key + PreferenceKey.shortcutAppSuffix)
  }

  var body: some View {
    Toggle(localized(LabMessage.backgroundShortcuts), isOn: $enabled)
      .onChange(of: enabled) { hub.backgroundShortcuts.sync(reset: true) }
    if enabled {
      Picker(localized(CommonMessage.application), selection: $application) {
        Text(localized(LabMessage.allApplications)).tag("")
        ForEach(hub.apps.favorites, id: \.self) { path in
          Text(URL(fileURLWithPath: path).deletingPathExtension().lastPathComponent).tag(path)
        }
        if !application.isEmpty && !hub.apps.favorites.contains(application) {
          Text(localized(LabMessage.applicationUnavailable)).tag(application)
        }
      }.onChange(of: application) { hub.backgroundShortcuts.sync(reset: true) }
      Text(
        localized(
          LabMessage.keepOpenHint
        )
      ).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
    } else {
      Text(localized(LabMessage.visibleTestHint))
        .foregroundStyle(.secondary)
    }
  }
}
