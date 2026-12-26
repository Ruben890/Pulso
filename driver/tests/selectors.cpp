#include "domain/protocol/hid_state.hpp"
#include <cassert>

void selectorTests() {
  Bytes d{5,   1, 9,   5, 161, 1, 5, 9,  133, 1, 25, 0, 41,  24, 21,  0, 37,  24, 117, 5,
          149, 2, 129, 0, 133, 2, 9, 16, 21,  0, 37, 1, 117, 1,  149, 1, 129, 2,  192};
  auto layout = hid::parse(d);
  assert(layout && layout->arrays.size() == 1 && layout->arrays.front().usages.size() == 25);
  hid::StateReader reader(*layout, false);
  assert(reader.decode(*layout, 1, Bytes{1, 65, 0})->buttons == 3);
  assert(!reader.decode(*layout, 1, Bytes{1, 31, 0}));
  assert(!reader.decode(*layout, 1, Bytes{2, 0, 0}));
  assert(reader.decode(*layout, 2, Bytes{2, 1})->buttons == 32771);
  assert(reader.decode(*layout, 1, Bytes{1, 0, 0})->buttons == 32768);
  assert(reader.decode(*layout, 2, Bytes{2, 0})->buttons == 0);
  unsigned usage{};
  assert(layout->arrays.front().visit(Bytes{1, 24, 0}, [&](auto u) { usage = u; }));
  assert(usage == 0x90018);
  d[19] = 4;
  assert(!hid::parse(d));
  d[19] = 5;
  d[23] = 64;
  layout = hid::parse(d);
  assert(layout && reader.decode(*layout, 1, Bytes{1, 31, 0}));
}
