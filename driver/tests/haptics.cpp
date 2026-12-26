#include "domain/protocol/usb_haptics.hpp"
#include "domain/protocol/xbox_ble.hpp"
#include "features/haptics/play.hpp"
#include <cassert>

namespace {
struct Fixture {
  unsigned starts{}, stops{};
  bool reject{}, failStop{};

  haptics::Capabilities capabilities() const { return {true, true}; }

  bool start(haptics::Effect) {
    ++starts;
    return !reject;
  }

  bool stop() {
    ++stops;
    return !failStop;
  }
};
} // namespace

void hapticTests() {
  using namespace haptics;
  ControllerDescriptor device{};
  device.port = {1, 0, 0, 255, 0x47, 0xd0, 0x81, 2, 64};
  device.protocol = Protocol::Gip;
  device.identity.vid = 0x20d6;
  device.identity.pid = 0x200c;
  assert(!usbCapabilities(device).rumble);
  device.approved = true;
  assert(usbCapabilities(device).rumble && !usbCapabilities(device).triggers);
  device.identity.vid = 0x045e;
  device.identity.pid = 0x0b12;
  assert(usbCapabilities(device).triggers);
  device.port.out = 0x82;
  assert(!usbCapabilities(device).rumble);
  device.port = {1, 0, 0, 255, 93, 1, 0x81, 2, 32};
  device.protocol = Protocol::X360;
  device.identity.pid = 0x028e;
  assert(usbCapabilities(device).rumble && !usbCapabilities(device).triggers);
  device.state = ControllerConnectionState::Native;
  assert(!usbCapabilities(device).rumble);
  static_assert(xboxble::encode({25, 20, 0, 0, 150, 1}) == xboxble::pulse);
  static_assert(xboxble::encode({0, 0, 80, 60, 51, 1}) == xboxble::Report{3, 15, 80, 60, 0, 0, 6, 0, 0});
  for (auto id : {0x02e0, 0x02fd, 0x0b05, 0x0b13, 0x0b20, 0x0b22}) {
    assert(xboxble::supportsPulse(0x45e, id, true, false, 64));
    assert(!xboxble::supportsPulse(0x45e, id, true, false, 65));
  }
  std::array<std::string_view, 6> args{"0", "100", "1", "0", "150", "3"};
  assert(!parse(args, {true, false}) && !parse(args, {false, true}));
  auto effect = parse(args, {true, true});
  assert(effect);
  for (auto bad : {"-1", "101", "1x", "", "99999"}) {
    args[0] = bad;
    assert(!parse(args, {true, true}));
  }
  Fixture a, b;
  auto elapsed = [](unsigned) { return true; };
  assert(play(a, *effect, elapsed) && a.starts == 3 && a.stops == 3 && b.starts == 0);
  assert(play(b, *effect, [](unsigned ms) { return !ms; }) && b.starts == 1 && b.stops == 1);
  b.reject = true;
  assert(!play(b, *effect, elapsed) && b.stops == 2);
  b.failStop = true;
  assert(!play(b, *effect, elapsed) && b.stops == 4);
  effect->repeats = 4;
  assert(!play(a, *effect, elapsed) && a.starts == 3);
}
