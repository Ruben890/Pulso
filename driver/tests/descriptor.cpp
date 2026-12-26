#include "domain/protocol/adapter.hpp"
#include "domain/protocol/hid_descriptor.hpp"
#include "infrastructure/hid/bridge.hpp"
#include <cassert>

void descriptorTests() {
  hid::Field malformed{};
  assert(!malformed.read(Bytes{1}));
  malformed.width = 33;
  assert(!malformed.read(Bytes(8)));
  malformed.width = 1;
  malformed.offset = UINT32_MAX;
  assert(!malformed.read(Bytes{1}));
  for (int count : {16, 17, 32, 63, 64}) {
    auto caps = gip().capabilities();
    caps.buttons = count;
    auto parsed = hid::parse(descriptor(caps, true));
    assert(parsed && parsed->capabilities.buttons == count);
    ControllerState state{};
    state.buttons = UINT64_MAX;
    state.axes[0] = -1234;
    auto bytes = encode(state, count);
    assert(bytes.size() == (count > 16 ? 22 : 16));
    assert(parsed->bits[1] == 8 * (bytes.size() - 1));
    assert(parsed->fields.at(count - 1).read(bytes) == 1);
    assert(parsed->fields.at(count + 1).read(bytes) == -1234);
    if (count == 17)
      assert(bytes[3] == 1 && !bytes[8]);
  }
  auto d = descriptor(gip().capabilities());
  auto layout = hid::parse(d);
  auto outputs = hid::parse(descriptor(gip().capabilities(), true));
  assert(layout && outputs && outputs->bits == layout->bits);
  assert(layout && layout->capabilities.buttons == 10 && layout->capabilities.axes == 6 &&
         layout->capabilities.hat);
  ControllerState s;
  s.axes[0] = -1234;
  auto b = encode(s);
  assert(layout->fields.at(11).read(b) == -1234);
  b[0] = 2;
  assert(!layout->fields.at(11).read(b));
  for (size_t n = 0; n < d.size(); n++)
    assert(!hid::parse({d.data(), n}));
  auto trailing = d;
  trailing.insert(trailing.end(), {25, 1});
  assert(!hid::parse(trailing));
  trailing = d;
  trailing.insert(trailing.end(), {145, 2});
  assert(!hid::parse(trailing));
  d[3] = 6;
  assert(!hid::parse(d));
  Bytes mouse{5, 1, 9, 4, 161, 1, 9, 48, 21, 129, 37, 127, 117, 8, 149, 1, 129, 6, 192};
  auto relative = hid::parse(mouse);
  assert(relative && relative->fields.front().relative && relative->fields.front().read(Bytes{255}) == -1);
}
