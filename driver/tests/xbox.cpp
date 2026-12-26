#include "domain/protocol/adapter.hpp"
#include <cassert>

void xboxTests() {
  Bytes b(20);
  b[1] = 20;
  b[2] = 6;
  b[3] = 0x84;
  b[5] = 255;
  auto s = xbox360().parse(b);
  assert(s && s->buttons == 1032 && s->hat == 5 && s->triggers[1] == 1023);
  b.pop_back();
  assert(!xbox360().parse(b));
  assert(xbox360().rumble(255, 1).data == Bytes({0, 8, 0, 255, 1, 0, 0, 0}));
  assert(xbox360().led(6).data == Bytes({1, 3, 6}));
  assert(xbox360().led(16).data.empty());
  assert(xbox360().initialize().data.empty());
}
