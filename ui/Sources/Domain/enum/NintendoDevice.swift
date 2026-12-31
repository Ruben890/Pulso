enum NintendoDevice: Int {
  case left = 0x2006
  case right = 0x2007
  case pro = 0x2009
  case left2 = 0x2067
  case right2 = 0x2066
  case pro2 = 0x2069

  init?(_ pad: Pad) {
    guard pad.vid == 0x057e, pad.nativeHID == 1, !pad.isOffline, pad.published != 1 else {
      return nil
    }
    self.init(rawValue: pad.pid)
    if pad.isBluetooth && !direct { return nil }
  }

  var direct: Bool { self == .left || self == .right || self == .pro }
  var joyCon: Bool { self != .pro && self != .pro2 }
}
