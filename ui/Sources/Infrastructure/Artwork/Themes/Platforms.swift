import CoreGraphics

extension ThemeCanvas {
  func platforms() {
    context.setShouldAntialias(false)
    let dark = 0x481D28
    paint(0x57B9FD)
    rect(0, 0, 400, 70)
    paint(0xFFFFFF)
    for x: CGFloat in [72, 124, 225, 303] {
      rect(x, 43, 36, 7)
      rect(x + 5, 37, 26, 8)
      rect(x + 12, 33, 12, 6)
    }
    paint(0x1555B5)
    rect(0, 134, 400, 130)
    for i in 0...17 {
      let x = CGFloat(i) * 24
      paint(dark)
      rect(x, 171, 24, 23)
      paint(0xDE6224)
      rect(x + 1, 172, 22, 10)
      rect(x, 184, 11, 9)
      rect(x + 13, 184, 10, 9)
      paint(0xFFB15A)
      rect(x + 1, 172, 22, 2)
    }
    mirrored {
      paint(0x123812)
      rect(23, 189, 41, 66)
      rect(18, 175, 51, 19)
      paint(0x28AA36)
      rect(26, 193, 35, 62)
      rect(21, 178, 45, 12)
      paint(0x9CF13D)
      rect(30, 194, 7, 61)
      rect(25, 178, 9, 12)
      for y: CGFloat in [116, 141] {
        paint(dark)
        rect(42, y, 15, 21)
        paint(accent)
        rect(44, y + 1, 11, 18)
        rect(41, y + 5, 17, 10)
        paint(0xBC6500)
        rect(50, y + 4, 3, 12)
        paint(0xFFF7CB)
        rect(46, y + 4, 3, 9)
      }
    }
    paint(dark)
    rect(177, 119, 46, 46)
    paint(accent)
    rect(180, 122, 40, 39)
    paint(0xFFF4A2)
    rect(180, 122, 40, 3)
    paint(0xC87410)
    rect(180, 157, 40, 4)
    paint(dark)
    let symbol = ["011110", "110011", "000011", "001110", "001100", "000000", "001100"]
    for (y, row) in symbol.enumerated() {
      for (x, b) in row.enumerated() where b == "1" {
        rect(CGFloat(188 + 4 * x), CGFloat(127 + 4 * y), 4, 4)
      }
    }
    for x: CGFloat in [182, 215] { for y: CGFloat in [126, 153] { rect(x, y, 3, 3) } }
  }
}
