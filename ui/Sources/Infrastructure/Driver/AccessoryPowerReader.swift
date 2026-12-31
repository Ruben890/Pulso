import Foundation

extension AccessoryPower {
  static func read() async -> String? {
    let tool = URL(fileURLWithPath: SystemTool.power)
    guard let data = try? await Bridge.run(PowerReport.arguments, tool: tool) else { return nil }
    return String(data: data, encoding: .utf8)
  }
}
