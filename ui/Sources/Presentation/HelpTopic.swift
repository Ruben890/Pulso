struct HelpTopic {
  let titleKey: String
  let detail: CommonMessage

  init(_ title: some LocalizedMessage, _ detail: CommonMessage) {
    self.titleKey = title.rawValue
    self.detail = detail
  }

  var title: String { localized(titleKey) }
  var explanation: String { localized(detail) }
}
