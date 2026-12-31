import Foundation

func preferenceAdapterTests() {
  let name = UUID().uuidString
  let defaults = UserDefaults(suiteName: name)!
  defer { defaults.removePersistentDomain(forName: name) }
  let preferences = AppPreferences(defaults: defaults)
  precondition(preferences.scan && preferences.temporary && !preferences.hid)
  precondition(preferences.beginLoginSetup() && !preferences.beginLoginSetup())
  preferences.saveMotion(port: 26761, rate: 120)
  precondition(defaults.integer(forKey: "dsu.port") == 26761)
  precondition(defaults.integer(forKey: "dsu.rate") == 120)
  preferences.favorites = ["Game"]
  precondition(defaults.stringArray(forKey: "launcher.favorites") == ["Game"])
  let pad = Pad.empty
  preferences.setLink("", for: pad)
  precondition(defaults.string(forKey: pad.transportLinkKey) == "")
  preferences.setLink(nil, for: pad)
  precondition(defaults.object(forKey: pad.transportLinkKey) == nil)
}
