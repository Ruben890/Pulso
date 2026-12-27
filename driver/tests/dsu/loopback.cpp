#include "axis_routes.hpp"
#include "infrastructure/dsu/bridge.h"
#include "infrastructure/dsu/server.hpp"
#include "preview.hpp"
#include "tilt.hpp"
#include <cassert>
#include <chrono>
#include <poll.h>
#include <thread>
#include <zlib.h>

namespace {
struct Client {
  int fd = socket(AF_INET, SOCK_DGRAM, 0);
  sockaddr_in destination{};
  std::array<uint8_t, 128> response{};

  explicit Client(uint16_t port) {
    assert(fd >= 0);
    destination.sin_family = AF_INET;
    destination.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    destination.sin_port = htons(port);
    assert(connect(fd, reinterpret_cast<sockaddr *>(&destination), sizeof(destination)) == 0);
  }

  ~Client() { close(fd); }

  void request(uint8_t type, uint8_t flags = 0, uint8_t slot = 0, bool corrupt = false) {
    std::array<uint8_t, 28> query{'D', 'S', 'U', 'C', 233, 3,    12, 0,  0, 0,     0,
                                  0,   3,   0,   0,   0,   type, 0,  16, 0, flags, slot};
    size_t count = 28;
    if (type == 0) {
      query[6] = 4;
      count = 20;
    } else if (type == 1) {
      query[20] = 4;
      query[25] = 1;
      query[26] = 2;
      query[27] = 3;
    }
    auto crc = crc32(0, query.data(), count);
    for (int i = 0; i < 4; ++i)
      query[8 + i] = uint8_t(crc >> (8 * i));
    if (corrupt)
      query[10] ^= 1;
    assert(send(fd, query.data(), count, 0) == ssize_t(count));
    usleep(5000);
  }

  bool ready(int timeout = 50) const {
    pollfd event{fd, POLLIN, 0};
    return poll(&event, 1, timeout) > 0;
  }

  void receive(int length) {
    assert(ready(1000));
    assert(recv(fd, response.data(), response.size(), 0) == length);
    assert(dsu::read(response, 0) == 0x53555344);
    auto crc = dsu::read(response, 8);
    std::fill_n(response.begin() + 8, 4, 0);
    assert(crc == crc32(0, response.data(), length));
  }
};

void subscriptions(uint16_t port) {
  dsu::Server server(12);
  assert(server.open(port));
  Client a(port), b(port);
  dsu::Server::Devices devices{};
  for (uint8_t i = 0; i < 4; ++i) {
    devices[i].connected = true;
    devices[i].address[5] = i + 1;
    devices[i].motion.gyro[0] = 10 + i;
  }
  a.request(0);
  a.request(1);
  server.tick(devices, 10);
  a.receive(22);
  for (int i = 0; i < 4; i++) {
    a.receive(32);
    assert(a.response[20] == i && a.response[21] == 2);
  }
  a.request(2, 0, 0, true);
  a.request(2, 1, 4);
  server.tick(devices, 20);
  assert(!a.ready());
  a.request(2);
  b.request(2, 1, 2);
  assert(server.tick(devices, 30) == 2);
  for (int i = 0; i < 4; i++) {
    a.receive(100);
    assert(a.response[20] == i && std::bit_cast<float>(dsu::read(a.response, 88)) == 10 + i);
  }
  b.receive(100);
  assert(b.response[20] == 2 && !b.ready());
  devices[2] = {};
  assert(server.tick(devices, 100) == 1);
  b.receive(100);
  assert(b.response[31] == 0);
  assert(server.tick(devices, 5000031) == 0);
  devices[2].connected = true;
  b.request(2, 1, 2);
  assert(server.tick(devices, 6000000) == 1);
  b.receive(100);
  assert(b.response[31] == 1);

  // A second subscriber must still get data after 200 renewals in the same budget window.
  for (unsigned tick = 1; tick <= 50; ++tick) {
    for (unsigned renewal = 0; renewal < 4; ++renewal)
      b.request(2, 1, 2);
    server.tick(devices, 6000000 + tick * 10000);
    b.receive(100);
  }
  a.request(2, 1, 0);
  assert(server.tick(devices, 6510000) == 2);
  a.receive(100);
  assert(a.response[20] == 0 && a.response[31] == 1);
}

void publish(uint16_t port) {
  auto *server = pulso_start(port, 100);
  assert(server && !pulso_start(port, 100));
  PulsoProfile profile{};
  profile.pitch = 180;
  pulso_configure(server, 0, profile);
  PulsoInput input{};
  input.ly = 32767;
  pulso_input(server, 0, input);
  Client client(port);
  client.request(2, 1, 0);
  client.receive(100);
  assert(std::bit_cast<float>(dsu::read(client.response, 88)) > 179);
  auto previous = dsu::read(client.response, 68);
  client.receive(100);
  assert(dsu::read(client.response, 68) > previous && pulso_clients(server) == 1);
  std::this_thread::sleep_for(std::chrono::milliseconds(650));
  const auto held = pulso_monitor(server, 0);
  assert(held.physical && held.gx > 179);
  profile.source = 1;
  pulso_configure(server, 0, profile);
  input.physical = 1;
  input.gx = 41;
  input.ay = 1;
  pulso_input(server, 0, input);
  for (int i = 0; i < 150; ++i) {
    client.receive(100);
    if (std::bit_cast<float>(dsu::read(client.response, 88)) == 41)
      break;
  }
  assert(std::bit_cast<float>(dsu::read(client.response, 88)) == 41);
  std::this_thread::sleep_for(std::chrono::milliseconds(650));
  const auto idle = pulso_monitor(server, 0);
  assert(idle.physical && idle.gx == 0 && idle.ay == 1);
  input.gx = 32;
  pulso_input(server, 0, input);
  for (int i = 0; i < 100 && pulso_monitor(server, 0).gx != 32; ++i)
    std::this_thread::sleep_for(std::chrono::milliseconds(5));
  assert(pulso_monitor(server, 0).gx == 32);
  pulso_reset(server, 0);
  assert(!pulso_monitor(server, 0).physical);
  for (int i = 0; i < 150 && client.response[31]; ++i)
    client.receive(100);
  assert(client.response[31] == 0);
  pulso_end(server);
}
} // namespace

int main() {
  previewTests();
  tiltTests();
  axisRouteTests();
  const auto port = uint16_t(40000 + getpid() % 20000);
  subscriptions(port);
  publish(port);
}
