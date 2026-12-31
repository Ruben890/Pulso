import CoreGraphics
import Foundation
import ImageIO

enum ArtworkSource {
  private static let recent: NSCache<NSString, CGImage> = {
    let cache = NSCache<NSString, CGImage>()
    cache.countLimit = 1
    cache.totalCostLimit = 2_000_000
    return cache
  }()

  static func section(asset: String, angle: Angle, compact: Bool) -> CGImage? {
    let key = (asset + angle.suffix) as NSString
    if let saved = recent.object(forKey: key) { return saved }
    guard let url = Bundle.main.url(forResource: asset, withExtension: "png"),
      let source = CGImageSourceCreateWithURL(url as CFURL, nil),
      let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
    else { return nil }
    let width = image.width / 2
    let height = image.height / 2
    let rect = CGRect(
      x: angle == .back || angle == .top ? width : 0,
      y: angle == .side || angle == .top ? height : 0, width: width, height: height)
    guard let section = image.cropping(to: rect) else { return nil }
    guard !compact,
      let context = CGContext(
        data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { return section }
    context.draw(section, in: CGRect(x: 0, y: 0, width: width, height: height))
    guard let copy = context.makeImage() else { return section }
    recent.setObject(copy, forKey: key, cost: copy.bytesPerRow * height)
    return copy
  }
}
