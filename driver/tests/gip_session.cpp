#include "domain/protocol/gip_session.hpp"
#include <cassert>

void handshakeTests() {
  using namespace gipusb;
  Engine a, b;
  a.discover();
  a.opened();
  assert(a.start().data == gip().initialize().data);
  a.started();
  Bytes hello{2, 48, 33, 28};
  hello.resize(32);
  assert(a.receive(hello).data == Bytes({1, 32, 33, 9, 0, 2, 32, 28, 0, 0, 0, 0, 0}));
  assert(a.status() == Stage::Recovering && a.start().data[2] == 2);
  a.started();
  Bytes input{32, 16, 7, 14};
  assert(a.receive(input).data.empty() && a.status() == Stage::Negotiating);
  input.resize(18);
  assert(a.receive(input).data[2] == 7 && a.status() == Stage::Ready && gip().parse(input));
  for (int i = 0; i < 300; i++)
    assert(a.rumble(30, 20, 1).data[2] != 0);
  assert(b.status() == Stage::Disconnected && b.start().data.empty() && b.status() == Stage::Failed);
  a.lost();
  assert(a.rumble(1, 1, 1).data.empty());
}
