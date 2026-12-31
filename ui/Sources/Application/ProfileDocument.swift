struct ProfileDocument {
  var settings: Settings
  var book: ProfileBook

  init(settings: Settings, book: ProfileBook) {
    self.settings = settings
    self.book = book
    if let name = book.activeName { self.book.entries[name] = settings }
  }
}
