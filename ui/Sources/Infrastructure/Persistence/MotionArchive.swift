import Foundation

struct MotionArchive: Codable {
  let version: Int
  let route: MotionRoute

  static func decode(_ text: String) -> MotionRoute? {
    guard text.utf8.count <= 4096,
      let archive = try? JSONDecoder().decode(Self.self, from: Data(text.utf8)),
      archive.version == 1, archive.route.valid
    else { return nil }
    return archive.route
  }

  static func encode(_ route: MotionRoute) -> String? {
    guard route.valid, let data = try? JSONEncoder().encode(Self(version: 1, route: route)) else {
      return nil
    }
    return String(decoding: data, as: UTF8.self)
  }
}
