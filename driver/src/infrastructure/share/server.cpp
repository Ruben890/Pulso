#include "server.hpp"
#include <algorithm>
#include <poll.h>
#include <stdexcept>

namespace share {
namespace {
bool deliver(int fd, const Frame &frame) {
  auto sent = send(fd, &frame, sizeof(frame), MSG_DONTWAIT);
  if (sent == sizeof(frame))
    return true;
  shutdown(fd, SHUT_RDWR);
  return false;
}
} // namespace

Server::Server(uint64_t session, Writer write) : addr(address(session)) {
  if (!addr.sun_path[0])
    throw std::runtime_error("Invalid local socket directory");
  // Only the process that has already claimed this USB interface can listen.
  unlink(addr.sun_path);
  listener = socket(AF_UNIX, SOCK_STREAM, 0);
  if (listener < 0 || bind(listener, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)) ||
      listen(listener, 12)) {
    if (listener >= 0)
      close(listener);
    throw std::runtime_error("Cannot share USB");
  }
  worker = std::jthread([this, write](std::stop_token stop) { serve(stop, write); });
}

Server::~Server() {
  worker.request_stop();
  worker.join();
  for (int fd : clients)
    close(fd);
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
  for (int fd : clients)
    deliver(fd, frame);
}

void Server::serve(std::stop_token stop, Writer write) {
  using Clock = std::chrono::steady_clock;
  auto last = Clock::now();
  GameActivity power;
  while (!stop.stop_requested()) {
    std::array<pollfd, 17> events{};
    events[0] = {listener, POLLIN, 0};
    size_t count = 1;
    for (int fd : clients)
      events[count++] = {fd, POLLIN, 0};
    // Keep power management off the USB delivery thread.
    const bool changed = input.exchange(false, std::memory_order_relaxed);
    if (!clients.empty()) {
      last = Clock::now();
      power.update(changed, last);
    } else {
      power.release();
    }
    if (Clock::now() - last > std::chrono::seconds(15)) {
      idle = true;
      return;
    }
    if (poll(events.data(), count, 150) <= 0)
      continue;
    for (size_t i = 1; i < count; i++) {
      auto [fd, flags, ready] = events[i];
      (void)flags;
      if (!ready)
        continue;
      Frame f;
      if ((ready & POLLIN) && recv(fd, &f, sizeof(f), MSG_DONTWAIT) == sizeof(f) && f.length &&
          f.length <= f.data.size()) {
        write({f.data.data(), f.length});
      } else {
        std::lock_guard lock(mutex);
        std::erase(clients, fd);
        close(fd);
      }
    }
    if (events[0].revents & POLLIN) {
      int fd = accept(listener, nullptr, nullptr);
      if (fd < 0)
        continue;
      if (!prepare(fd) || clients.size() >= 16) {
        close(fd);
        continue;
      }
      std::lock_guard lock(mutex);
      clients.push_back(fd);
      if (latest.length)
        deliver(fd, latest);
    }
  }
}
} // namespace share
