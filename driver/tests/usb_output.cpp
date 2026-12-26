#include "infrastructure/usb/output.hpp"
#include <cassert>
#include <future>

void usbOutputTests() {
  using namespace std::chrono_literals;
  using Kind = usb::Output::Kind;
  std::promise<void> started, release, finished;
  auto gate = release.get_future();
  std::array<int, 18> seen{};
  size_t index = 0;
  usb::Output queue([&](auto bytes) {
    assert(index < seen.size());
    seen[index++] = bytes.front();
    if (index == 1) {
      started.set_value();
      gate.wait();
    }
    if (index == seen.size())
      finished.set_value();
    return 0;
  });
  auto push = [&](uint8_t value, Kind kind) { return queue.push({&value, 1}, kind); };
  assert(push(1, Kind::Control));
  assert(started.get_future().wait_for(2s) == std::future_status::ready);
  for (int n = 0; n < 16; ++n)
    assert(push(10 + n, Kind::Control));
  assert(!push(90, Kind::Control));
  for (int n = 0; n < 1000; ++n)
    assert(push(3, Kind::Effect));
  assert(push(0, Kind::Stop));
  assert(!queue.push(std::array<uint8_t, 65>{}, Kind::Control));
  release.set_value();
  assert(finished.get_future().wait_for(2s) == std::future_status::ready);
  assert(seen[0] == 1 && seen[1] == 0);
  for (int n = 0; n < 16; ++n)
    assert(seen[n + 2] == 10 + n);
  usb::Output broken([](auto) { return -1; });
  assert(broken.push(std::array<uint8_t, 1>{}, Kind::Control));
  for (int i = 0; i < 200 && broken.healthy(); ++i)
    std::this_thread::sleep_for(2ms);
  assert(!broken.healthy() && !broken.push(std::array<uint8_t, 1>{}, Kind::Control));
}
