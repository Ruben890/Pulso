extension ProfileDocument {
  func linked(to name: String, action: ControllerLinkAction) throws -> Self {
    var book = self.book
    try book.linkController(name, settings: settings)
    if action == .registration { book.activeName = book.primaryName }
    let value = book.activeName.flatMap { book.entries[$0] } ?? settings
    return Self(settings: value, book: book)
  }
}
