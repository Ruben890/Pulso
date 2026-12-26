#include "domain/protocol/receiver.hpp"
#include <cassert>

void receiverTests() {
  using namespace xboxreceiver;
  using Event = Slot::Event;
  ControllerIdentity id;
  id.vid = 0x045e;
  id.pid = 0x0719;
  std::array<Slot, 4> players{};
  for (int i = 0; i < 4; ++i) {
    Interface p{1, i * 2, 0, 255, 93, 129, uint8_t(129 + 2 * i), uint8_t(1 + 2 * i), 32};
    assert(slot(id, p) == unsigned(i));
    p.proto = 1;
    assert(!slot(id, p));
  }
  assert(!slot({}, Interface{1, 0, 0, 255, 93, 129, 129, 1, 32}));
  std::array<uint8_t, 29> input{0, 1, 0, 0, 0, 20, 0, 16};
  auto &a = players[2];
  assert(a.consume(input) == Event::Ignored);
  assert(a.consume(std::array<uint8_t, 2>{8, 128}) == Event::Connected);
  std::array<uint8_t, 29> details{0, 15, 0, 240};
  details[25] = 128;
  assert(a.consume(details) == Event::RequestCapabilities && a.consume(details) == Event::Ignored);
  std::array<uint8_t, 29> caps{0, 5, 0, 0, 0, 18};
  caps[18] = 255;
  assert(a.consume(caps) == Event::Capabilities && a.rumble);
  for (size_t n = 0; n < input.size(); ++n)
    assert(a.consume(std::span(input).first(n)) == Event::Ignored);
  assert(a.consume(input) == Event::Input && a.state.buttons == 1);
  assert(players[0].consume(input) == Event::Ignored && !players[0].state.buttons);
  assert(a.consume(std::array<uint8_t, 2>{8, 0}) == Event::Disconnected && !a.rumble && !a.state.buttons);
}
