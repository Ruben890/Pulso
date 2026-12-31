struct SDLIdentity {
  let architecture: Int
  let current: UInt32
  let required: UInt32

  var exports: Set<String> = []

  func supports(_ game: Self) -> Bool {
    architecture == game.architecture && current >= game.required
      && game.exports.contains(BundlePath.sdlEntry) && game.exports.isSubset(of: exports)
  }
}
