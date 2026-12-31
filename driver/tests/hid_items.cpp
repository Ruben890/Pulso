#include "domain/protocol/hid_descriptor.hpp"
#include <cassert>

void hidItemTests() {
  const Bytes prefix{5, 1, 9, 5, 161, 1, 133, 2, 117, 8, 149, 1};
  auto parse = [&](Bytes body) {
    auto bytes = prefix;
    bytes.insert(bytes.end(), body.begin(), body.end());
    bytes.push_back(192);
    return hid::parse(bytes);
  };
  const auto layout = parse({164, 9, 48, 129, 2, 145, 2, 177, 2, 180});
  assert(layout && layout->fields.size() == 1 && layout->bits[2] == 8 && layout->featureBits[2] == 8 &&
         layout->outputBits[2] == 8);
  assert(!parse({180, 9, 48, 129, 2}));
  assert(!parse({164, 9, 48, 129, 2}));
  assert(!parse({9, 48, 254, 0, 129, 2}));
  assert(!parse({9, 48, 240, 129, 2}));
  assert(parse({9, 48, 244, 129, 2}));
  assert(!parse({25, 2, 41, 1, 129, 2}));
  assert(!parse({133, 0, 9, 48, 129, 2}));
  assert(!parse({117, 33, 9, 48, 129, 2}));
  assert(!hid::parse(Bytes(65536)));
}
