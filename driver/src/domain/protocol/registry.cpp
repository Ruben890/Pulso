#include "adapter.hpp"

const Adapter *probe(const Interface &i) {
  for (auto a : {&gip(), &xbox360()})
    if (a->match(i))
      return a;
  return nullptr;
}
