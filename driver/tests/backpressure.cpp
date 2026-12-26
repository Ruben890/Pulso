#include "infrastructure/share/server.hpp"
#include <cassert>

void slowClientTests() {
  alarm(20);
  using namespace share;
  auto session = (uint64_t(getpid()) << 32) + 200;
  Server server(session, [](auto) { assert(false); });
  int slow = join(session), fast = join(session);
  assert(slow >= 0 && fast >= 0);
  int limit = 1024;
  assert(setsockopt(slow, SOL_SOCKET, SO_RCVBUF, &limit, sizeof(limit)) == 0);
  std::array<uint8_t, 1024> bytes{};
  Frame frame;
  for (unsigned n = 0; n < 2048; n++) {
    bytes.front() = uint8_t(n);
    server.publish(bytes, nullptr);
    assert(receive(fast, frame) && frame.data.front() == bytes.front());
  }
  pollfd event{slow, POLLIN, 0};
  assert(poll(&event, 1, 2000) > 0);
  assert(event.revents & POLLHUP);
  close(slow);
  int again = join(session);
  assert(again >= 0);
  server.publish(bytes, nullptr);
  assert(receive(fast, frame) && receive(again, frame));
  close(fast);
  close(again);
  alarm(0);
}
