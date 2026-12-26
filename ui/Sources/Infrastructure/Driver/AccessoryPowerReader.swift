import Foundation

extension AccessoryPower {
  static func read() async -> String? {
    let tool = URL(fileURLWithPath: "/usr/bin/pmset")
    guard let data = try? await Bridge.run(["-g", "accps"], tool: tool) else { return nil }
    return String(data: data, encoding: .utf8)
  }
}
