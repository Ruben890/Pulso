#include "domain/protocol/switch.hpp"
#include "switch_imu.hpp"
#include <cassert>

void switchTests() {
  switchImuTests();
  using namespace nintendo;
  static_assert(model(0x057e, 0x2006) == Model::Left);
  static_assert(model(0x057e, 0x2007) == Model::Right);
  static_assert(model(0x057e, 0x2009) == Model::Pro);
  static_assert(model(1, 0x2009) == Model::Other);
  Bytes packet{0x30, 1, 0x70, 0x84, 0, 0x82, 0, 8, 128, 255, 15, 128, 0, 255, 255};
  packet.resize(49);
  packet.back() = 128;
  auto sample = decode(Model::Pro, packet);
  assert(sample && sample->charging && sample->battery == 75);
  assert(sample->motion[0].acceleration[0] == -1 && sample->motion[2].rotation[2] == -32768);
  assert(sample->input.axes[0] == 0 && sample->input.axes[2] == 32752 && sample->input.hat == 0);
  for (size_t i = 0; i < packet.size(); ++i)
    assert(!decode(Model::Pro, {packet.data(), i}));
  Pair pair;
  assert(!pair.update(Model::Pro, packet));
  assert(pair.update(Model::Right, packet) && !pair.combined().buttons);
  assert(pair.update(Model::Left, packet));
  auto state = pair.combined();
  assert(state.buttons == 1 && state.triggers[0] == 1023 && state.triggers[1] == 1023);
  pair.disconnect(Model::Left);
  assert(!pair.combined().buttons && pair.combined().hat == 8 && pair.combined().axes[2] == 0);
  packet[0] = 0x21;
  assert(!pair.update(Model::Left, packet));
  packet[0] = 0x30;
  assert(pair.update(Model::Left, packet) && pair.combined().buttons == 1);
}
