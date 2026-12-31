private struct ProfileBookDTO: Codable {
  let activeName: String?
  let primaryName: String?
  let entries: [String: Settings]
}

extension ProfileBook: Codable {
  init(from decoder: Decoder) throws {
    let dto = try ProfileBookDTO(from: decoder)
    self.init(
      activeName: dto.activeName,
      primaryName: dto.primaryName,
      entries: dto.entries)
  }

  func encode(to encoder: Encoder) throws {
    let dto = ProfileBookDTO(
      activeName: self.activeName,
      primaryName: self.primaryName,
      entries: self.entries)
    try dto.encode(to: encoder)
  }
}
