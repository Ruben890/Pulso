#include "domain/protocol/hid_state.hpp"
#include <cassert>

void hidStateTests() {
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
