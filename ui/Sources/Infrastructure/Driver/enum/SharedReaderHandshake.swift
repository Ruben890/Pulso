extension SharedReader {
  enum Handshake: UInt8, Sendable {
    case started = 1
    case existing = 2
  }
}
