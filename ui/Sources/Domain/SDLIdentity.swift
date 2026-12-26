import Foundation
import MachO

/// Read only Mach-O metadata. Never load a game library into Pulso.
struct SDLIdentity {
  let architecture: Int
  let current: UInt32
  let required: UInt32

  var exports: Set<String> = []

  func supports(_ game: Self) -> Bool {
    architecture == game.architecture && current >= game.required
      && game.exports.contains("_SDL_DYNAPI_entry") && game.exports.isSubset(of: exports)
  }

  static func inspect(_ url: URL, architecture: Int) -> Self? {
    guard let file = try? FileHandle(forReadingFrom: url) else { return nil }
    defer { try? file.close() }
    guard let length = try? file.seekToEnd(), length >= 32 else { return nil }

    func read(_ offset: UInt64, _ count: Int) -> Data? {
      guard offset <= length, UInt64(count) <= length - offset else { return nil }
      do {
        try file.seek(toOffset: offset)
        guard let data = try file.read(upToCount: count), data.count == count else { return nil }
        return data
      } catch { return nil }
    }

    guard let header = read(0, 32) else { return nil }
    var start: UInt64 = 0
    var size = length
    let magic = header.word(0)
    if magic == FAT_CIGAM || magic == FAT_CIGAM_64 {
      let count = Int(header.word(4).byteSwapped)
      let wide = magic == FAT_CIGAM_64
      let stride = wide ? 32 : 20
      guard (1...64).contains(count), let table = read(8, count * stride) else { return nil }
      guard
        let index = (0..<count).first(where: {
          Int(table.word($0 * stride).byteSwapped) == architecture
        })
      else { return nil }
      let base = index * stride
      func number(_ offset: Int) -> UInt64 {
        let first = UInt64(table.word(offset).byteSwapped)
        if !wide { return first }
        return first << 32 | UInt64(table.word(offset + 4).byteSwapped)
      }
      start = number(base + 8)
      size = number(base + (wide ? 16 : 12))
      guard start >= UInt64(8 + table.count), start <= length, size <= length - start else {
        return nil
      }
    }
    guard size >= 32, let slice = read(start, 32), slice.word(0) == MH_MAGIC_64,
      Int(slice.word(4)) == architecture, slice.word(12) == MH_DYLIB
    else { return nil }
    let commands = Int(slice.word(16))
    let bytes = Int(slice.word(20))
    guard (1...4096).contains(commands), bytes >= 8 * commands, bytes <= 1024 * 1024,
      UInt64(bytes) <= size - 32, let data = read(start + 32, bytes)
    else { return nil }
    var pos = 0
    var identity: Self?
    var exports: Set<String>?
    for _ in 0..<commands {
      guard pos <= bytes - 8 else { return nil }
      let step = Int(data.word(pos + 4))
      guard step >= 8, step.isMultiple(of: 8), step <= bytes - pos else { return nil }
      if data.word(pos) == LC_ID_DYLIB {
        guard step >= 24, identity == nil else { return nil }
        let name = Int(data.word(pos + 8))
        guard name >= 24, name < step,
          let end = data[(pos + name)..<(pos + step)].firstIndex(of: 0),
          let path = String(data: data[(pos + name)..<end], encoding: .utf8),
          ["SDL3", "libSDL3.0.dylib", "libSDL3.dylib"].contains(
            (path as NSString).lastPathComponent)
        else { return nil }
        let current = data.word(pos + 16)
        let required = data.word(pos + 20)
        guard required > 0, current >= required else { return nil }
        identity = Self(architecture: architecture, current: current, required: required)
      }
      if data.word(pos) == LC_SYMTAB {
        guard step == 24, exports == nil else { return nil }
        let offset = UInt64(data.word(pos + 8))
        let count = Int(data.word(pos + 12))
        let strings = UInt64(data.word(pos + 16))
        let stringSize = Int(data.word(pos + 20))
        guard count <= 250000, stringSize <= 8 * 1024 * 1024, offset >= UInt64(32 + bytes),
          offset + UInt64(count * 16) <= size, strings >= offset + UInt64(count * 16),
          strings + UInt64(stringSize) <= size,
          let symbols = read(start + offset, count * 16),
          let names = read(start + strings, stringSize)
        else { return nil }
        var found = Set<String>()
        for i in 0..<count {
          let entry = i * 16
          guard symbols[entry + 4] == 0x0f, symbols[entry + 5] != 0 else { continue }
          let index = Int(symbols.word(entry))
          guard index < stringSize,
            let end = names[index..<min(index + 1024, stringSize)].firstIndex(of: 0)
          else { return nil }
          if names[index..<end].starts(with: "_SDL_".utf8) {
            found.insert(String(decoding: names[index..<end], as: UTF8.self))
          }
        }
        exports = found
      }
      pos += step
    }
    guard pos == bytes else { return nil }
    identity?.exports = exports ?? []
    return identity
  }
}

extension Data {
  fileprivate func word(_ offset: Int) -> UInt32 {
    withUnsafeBytes {
      UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: offset, as: UInt32.self))
    }
  }
}
