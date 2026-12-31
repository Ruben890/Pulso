import Foundation

func helpTopicTests() {
  let topics: [HelpTopic] = [
    .dsu, .dsuSlot, .deadzone, .input, .rate, .triggers, .profile, .calibration, .hid, .launcher,
    .debug, .coverage, .mapping,
  ]
  precondition(Set(topics.map(\.titleKey)).count == 13)
  precondition(Set(topics.map(\.detail)).count == 13)
  for language in [AppLanguage.spanish, .english] {
    let bundle = resourceBundle(language.rawValue)
    for topic in topics {
      for key in [topic.titleKey, topic.detail.rawValue] {
        let value = bundle.localizedString(forKey: key, value: nil, table: nil)
        precondition(!value.isEmpty && value != key, key)
      }
    }
  }
}
