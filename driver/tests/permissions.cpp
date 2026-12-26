#include "infrastructure/share/server.hpp"
#include <cassert>
#include <future>

void permissionTests() {
  using namespace share;
  auto session = (uint64_t(getpid()) << 32) + 100;
  std::promise<size_t> received;
  auto result = received.get_future();
  std::promise<bool> stopped;
  auto halt = stopped.get_future();
  Server server(
      session,
      [&](auto value) {
        if (!value[8] && !value[9])
          stopped.set_value(!value[6] && !value[7]);
        else
          received.set_value(value.size());
      },
      getpid());
  Access permission{};
  int client = join(session, &permission);
  assert(client >= 0 && permission == Access::Rumble);
  Frame f;
  f.length = 13;
  f.data = {9, 0, 1, 9, 0, 3, 0, 0, 10, 20, 100, 0, 0};
  Packet p;
  p.encode(f, Message::Output, 1);
  for (size_t i = 0; i < p.size; ++i)
    assert(write(client, p.bytes.data() + i, 1) == 1);
  assert(result.wait_for(std::chrono::seconds(2)) == std::future_status::ready && result.get() == 13);
  assert(p.sendTo(client));
  pollfd event{client, POLLIN, 0};
  assert(poll(&event, 1, 2000) > 0 && !receive(client, f));
  close(client);
  assert(halt.wait_for(std::chrono::seconds(2)) == std::future_status::ready && halt.get());
  Server readOnly(session + 1, [](auto) { assert(false); });
  client = join(session + 1, &permission);
  assert(client >= 0 && permission == Access::Read && p.sendTo(client));
  event = {client, POLLIN, 0};
  assert(poll(&event, 1, 2000) > 0 && !receive(client, f));
  close(client);
}
