import SwiftUI

@main struct Pulso: App {
  @AppStorage(PreferenceKey.language) private var language = AppLanguage.system
  @NSApplicationDelegateAdaptor(LaunchDelegate.self) private var launch
  @Environment(\.openWindow) private var openWindow
  var body: some Scene {
    let hub = launch.connect(openWindow)
    Window(localized(CommonMessage.pulsoControllers), id: Screen.library.rawValue) {
      Library().environmentObject(hub).environment(\.locale, language.locale)
    }.defaultSize(width: 860, height: 600).defaultLaunchBehavior(.suppressed)
      .restorationBehavior(.disabled)
    Window(localized(CommonMessage.pulsoCustomizeController), id: Screen.appearance.rawValue) {
      ControllerAppearance().environmentObject(hub)
    }.defaultSize(width: 960, height: 640).defaultLaunchBehavior(
      LaunchOptions.current.sample ? .presented : .suppressed
    ).restorationBehavior(.disabled)
    Window(localized(CommonMessage.pulsoPerAppControl), id: Screen.launcher.rawValue) {
      Launcher().environmentObject(hub)
    }.defaultSize(width: 620, height: 440).defaultLaunchBehavior(.suppressed).restorationBehavior(
      .disabled)
    Window(localized(CommonMessage.pulsoConfigure), id: Screen.editor.rawValue) {
      Editor().environmentObject(hub)
    }.defaultSize(width: 940, height: 590).defaultLaunchBehavior(.suppressed).restorationBehavior(
      .disabled)
  }
}
