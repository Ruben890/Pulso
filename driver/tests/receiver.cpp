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
  assert(!a.motors(10, 20) && !a.led(0));
  assert(a.consume(input) == Event::Ignored);
  assert(a.consume(std::array<uint8_t, 2>{8, 128}) == Event::Connected);
  std::array<uint8_t, 29> details{0, 15, 0, 240};
  details[17] = 255;
  details[25] = 128;
  assert(a.consume(details) == Event::RequestCapabilities && a.consume(details) == Event::Ignored);
  assert(a.battery == 100);
  std::array<uint8_t, 29> caps{0, 5, 0, 0, 0, 18};
  assert(!a.motors(10, 20));
  assert(!a.led(4) && a.led(2)->at(3) == 0x48);
  std::array<uint8_t, 29> power{0, 0, 0, 0x13, 128};
  assert(a.consume(power) == Event::Battery && a.battery == 50);
  caps[18] = 255;
  assert(a.consume(caps) == Event::Capabilities && a.rumble);
  assert(!a.motors(101, 50) && a.motors(100, 50)->at(5) == 255 && a.motors(100, 50)->at(6) == 128);
  assert(a.motors(0, 0)->at(5) == 0);
  for (size_t n = 0; n < input.size(); ++n)
    assert(a.consume(std::span(input).first(n)) == Event::Ignored);
  assert(a.consume(input) == Event::Input && a.state.buttons == 1);
  assert(players[0].consume(input) == Event::Ignored && !players[0].state.buttons);
  assert(a.consume(std::array<uint8_t, 2>{8, 0}) == Event::Disconnected && !a.rumble && !a.state.buttons &&
         !a.battery && !a.led(1));
  for (auto &player : players) {
    assert(player.consume(std::array<uint8_t, 2>{8, 128}) == Event::Connected);
    assert(player.consume(caps) == Event::Ignored && !player.rumble);
    assert(player.consume(input) == Event::Input);
  }
  assert(a.consume(std::array<uint8_t, 2>{8, 0}) == Event::Disconnected);
  assert(players[0].state.buttons && players[1].state.buttons && players[3].state.buttons);
}
