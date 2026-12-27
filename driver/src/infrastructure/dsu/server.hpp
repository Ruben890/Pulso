#pragma once
#include "domain/dsu/protocol.hpp"
#include <arpa/inet.h>
#include <fcntl.h>
#include <unistd.h>

namespace dsu {
class Server {
  struct Client {
    sockaddr_in peer{};
    std::array<uint64_t, capacity> expiry{};
    std::array<uint32_t, capacity> sequence{};

    bool active(uint64_t now) const { return *std::max_element(expiry.begin(), expiry.end()) > now; }
  };

  int fd = -1;
  uint32_t identity;
  std::array<Client, 8> clients{};
  uint64_t reset{};
  // Emulators can renew a subscription on every input poll, independently of the output rate.
  static constexpr unsigned requestsPerSecond = 2048;
  static constexpr unsigned requestsPerTick = 64;
  unsigned budget{};

  void send(const sockaddr_in &peer, const Packet &packet) const {
    sendto(fd, packet.bytes.data(), packet.length, MSG_DONTWAIT, reinterpret_cast<const sockaddr *>(&peer),
           sizeof(peer));
  }

  void subscribe(const sockaddr_in &peer, uint8_t mask, uint64_t now) {
    Client *available = nullptr;
    for (auto &c : clients) {
      if (c.peer.sin_addr.s_addr == peer.sin_addr.s_addr && c.peer.sin_port == peer.sin_port) {
        available = &c;
        break;
      }
      if (!c.active(now))
        available = &c;
    }
    if (!available)
      return;
    if (!available->active(now))
      *available = Client{peer};
    for (size_t i = 0; i < capacity; ++i)
      if (mask & (1 << i))
        available->expiry[i] = now + 5000000;
  }

public:
  using Devices = std::array<Device, capacity>;

  explicit Server(uint32_t id) : identity(id) {}

  Server(const Server &) = delete;
  Server &operator=(const Server &) = delete;

  ~Server() {
    if (fd >= 0)
      close(fd);
  }

  bool open(uint16_t port) {
    if (fd >= 0 || port < 1024)
      return false;
    fd = socket(AF_INET, SOCK_DGRAM, 0);
    if (fd < 0 || fcntl(fd, F_SETFD, FD_CLOEXEC) < 0)
      return false;
    sockaddr_in local{};
    local.sin_family = AF_INET;
    local.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    local.sin_port = htons(port);
    return bind(fd, reinterpret_cast<const sockaddr *>(&local), sizeof(local)) == 0;
  }

  unsigned tick(const Devices &devices, uint64_t now) {
    if (fd < 0)
      return 0;
    if (now >= reset) {
      budget = requestsPerSecond;
      reset = now + 1000000;
    }
    for (unsigned n = 0; n < requestsPerTick && budget; ++n) {
      std::array<uint8_t, 29> bytes{};
      sockaddr_in peer{};
      socklen_t length = sizeof(peer);
      auto count = recvfrom(fd, bytes.data(), bytes.size(), MSG_DONTWAIT, reinterpret_cast<sockaddr *>(&peer),
                            &length);
      if (count < 0)
        break;
      --budget;
      if (peer.sin_addr.s_addr != htonl(INADDR_LOOPBACK) || peer.sin_port == 0)
        continue;
      auto request = parse({bytes.data(), size_t(count)});
      if (!request)
        continue;
      if (request->type == Type::Version) {
        send(peer, {Type::Version, identity, 0, {}, 0, 0});
        continue;
      }
      uint8_t mask{};
      for (size_t i = 0; i < capacity; ++i) {
        if (!(request->slots & (1 << i)))
          continue;
        if (request->type == Type::Ports)
          send(peer, {Type::Ports, identity, uint8_t(i), devices[i], 0, 0});
        else if (devices[i].connected && (!request->address || *request->address == devices[i].address))
          mask |= 1 << i;
      }
      if (mask)
        subscribe(peer, mask, now);
    }
    unsigned total{};
    for (auto &c : clients) {
      if (!c.active(now))
        continue;
      for (size_t i = 0; i < capacity; ++i) {
        if (c.expiry[i] <= now)
          continue;
        send(c.peer, {Type::Data, identity, uint8_t(i), devices[i], ++c.sequence[i], now});
        if (!devices[i].connected)
          c.expiry[i] = 0;
      }
      if (c.active(now))
        ++total;
    }
    return total;
  }
};
} // namespace dsu
