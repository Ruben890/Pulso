import CoreGraphics

extension ThemeCanvas {
  func crest() {
    let ink = 0x242536
    let gold = 0xC99A48
    mirrored {
      paint(ink, 0.18)
      for i in 0...6 {
        let x = CGFloat(i) * 7
        shape([33 + x, 30, 125 + x, 150, 114 + x, 149])
      }
      paint(ink)
      shape([1, 83, 72, 141, 130, 180, 80, 246, 0, 260])
      paint(accent)
      shape([5, 98, 63, 152, 118, 178, 109, 194, 51, 166, 0, 125])
      paint(0x651129)
      shape([8, 119, 54, 159, 111, 187, 105, 193, 51, 166])
      paint(gold)
      shape([4, 91, 67, 148, 128, 178, 124, 180, 63, 150])
      shape([10, 159, 96, 208, 94, 210])
      for i in 0..<4 {
        let y = CGFloat(i) * 9
        shape([35, 193 + y, 40, 194 + y, 44, 199 + y, 38, 198 + y])
      }
      paint(ink)
      shape([112, 22, 175, 83, 150, 68])
      paint(accent)
      shape([122, 16, 172, 71, 141, 44])
      paint(gold)
      shape([179, 152, 193, 158, 188, 159])
    }
    paint(ink)
    shape([200, 91, 233, 145, 219, 141, 212, 162, 200, 171, 188, 162, 181, 141, 167, 145])
    paint(0xFAF9EF)
    shape([200, 96, 226, 139, 215, 134, 210, 150, 200, 160, 190, 150, 185, 134, 174, 139])
    paint(ink)
    shape([200, 111, 213, 135, 200, 147, 187, 135])
    paint(accent)
    shape([200, 115, 211, 134, 200, 130, 189, 134])
    shape([175, 151, 200, 166, 225, 151, 200, 177])
    paint(gold)
    shape([200, 163, 204, 169, 200, 175, 196, 169])
  }
}
