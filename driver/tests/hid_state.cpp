#include "domain/protocol/hid_state.hpp"
#include <cassert>

void hidStateTests() {
  hid::Layout wide;
  wide.bits[1] = wide.bits[2] = 8;
  wide.fields.push_back({0x90040, 0, 1, 1, 0, 1, 0, 0, false});
  wide.fields.push_back({0x90011, 0, 1, 2, 0, 1, 0, 0, false});
  hid::StateReader extended(wide, false);
  assert(extended.decode(wide, 1, Bytes{1, 1})->buttons == (uint64_t{1} << 63));
  auto combined = extended.decode(wide, 2, Bytes{2, 1});
  assert(combined && combined->buttons == ((uint64_t{1} << 63) | 65536));
  ControllerConfiguration config{};
  config.buttonMap = {1, 0};
  assert(calibrated(*combined, config).buttons == combined->buttons);
  assert(extended.decode(wide, 1, Bytes{1, 0})->buttons == 65536);
  config.buttonMap.clear();
  for (unsigned i = 0; i < 64; ++i)
    config.buttonMap.push_back(i);
  std::swap(config.buttonMap[63], config.buttonMap[31]);
  assert(calibrated(*combined, config).buttons == ((uint64_t{1} << 31) | 65536));
  config.buttonMap.resize(10);
  combined->buttons |= 1024;
  assert(calibrated(*combined, config).buttons == combined->buttons);
  hid::Layout layout;
  layout.bits[1] = 80;
  constexpr std::array<unsigned, 10> usages{0x10030, 0x10031, 0x10032, 0x10035, 0x200c5,
                                            0x200c4, 0x10039, 0x90001, 0x90004, 0x9000f};
  for (unsigned i = 0; i < usages.size(); ++i)
    layout.fields.push_back({usages[i], 8 * i, 8, 1, i == 6 ? 1 : 0, 255, 0, 0, false});
  hid::StateReader reader(layout, true);
  Bytes report{1, 0, 0, 255, 255, 255, 0, 1, 1, 1, 1};
  auto input = reader.decode(layout, 1, report, true);
  assert(input && input->buttons == 133 && input->hat == 0);
  assert(input->axes[0] == -32768 && input->axes[1] == 32767 && input->axes[2] == 32767 &&
         input->axes[3] == -32768);
  assert(input->triggers[0] == 1023 && input->triggers[1] == 0);
  report = {1, 128, 128, 128, 128, 0, 255, 0, 0, 0, 0};
  input = reader.decode(layout, 1, report);
  assert(input && input->hat == 8 && input->buttons == 0 && input->triggers[1] == 1023);
  assert(!reader.decode(layout, 256, report));
  report[0] = 2;
  assert(!reader.decode(layout, 1, report));
  report.pop_back();
  assert(!reader.decode(layout, 1, report));
}
