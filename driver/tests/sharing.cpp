#include "infrastructure/share/gip_output.hpp"
#include "infrastructure/share/server.hpp"
#include <cassert>
#include <chrono>
#include <iostream>
#include <poll.h>

void sharingTests() {
  using Clock = std::chrono::steady_clock;
  auto session = static_cast<uint64_t>(getpid()) << 32;
  share::Server server(session, [](auto) {});
  ControllerState state;
  state.axes = {-321, 123, 0, 0};
  state.triggers = {1023, 0};
  state.buttons = 1;
  std::array<uint8_t, 18> raw{0x20, 0, 1, 14};
  server.publish(raw, &state);
  int first = share::join(session), second = share::join(session);
  assert(first >= 0 && second >= 0);
  share::Frame frame;
  for (int client : {first, second}) {
    pollfd event{client, POLLIN, 0};
    assert(poll(&event, 1, 1500) == 1 && share::receive(client, frame));
    assert(frame.hasState && frame.output.axes == state.axes && frame.data[4] == 0);
    writeGipState(frame.data, frame.output);
    assert(frame.data[4] == 16 && frame.data[6] == 255 && frame.data[7] == 3 && !frame.data[8]);
  }
  std::vector<double> samples;
  for (int i = 0; i < 1000; i++) {
    raw[2] = uint8_t(i);
    auto start = Clock::now();
    server.publish(raw, &state);
    for (int client : {first, second}) {
      assert(share::receive(client, frame) && frame.data[2] == uint8_t(i));
    }
    samples.push_back(std::chrono::duration<double, std::micro>(Clock::now() - start).count());
  }
  std::sort(samples.begin(), samples.end());
  std::cout << "Local IPC · two sequential reads (us), median " << samples[500] << ", p95 " << samples[950]
            << ", p99 " << samples[990] << ", p99.9 " << samples[999] << std::endl;
  close(first);
  server.publish(raw, &state);
  assert(share::receive(second, frame));
  close(second);
}
