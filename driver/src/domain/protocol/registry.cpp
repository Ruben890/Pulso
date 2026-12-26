#include "adapter.hpp"

const Adapter *probe(const Interface &i) {
  // Interrupt endpoints must be nonzero and directed as declared.
  if (i.alt || (i.in & 0xf0) != 0x80 || !(i.in & 15) || (i.out & 0xf0) || i.size > 1024)
    return nullptr;
  for (auto a : {&gip(), &xbox360()})
    if (a->match(i))
      return a;
  return nullptr;
}
