import Foundation

// Artwork coordinates in a 300 × 200 reference panel, measured from the upper left.
struct ButtonMarker {
  let center: CGPoint
  let diameter: CGFloat

  init(_ x: CGFloat, _ y: CGFloat, _ size: CGFloat = 24) {
    center = CGPoint(x: x / 300, y: y / 200)
    diameter = size / 300
  }
}

extension Glyph {
  var frontMarkers: [Int: ButtonMarker] {
    typealias M = ButtonMarker
    switch self {
    case .one:
      return [
        0: M(224, 87.5), 1: M(243, 69), 2: M(205, 69), 3: M(224, 49.5), 6: M(76, 66, 42),
        7: M(188, 110, 42), 8: M(168, 69, 19), 9: M(133, 69, 19),
      ]
    case .series:
      return [
        0: M(218.5, 85, 22), 1: M(235.5, 68, 22), 2: M(201, 68, 22), 3: M(218, 50.5, 22),
        6: M(84, 68, 39), 7: M(186.5, 108, 39), 8: M(170, 67, 17), 9: M(132, 67, 17),
      ]
    case .xbox360:
      return [
        0: M(224, 82, 22), 1: M(241, 63, 22), 2: M(204, 63, 22), 3: M(224, 43, 22),
        6: M(77, 62, 40), 7: M(185, 106, 40), 8: M(177, 64, 16), 9: M(123, 64, 16),
        10: M(150, 64, 32),
      ]
    case .ps2:
      return [
        0: M(222, 97), 1: M(242, 77), 2: M(200, 77), 3: M(222, 56), 6: M(110, 119, 45),
        7: M(189, 119, 45), 8: M(168, 81, 18), 9: M(131, 81, 18),
      ]
    case .ps4:
      return [
        0: M(230, 91), 1: M(250, 71), 2: M(210, 71), 3: M(230, 50), 6: M(107, 109, 40),
        7: M(192, 109, 40), 8: M(202, 44, 19), 9: M(99, 44, 19),
      ]
    case .ps5:
      return [
        0: M(228, 91, 22), 1: M(247, 72, 22), 2: M(208, 72, 22), 3: M(228, 53, 22),
        6: M(111, 108, 40), 7: M(190, 108, 40), 8: M(207, 42, 18), 9: M(94, 42, 18),
      ]
    case .gc:
      return [
        0: M(220, 74, 37), 1: M(191, 89), 2: M(248, 69, 30), 3: M(212, 46, 31), 7: M(187, 128, 43),
        8: M(149, 81, 18),
      ]
    case .n64:
      return [
        0: M(204, 90, 22), 1: M(185, 77, 22), 2: M(202, 59, 16), 3: M(228, 59, 16),
        6: M(215, 47, 16), 7: M(215, 71, 16), 8: M(152, 68, 20),
      ]
    case .joyLeft, .joy2Left:
      return [
        0: M(150, 138, 15), 1: M(168, 120, 15), 2: M(132, 120, 15), 3: M(150, 102, 15),
        6: M(150, 58, 41), 7: M(164, 159, 14), 9: M(169, 26, 13),
      ]
    case .joyRight, .joy2Right:
      return [
        0: M(150, 76, 15), 1: M(168, 58, 15), 2: M(132, 58, 15), 3: M(150, 40, 15),
        7: M(150, 120, 41), 8: M(131, 26, 13),
      ]
    case .joyPair, .joy2Pair:
      return [
        0: M(201, 76, 15), 1: M(219, 58, 15), 2: M(183, 58, 15), 3: M(201, 40, 15),
        6: M(99, 58, 41), 7: M(201, 120, 41), 8: M(182, 26, 13), 9: M(118, 26, 13),
      ]
    case .retro:
      return [
        0: M(220, 85, 23), 1: M(239, 67, 23), 2: M(200, 67, 23), 3: M(220, 48, 23),
        6: M(79, 65, 42), 7: M(183, 106, 42), 8: M(178, 46, 18), 9: M(122, 46, 18),
      ]
    case .modern:
      return [
        0: M(225, 86, 22), 1: M(243, 68, 22), 2: M(207, 68, 22), 3: M(225, 50, 22),
        6: M(110, 100, 40), 7: M(191, 100, 40), 8: M(202, 43, 19), 9: M(100, 43, 19),
      ]
    case .classic:
      return [
        0: M(218, 127, 29), 1: M(244, 105, 29), 2: M(193, 105, 29), 3: M(218, 82, 29),
        8: M(159, 128), 9: M(131, 128),
      ]
    case .arrows:
      return [0: M(199, 129, 29), 1: M(231, 129, 29), 8: M(163, 134, 20), 9: M(136, 134, 20)]
    }
  }

  var shoulderMarkers: [CGPoint] {
    let left: CGPoint
    switch self {
    case .one: left = CGPoint(x: 0.21, y: 0.48)
    case .series: left = CGPoint(x: 0.224, y: 0.485)
    case .xbox360: left = CGPoint(x: 0.228, y: 0.465)
    case .ps2: left = CGPoint(x: 0.195, y: 0.505)
    case .ps4: left = CGPoint(x: 0.19, y: 0.49)
    case .ps5: left = CGPoint(x: 0.19, y: 0.535)
    case .gc: left = CGPoint(x: 0.21, y: 0.455)
    case .n64: left = CGPoint(x: 0.22, y: 0.59)
    case .joyLeft, .joyRight, .joy2Left, .joy2Right: left = CGPoint(x: 0.5, y: 0.5)
    case .joyPair, .joy2Pair: left = CGPoint(x: 0.33, y: 0.5)
    case .retro: left = CGPoint(x: 0.2, y: 0.475)
    case .modern: left = CGPoint(x: 0.20, y: 0.51)
    case .classic: left = CGPoint(x: 0.21, y: 0.55)
    case .arrows: left = CGPoint(x: 0.21, y: 0.54)
    }
    return [left, CGPoint(x: 1 - left.x, y: left.y)]
  }
}
