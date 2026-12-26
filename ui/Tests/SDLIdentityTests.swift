import Foundation
import MachO

func sdlIdentityTests() throws {
  let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  defer { try? FileManager.default.removeItem(at: file) }
  let cpu = Int(CPU_TYPE_ARM64)
  func encode(_ words: [UInt32]) -> Data {
    words.withUnsafeBytes { Data($0) }
  }

  func inspect(_ bytes: Data) throws -> SDLIdentity? {
    try bytes.write(to: file)
    return SDLIdentity.inspect(file, architecture: cpu)
  }

  let header = encode([UInt32(MH_MAGIC_64), UInt32(cpu), 0, UInt32(MH_DYLIB), 1, 48, 0, 0])
  let command = encode([UInt32(LC_ID_DYLIB), 48, 24, 0, UInt32(504) << 16, UInt32(501) << 16])
  let name = Data("libSDL3.0.dylib".utf8)
  let thin = header + command + name + Data(count: 24 - name.count)
  let library = try inspect(thin)
  precondition(library?.current == UInt32(504) << 16)
  precondition(
    library?.supports(
      SDLIdentity(architecture: cpu, current: UInt32(505) << 16, required: UInt32(505) << 16))
      == false)
  precondition(SDLIdentity.inspect(file, architecture: Int(CPU_TYPE_X86_64)) == nil)
  var symHeader = header
  symHeader[16] = 2
  symHeader[20] = 72
  let names = Data("\0_SDL_DYNAPI_entry\0".utf8)
  let table = encode([UInt32(LC_SYMTAB), 24, 104, 1, 120, UInt32(names.count)])
  let symbol = encode([1, 0x10f, 1, 0])
  let image = symHeader + thin.dropFirst(32) + table + symbol + names
  guard let adapter = try inspect(image) else { preconditionFailure() }
  precondition(adapter.supports(adapter))
  var newer = adapter
  newer.exports.insert("_SDL_NewAPI")
  precondition(!adapter.supports(newer))
  let truncated = try inspect(image.dropLast())
  precondition(truncated == nil)
  let fat =
    encode([
      UInt32(FAT_CIGAM), UInt32(1).byteSwapped, UInt32(cpu).byteSwapped, 0, UInt32(32).byteSwapped,
      UInt32(thin.count).byteSwapped, 0, 0,
    ]) + thin
  let universal = try inspect(fat)
  precondition(universal?.required == UInt32(501) << 16)
  for malformed in [
    Data(), thin.dropLast(), fat.dropLast(), header + Data(count: 48),
    header + command + Data(repeating: 65, count: 24),
  ] {
    let result = try inspect(Data(malformed))
    precondition(result == nil)
  }
}
