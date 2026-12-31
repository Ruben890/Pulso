extension LogicalController: Codable {
  private static let storedNames = StorageContract.controllerNames

  init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    let stored = try container.decode(String.self)
    guard let match = Self.storedNames.first(where: { $0.value == stored }) else {
      throw DecodingError.dataCorruptedError(
        in: container, debugDescription: StorageContract.unknownController)
    }
    self = match.key
  }

  func encode(to encoder: Encoder) throws {
    guard let name = Self.storedNames[self] else {
      throw EncodingError.invalidValue(
        self,
        .init(codingPath: encoder.codingPath, debugDescription: StorageContract.missingController))
    }
    var container = encoder.singleValueContainer()
    try container.encode(name)
  }
}
