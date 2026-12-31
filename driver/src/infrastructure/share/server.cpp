#include "server.hpp"
#include "const/errors.hpp"
#include "launch_registry.hpp"
#include <algorithm>
#include <map>
#include <poll.h>
#include <stdexcept>

namespace share {
namespace {
struct Connection {
  Reader reader;
  bool writable = false, vibrating = false;
  uint32_t request = 0;
  std::filesystem::path executable;
  pid_t process{};
  std::chrono::steady_clock::time_point nextOutput{};
};
} // namespace

Server::Server(uint64_t session, Writer write, pid_t writer, int registry, bool expire)
    : addr(address(session)), wideAddr(address(session, InputFormat::Extended)), expireWhenIdle(expire) {
  if (!addr.sun_path[0] || !wideAddr.sun_path[0])
    throw std::runtime_error(pulso::shareErrors::invalidLocalSocketDirectory);
  // Only the process that has already claimed this USB interface can listen.
  unlink(addr.sun_path);
  unlink(wideAddr.sun_path);
  wideListener = socket(AF_UNIX, SOCK_STREAM, 0);
  listener = socket(AF_UNIX, SOCK_STREAM, 0);
  if (listener < 0 || bind(listener, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)) ||
      listen(listener, 12) || wideListener < 0 ||
      bind(wideListener, reinterpret_cast<sockaddr *>(&wideAddr), sizeof(wideAddr)) ||
      listen(wideListener, 12)) {
    if (wideListener >= 0)
      close(wideListener);
    unlink(wideAddr.sun_path);
    unlink(addr.sun_path);
    if (listener >= 0)
      close(listener);
    throw std::runtime_error(pulso::shareErrors::cannotShareUsb);
  }
  try {
    worker = std::jthread(
        [this, write, writer, registry](std::stop_token stop) { serve(stop, write, writer, registry); });
  } catch (...) {
    close(listener);
    close(wideListener);
    unlink(wideAddr.sun_path);
    unlink(addr.sun_path);
    throw;
  }
}

Server::~Server() {
  worker.request_stop();
  worker.join();
  for (auto client : clients)
    close(client.fd);
  close(wideListener);
  unlink(wideAddr.sun_path);
  close(listener);
  unlink(addr.sun_path);
}

void Server::publish(std::span<const uint8_t> report, const ControllerState *state) {
  Frame frame;
  if (report.empty() || report.size() > frame.data.size())
    return;
  frame.length = report.size();
  std::copy(report.begin(), report.end(), frame.data.begin());
  std::lock_guard lock(mutex);
  if (state) {
    frame.output = *state;
    frame.hasState = 1;
    latest = frame;
    if (!clients.empty() && activity.changed(*state))
      input.store(true, std::memory_order_relaxed);
  }
  if (clients.empty())
    return;
  Packet packet;
  ++sequence;
  for (auto client : clients) {
    auto type = state ? client.inputType : Message::Raw;
    if (packet.type() != type)
      packet.encode(frame, type, sequence);
    packet.sendTo(client.fd);
  }
}

void Server::serve(std::stop_token stop, Writer write, pid_t writer, int registry) {
  using Clock = std::chrono::steady_clock;
  auto last = Clock::now();
  LaunchRegistry grants(registry);
  ProcessGrant direct(writer);
  GameActivity power;
  std::map<int, Connection> connections;
  int owner = -1;
  Clock::time_point expires{};
  constexpr std::array<uint8_t, 13> silence{9, 0, 1, 9, 0, 15, 0, 0, 0, 0, 0, 0, 0};
  auto halt = [&] {
    if (owner >= 0)
      write(silence);
    owner = -1;
  };
  while (!stop.stop_requested()) {
    std::array<pollfd, 18> events{};
    events[0] = {listener, POLLIN, 0};
    events[1] = {wideListener, POLLIN, 0};
    size_t count = 2;
    for (auto client : clients)
      events[count++] = {client.fd, POLLIN, 0};
    // Keep power management off the USB delivery thread.
    const bool changed = input.exchange(false, std::memory_order_relaxed);
    if (!clients.empty()) {
      last = Clock::now();
      power.update(changed, last);
    } else {
      power.release();
    }
    if (expireWhenIdle && Clock::now() - last > std::chrono::seconds(15)) {
      idle = true;
      return;
    }
    if (poll(events.data(), count, 150) < 0)
      continue;
    for (size_t i = 2; i < count; i++) {
      auto [fd, flags, ready] = events[i];
      (void)flags;
      auto &conn = connections.at(fd);
      if (owner >= 0 && Clock::now() >= expires)
        owner = -1;
      bool revoked =
          conn.writable && registry >= 0 && conn.process != getpid() && !grants.permits(conn.executable);
      if (!revoked && !conn.reader.expired()) {
        if (!ready)
          continue;
        if (ready & POLLIN && conn.writable) {
          auto result = conn.reader.readSome(fd);
          if (result == Reader::Result::Pending)
            continue;
          auto &packet = conn.reader.packet;
          if (result == Reader::Result::Complete && packet.type() == Message::Output &&
              packet.id() == nextRequest(conn.request) &&
              normalizeRumble({packet.bytes.data() + Packet::header, packet.size - Packet::header})) {
            conn.request = packet.id();
            if (registry < 0 && !direct.matches(conn.process)) {
              shutdown(fd, SHUT_RDWR);
              continue;
            }
            auto command = std::span(packet.bytes).subspan(Packet::header, packet.size - Packet::header);
            bool stopping = !command[6] && !command[7] && !command[8] && !command[9];
            auto now = Clock::now();
            if (owner >= 0 && owner != fd)
              continue;
            if (now >= conn.nextOutput || (stopping && conn.vibrating)) {
              owner = stopping ? -1 : fd;
              expires = now + std::chrono::milliseconds(command[10] * 10);
              conn.vibrating = !stopping;
              conn.nextOutput = now + std::chrono::milliseconds(10);
              write(command);
            }
            continue;
          }
        }
      }
      if (owner == fd)
        halt();
      connections.erase(fd);
      {
        std::lock_guard lock(mutex);
        std::erase_if(clients, [fd](auto client) { return client.fd == fd; });
        close(fd);
      }
    }
    for (size_t index = 0; index < 2; ++index) {
      if (!(events[index].revents & POLLIN))
        continue;
      const auto type = index ? Message::Input64 : Message::Input;
      int fd = accept(events[index].fd, nullptr, nullptr);
      if (fd < 0)
        continue;
      if (!prepare(fd) || clients.size() >= 16) {
        close(fd);
        continue;
      }
      auto pid = peer(fd);
      bool local = pid == getpid();
      auto executable = local ? std::filesystem::path{} : signedExecutable(fd);
      bool writable = direct.matches(pid) && (local || !executable.empty());
      if (!local && registry >= 0) {
        writable = grants.permits(executable);
        if (!writable && !bundledPeer(fd)) {
          close(fd);
          continue;
        }
      }
      std::lock_guard lock(mutex);
      auto &conn = connections[fd];
      conn.writable = writable;
      conn.process = pid;
      conn.executable = std::move(executable);
      Frame hello;
      hello.length = 1;
      hello.data[0] = uint8_t(conn.writable ? Access::Rumble : Access::Read);
      Packet packet;
      packet.encode(hello, Message::Hello, 0);
      packet.sendTo(fd);
      clients.push_back({fd, type});
      if (latest.length) {
        packet.encode(latest, type, sequence);
        packet.sendTo(fd);
      }
    }
  }
  halt();
}
} // namespace share
