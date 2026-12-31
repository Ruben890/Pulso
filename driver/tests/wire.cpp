#include "infrastructure/share/channel.hpp"
#include <cassert>

static_assert(share::Message::Hello == share::Message{1});
static_assert(share::Message::Raw == share::Message{2});
static_assert(share::Message::Input == share::Message{3});
static_assert(share::Message::Output == share::Message{4});
static_assert(share::Message::Input64 == share::Message{5});

namespace share {
void fragments() {
  int sockets[2];
  assert(socketpair(AF_UNIX, SOCK_STREAM, 0, sockets) == 0);
  Frame f;
  f.length = 2;
  f.data[1] = 55;
  f.output.axes[2] = -123;
  Packet packet;
  packet.encode(f, Message::Input, 0x12345678);
  Reader reader;
  Frame rejected;
  assert(!reader.packet.decode(rejected));
  auto malformed = packet;
  malformed.size = Packet::header - 1;
  assert(!malformed.decode(rejected));
  malformed.size = SIZE_MAX;
  assert(!malformed.decode(rejected));
  malformed = packet;
  malformed.bytes[Packet::header + 2] = 9;
  assert(!malformed.decode(rejected) && !rejected.hasState);
  for (size_t i = 0; i < packet.size; i++) {
    assert(write(sockets[0], packet.bytes.data() + i, 1) == 1);
    assert(reader.readSome(sockets[1]) ==
           (i + 1 == packet.size ? Reader::Result::Complete : Reader::Result::Pending));
    if (i + 1 != packet.size)
      assert(!reader.packet.decode(rejected));
  }
  Frame output;
  assert(reader.packet.id() == 0x12345678 && reader.packet.decode(output) && output.output.axes[2] == -123 &&
         output.data[1] == 55);
  static_assert(nextRequest(UINT32_MAX) == 1 && nextRequest(0) == 1);
  f.length = 1;
  packet.encode(f, Message::Raw, 2);
  assert(packet.sendTo(sockets[0]) && reader.read(sockets[1], true));
  assert(reader.packet.id() == 2 && reader.packet.decode(output) && output.length == 1);
  packet.word(6, 65535);
  assert(!packet.parseHeader());
  close(sockets[0]);
  close(sockets[1]);
}
} // namespace share

void wireTests() {
  share::fragments();
  Bytes command{9, 0, 1, 9, 0, 15, 0, 0, 45, 55, 10, 0, 0};
  assert(share::rumble(command));
  auto sdl = command;
  sdl[10] = 255;
  sdl[12] = 0xeb;
  assert(!share::rumble(sdl));
  assert(share::normalizeRumble(sdl) && sdl[10] == 100 && sdl[12] == 0);
  sdl[12] = 1;
  assert(!share::normalizeRumble(sdl));
  sdl[12] = 0;
  sdl[10] = 0;
  assert(!share::normalizeRumble(sdl));
  command[0] = 5;
  assert(!share::rumble(command));
}
