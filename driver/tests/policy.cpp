#include "domain/protocol/adapter.hpp"
#include "features/profiles/profiles.hpp"
#include <cassert>

void policyTests() {
  Interface i{3, 8, 0, 255, 71, 208, 138, 7, 64};
  assert(probe(i) == &gip());
  i.out = 0;
  assert(!probe(i));
  i.sub = 93;
  i.proto = 1;
  assert(probe(i) == &xbox360());
  i.cls = 3;
  assert(!probe(i));
  Profiles profiles;
  ControllerDescriptor d;
  d.protocol = Protocol::Gip;
  assert(!profiles.allows(d));
  d.identity.vid = 8406;
  d.identity.pid = 8204;
  assert(profiles.allows(d));
  d.protocol = Protocol::X360;
  assert(!profiles.allows(d));
}
