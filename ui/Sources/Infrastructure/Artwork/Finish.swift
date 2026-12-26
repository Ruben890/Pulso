import AppKit
import CoreImage

enum Finish {
  static let blue = 0x134EEA
  static let orange = 0xFF7814
  static let palette = [
    blue, 0x21C9B2, 0x8F50FF, 0xE44389, 0xED3939, orange, 0xFFDA32, 0xE8EAEE, 0x25282C,
  ]
  private static let context = CIContext(options: [.workingColorSpace: NSNull()])
  private static let dimension = 16

  static func color(_ rgb: Int) -> NSColor {
    NSColor(
      srgbRed: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
      blue: CGFloat(rgb & 255) / 255, alpha: 1)
  }

  private static func components(_ rgb: Int) -> SIMD3<Float> {
    SIMD3(Float(rgb >> 16), Float(rgb >> 8 & 255), Float(rgb & 255)) / 255
  }

  // The two material colors encode the editable panels. Preserve neutral controls and highlights.
  private static func cube(shell: Int, grip: Int) -> Data {
    let body = components(shell)
    let handles = components(grip)
    var table = [SIMD4<Float>]()
    table.reserveCapacity(dimension * dimension * dimension)
    for b in 0..<dimension {
      for g in 0..<dimension {
        for r in 0..<dimension {
          let pixel = SIMD3(Float(r), Float(g), Float(b)) / Float(dimension - 1)
          let isShell = b > g && g >= r && shell != blue
          let isGrip = r > g && g > b && (g - b) * 10 < (r - b) * 7 && grip != orange
          var result = pixel
          if isShell || isGrip {
            let chroma = abs(pixel.x - pixel.z)
            let weight = min(1, chroma * 7)
            let tint = isShell ? body : handles
            result =
              pixel * (1 - weight) + (tint * chroma + SIMD3(repeating: min(pixel.x, pixel.z)))
              * weight
          }
          table.append(SIMD4(result, 1))
        }
      }
    }
    return table.withUnsafeBytes { Data($0) }
  }

  static func recolor(_ source: CGImage, shell: Int, grip: Int, cleanAlpha: Bool) -> CGImage {
    guard cleanAlpha || shell != blue || grip != orange else { return source }
    let input = CIImage(cgImage: source)
    var output = input.applyingFilter(
      "CIColorCube",
      parameters: [
        "inputCubeDimension": dimension, "inputCubeData": cube(shell: shell, grip: grip),
      ])
    if cleanAlpha {
      let mask = input.applyingFilter(
        "CIColorMatrix",
        parameters: [
          "inputAVector": CIVector(x: 0, y: 0, z: 0, w: 12),
          "inputBiasVector": CIVector(x: 0, y: 0, z: 0, w: -10.9),
        ]
      ).applyingFilter("CIColorClamp")
      output = output.applyingFilter(
        "CIBlendWithAlphaMask",
        parameters: [
          kCIInputBackgroundImageKey: CIImage.empty(), kCIInputMaskImageKey: mask,
        ])
    }
    return context.createCGImage(output, from: input.extent) ?? source
  }
}
