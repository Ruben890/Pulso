import Foundation

enum SurfacePattern: String, Codable {
  case solid, camo, armor, pixels, chevron, stripes, glass
}

struct ControllerTheme: Codable, Hashable {
  let version: Int
  let name: String
  let pattern: SurfacePattern
  let shell, grip, accent: String
  let opacity: Int

  static let maxBytes = 16384

  static func rgb(_ value: String) -> Int? {
    guard value.utf8.count == 7, value.first == "#", value.dropFirst().allSatisfy({ $0.isHexDigit })
    else { return nil }
    return Int(value.dropFirst(), radix: 16)
  }

  static func decode(_ data: Data) throws -> Self {
    guard data.count <= maxBytes else { throw CocoaError(.fileReadTooLarge) }
    let item = try JSONDecoder().decode(Self.self, from: data)
    guard item.version == 1, (25...100).contains(item.opacity),
      (1...36).contains(item.name.trimmingCharacters(in: .whitespacesAndNewlines).count),
      item.name.rangeOfCharacter(from: .controlCharacters) == nil,
      [item.shell, item.grip, item.accent].allSatisfy({ rgb($0) != nil })
    else { throw CocoaError(.fileReadCorruptFile) }
    return item
  }

  static let blueCamo = Self(
    version: 1, name: "Camuflaje azul", pattern: .camo, shell: "#0765E9", grip: "#103899",
    accent: "#3FC6FF", opacity: 100)
  static let included: [Self] = [
    blueCamo,
    .init(
      version: 1, name: "Camuflaje verde", pattern: .camo, shell: "#168454", grip: "#13452C",
      accent: "#60D982", opacity: 100),
    .init(
      version: 1, name: "Guardia", pattern: .camo, shell: "#59613D", grip: "#343328",
      accent: "#C8BB89", opacity: 100),
    .init(
      version: 1, name: "Cristal polar", pattern: .glass, shell: "#60CAFF", grip: "#BDDFFF",
      accent: "#F1FCFF", opacity: 54),
    .init(
      version: 1, name: "Cristal violeta", pattern: .glass, shell: "#8944DE", grip: "#D684FF",
      accent: "#FFCFFF", opacity: 62),
    .init(
      version: 1, name: "Soldado", pattern: .camo, shell: "#0076FA", grip: "#0742B6",
      accent: "#40CFFF", opacity: 100),
    .init(
      version: 1, name: "Halo · Orbital", pattern: .armor, shell: "#687942", grip: "#272E26",
      accent: "#FBB447", opacity: 100),
    .init(
      version: 1, name: "Mario · 8-bit", pattern: .pixels, shell: "#E62233", grip: "#1657CD",
      accent: "#FFE050", opacity: 100),
    .init(
      version: 1, name: "Assassin’s Creed · Sombra", pattern: .chevron, shell: "#E9EDF6",
      grip: "#2B3043", accent: "#BD1732", opacity: 100),
    .init(
      version: 1, name: "Neón", pattern: .stripes, shell: "#28204A", grip: "#EF2788",
      accent: "#30E7DE", opacity: 100),
    .init(
      version: 1, name: "Ártico", pattern: .camo, shell: "#D3E2F1", grip: "#415674",
      accent: "#7F97A6", opacity: 95),
    .init(
      version: 1, name: "Soldado verde", pattern: .camo, shell: "#779153", grip: "#353F33",
      accent: "#B9A67A", opacity: 100),
  ]
}

enum FactoryTheme: String, Decodable { case camoBlue }
