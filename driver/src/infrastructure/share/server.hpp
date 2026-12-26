#pragma once
#include "channel.hpp"
#include "game_activity.hpp"
#include <atomic>
#include <functional>
#include <mutex>
#include <span>
#include <thread>
#include <vector>

namespace share {
class Server {
  sockaddr_un addr, wideAddr;
  const bool expireWhenIdle;
  int listener = -1, wideListener = -1;
  std::mutex mutex;

  struct Endpoint {
    int fd;
    Message inputType;
  };

  std::vector<Endpoint> clients;
  Frame latest;
  uint32_t sequence{};
  InputActivity activity;
  std::atomic<bool> input{false};
  std::atomic<bool> idle{false};
  std::jthread worker;
  using Writer = std::function<void(std::span<const uint8_t>)>;
  void serve(std::stop_token stop, Writer write, pid_t writer, int registry);

public:
  Server(uint64_t session, Writer write, pid_t writer = 0, int registry = -1, bool expire = true);
  ~Server();

  bool expired() const { return idle.load(); }

  void publish(std::span<const uint8_t> report, const ControllerState *state);
};
} // namespace share
