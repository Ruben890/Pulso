import SwiftUI

enum Screen: String { case library, editor, appearance, launcher }

@main struct Pulso: App {
  @AppStorage("language") private var language = AppLanguage.system
  @NSApplicationDelegateAdaptor(LaunchDelegate.self) private var launch
  @Environment(\.openWindow) private var openWindow
  var body: some Scene {
    let hub = launch.connect(openWindow)
    Window(localized("Pulso · Mandos"), id: Screen.library.rawValue) {
      Library().environmentObject(hub).environment(\.locale, language.locale)
    }.defaultSize(width: 860, height: 600).defaultLaunchBehavior(.suppressed)
      .restorationBehavior(.disabled)
    Window(localized("Pulso · Personalizar mando"), id: Screen.appearance.rawValue) {
      Customize(pad: hub.pad).id(hub.pad.id).environmentObject(hub)
    }.defaultSize(width: 960, height: 640).defaultLaunchBehavior(
      CommandLine.arguments.contains("--sample") ? .presented : .suppressed
    ).restorationBehavior(.disabled)
    Window(localized("Pulso · Control por aplicación"), id: Screen.launcher.rawValue) {
      Launcher().environmentObject(hub)
    }.defaultSize(width: 620, height: 440).defaultLaunchBehavior(.suppressed).restorationBehavior(
      .disabled)
    Window(localized("Pulso · Configurar"), id: Screen.editor.rawValue) {
      Editor().environmentObject(hub)
    }.defaultSize(width: 940, height: 590).defaultLaunchBehavior(.suppressed).restorationBehavior(
      .disabled)
  }
}
