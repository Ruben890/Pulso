#include "domain/dsu/protocol.hpp"
#include <cassert>

static_assert(dsu::Type::Version == dsu::Type{0x100000});
static_assert(dsu::Type::Ports == dsu::Type{0x100001});
static_assert(dsu::Type::Data == dsu::Type{0x100002});

void dsuTests() {
  using namespace dsu;
  // Independent zlib CRC fixture, client ID 3.
  std::array<uint8_t, 28> request{'D',  'S',  'U', 'C', 233, 3, 12, 0, 0x62, 0x47,
                                  0x9b, 0x3e, 3,   0,   0,   0, 2,  0, 16,   0};
  auto result = parse(request);
  assert(result && result->slots == 15 && result->type == Type::Data);
  for (size_t i = 0; i < request.size(); ++i) {
    assert(!parse({request.data(), i}));
    request[i] ^= 1;
    assert(!parse(request));
    request[i] ^= 1;
  }
  request[20] = 1;
  request[21] = 4;
  auto crc = checksum(request);
  for (int i = 0; i < 4; ++i)
    request[8 + i] = uint8_t(crc >> (8 * i));
  assert(!parse(request));
  Device pad;
  pad.connected = true;
  pad.motion.gyro = {90, 60, 30};
  pad.buttons = 1;
  Packet packet(Type::Data, 3, 0, pad, 45, 80000);
  assert(packet.length == 100 && read(packet.bytes, 6, 2) == 84);
  assert(read(packet.bytes, 8) == checksum(packet.bytes));
  assert(packet.bytes[37] == 32 && packet.bytes[40] == 128 && packet.bytes[50] == 255);
  assert(read(packet.bytes, 68) == 80000 && read(packet.bytes, 32) == 45);
  assert(std::bit_cast<float>(read(packet.bytes, 80)) == -1);
  assert(std::bit_cast<float>(read(packet.bytes, 88)) == 90);
  assert(std::bit_cast<float>(read(packet.bytes, 92)) == -60);
  assert(std::bit_cast<float>(read(packet.bytes, 96)) == -30);
}
