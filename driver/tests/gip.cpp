#include "domain/protocol/adapter.hpp"
#include <cassert>

void gipTests() {
  // PowerA 20D6:200C, USB interrupt IN, 36 bytes.
  Bytes b{0x20, 0, 6, 32, 0, 0, 0, 0, 0, 0, 1, 4, 66, 254, 234, 242, 111, 249};
  b.resize(36);
  auto s = gip().parse(b);
  assert(s && s->axes[0] == 1025 && s->axes[1] == -446 && s->axes[2] == -3350 && s->axes[3] == -1681);
  assert(s->hat == 8 && s->buttons == 0);
  for (size_t i = 0; i < b.size(); i++)
    assert(!gip().parse({b.data(), i}));
  b[4] = 16;
  b[5] = 9;
  b[6] = 255;
  b[7] = 3;
  s = gip().parse(b);
  assert(s && s->buttons == 1 && s->hat == 1 && s->triggers[0] == 1023);
  b[0] = 7;
  assert(!gip().parse(b));
}
