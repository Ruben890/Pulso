#include "infrastructure/share/server.hpp"
#include <cassert>

void extendedInputTests() {
  using namespace share;
  auto session = (uint64_t(getpid()) << 32) + 492;
  Server server(session, [](auto) { assert(false); });
  ControllerState state;
  state.buttons = 0x8000'0001'ffff'abcdULL;
  std::array<uint8_t, 1024> raw{};
  raw.back() = 45;
  server.publish(raw, &state);
  int wide = join(session), legacy = connectFormat(session, InputFormat::Legacy, nullptr);
  assert(wide >= 0 && legacy >= 0);
  for (int i = 0; i < 2; ++i) {
    Frame f;
    assert(receive(wide, f) && f.output.buttons == state.buttons && f.data.back() == 45 && f.length == 1024);
    assert(receive(legacy, f) && f.output.buttons == (state.buttons & 65535) && f.data.back() == 45);
    state.buttons = UINT64_MAX;
    if (!i)
      server.publish(raw, &state);
  }
  close(wide);
  close(legacy);
  Packet packet;
  Frame src, dst;
  src.length = 1024;
  packet.encode(src, Message::Input64, 1);
  packet.bytes[5] = uint8_t(Message::Input);
  assert(!packet.decode(dst));
  packet.bytes[5] = uint8_t(Message::Input64);
  packet.word(6, Packet::extendedSize);
  packet.size = Packet::header + Packet::extendedSize;
  assert(!packet.decode(dst));
}
