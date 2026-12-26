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
  assert(a.receive(input).data[2] == 7 && a.status() == Stage::InputActive && gip().parse(input));
  assert(!a.hasIdentification());
  Bytes first{4, 240, 5, 144, 0, 32};
  first.resize(22);
  assert(a.receive(first).data == Bytes({1, 32, 5, 9, 0, 4, 32, 16, 0, 0, 0, 16, 0}));
  Bytes second{4, 176, 6, 144, 0, 17};
  second.resize(22);
  assert(a.receive(second).data.empty());
  second[5] = 16;
  assert(a.receive(second).data == Bytes({1, 32, 6, 9, 0, 4, 32, 32, 0, 0, 0, 0, 0}));
  assert(!a.hasIdentification());
  assert(!a.receive(Bytes{4, 176, 7, 128, 0, 32}).data.empty() && a.hasIdentification());
  assert(a.requestIdentity().data.empty());
  Identification timeout;
  auto now = std::chrono::steady_clock::now();
  assert(timeout.accept(std::span(first).subspan(3), true, true, now));
  assert(!timeout.accept(std::span(second).subspan(3), true, false, now + std::chrono::seconds(2)));
  Engine retry;
  retry.discover();
  retry.opened();
  retry.start();
  retry.started();
  assert(retry.requestIdentity(now).data.empty());
  retry.receive(hello);
  retry.start();
  retry.started();
  using namespace std::chrono_literals;
  assert(retry.requestIdentity(now).data == Bytes({4, 32, 3, 0}));
  assert(retry.requestIdentity(now + 1s).data.empty());
  assert(retry.requestIdentity(now + 2s).data[2] == 4);
  assert(retry.requestIdentity(now + 5s).data.empty());
  assert(retry.requestIdentity(now + 6s).data[2] == 5);
  assert(retry.requestIdentity(now + 30s).data.empty());
  Bytes identify{4, 48, 9, 37};
  identify.resize(36);
  identify[26] = 32;
  identify[28] = 34;
  identify.insert(identify.end(), {1, 9, 2, 32, 7});
  assert(!retry.receive(identify).data.empty());
  assert(retry.identity().outputCapabilities().front() == 9);
  assert(retry.identity().inputCapabilities().size() == 2);
  identify[38] = 3;
  assert(retry.receive(identify).data.empty());
  assert(retry.identity().inputCapabilities().size() == 2);
  for (int i = 0; i < 300; i++)
    assert(a.rumble(30, 20, 1).data[2] != 0);
  assert(b.status() == Stage::Disconnected && b.start().data.empty() && b.status() == Stage::Failed);
  a.lost();
  assert(!a.hasIdentification());
  assert(a.rumble(1, 1, 1).data.empty());
}
