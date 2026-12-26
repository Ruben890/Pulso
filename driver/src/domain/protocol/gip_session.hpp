#pragma once
#include "gip_identify.hpp"

namespace gipusb {
enum class Stage {
  Disconnected,
  Discovered,
  TransportReady,
  Initializing,
  Negotiating,
  InputActive,
  Recovering,
  Failed
};
enum class Command : uint8_t {
  Ack = 1,
  Announce = 2,
  Identify = 4,
  Power = 5,
  Guide = 7,
  Rumble = 9,
  Led = 10,
  Input = 32
};
constexpr uint8_t internal = 32, ackWanted = 16;

class Engine {
  Stage stage = Stage::Disconnected;
  uint8_t counter{};
  Identification identification;
  using Clock = std::chrono::steady_clock;
  Clock::time_point deadline{};
  unsigned attempts{};
  bool announced{}, guide{}, guideChanged{};
  std::optional<ControllerState> lastInput;

  void clearInput() {
    lastInput.reset();
    guide = guideChanged = false;
  }

  uint8_t next() {
    if (++counter == 0)
      ++counter;
    return counter;
  }

public:
  Stage status() const { return stage; }

  bool allowsRumble() const noexcept {
    const auto outputs = identification.outputCapabilities();
    return stage == Stage::InputActive &&
           (outputs.empty() ||
            std::find(outputs.begin(), outputs.end(), uint8_t(Command::Rumble)) != outputs.end());
  }

  bool hasIdentification() const { return identification.received(); }

  const Identification &identity() const noexcept { return identification; }

  ControllerOutputReport requestIdentity(Clock::time_point now = Clock::now()) {
    if (!announced || (stage != Stage::Negotiating && stage != Stage::InputActive) || hasIdentification() ||
        attempts >= 3 || (attempts && now < deadline))
      return {};
    deadline = now + std::chrono::seconds(2 << attempts);
    ++attempts;
    return {{uint8_t(Command::Identify), internal, next(), 0}};
  }

  static constexpr uint16_t guideMask = 1u << 10;

  std::optional<ControllerState> mergeGuide(std::optional<ControllerState> input) {
    if (stage != Stage::InputActive || (!input && !guideChanged))
      return {};
    guideChanged = false;
    if (input)
      lastInput = input;
    auto result = lastInput;
    if (result && guide)
      result->buttons |= guideMask;
    return result;
  }

  void discover() {
    clearInput();
    announced = false;
    attempts = 0;
    identification.reset();
    counter = 0;
    stage = Stage::Discovered;
  }

  void opened() { stage = stage == Stage::Discovered ? Stage::TransportReady : Stage::Failed; }

  ControllerOutputReport start() {
    if (stage != Stage::TransportReady && stage != Stage::Recovering) {
      stage = Stage::Failed;
      return {};
    }
    stage = Stage::Initializing;
    return {{uint8_t(Command::Power), internal, next(), 1, 0}};
  }

  void started() { stage = stage == Stage::Initializing ? Stage::Negotiating : Stage::Failed; }

  void lost() {
    clearInput();
    identification.reset();
    stage = Stage::Disconnected;
  }

  ControllerOutputReport receive(std::span<const uint8_t> data) {
    if ((stage != Stage::Negotiating && stage != Stage::InputActive) || data.size() < 4)
      return {};
    guideChanged = false;
    auto cmd = Command(data[0]);
    auto flags = data[1] & ~ackWanted;
    if (cmd == Command::Identify) {
      constexpr unsigned fragment = 128, first = 64;
      if ((flags & ~(fragment | first)) != internal || !data[2])
        return {};
      auto progress = identification.accept(data.subspan(3), flags & fragment, flags & first);
      if (!progress || !(data[1] & ackWanted))
        return {};
      auto [n, remaining] = *progress;
      return {{uint8_t(Command::Ack), internal, data[2], 9, 0, data[0], internal, uint8_t(n), uint8_t(n >> 8),
               0, 0, uint8_t(remaining), uint8_t(remaining >> 8)}};
    }
    if (data[3] >= 128 || data.size() != size_t(data[3]) + 4)
      return {};
    switch (cmd) {
    case Command::Announce:
      if (flags != internal || !data[2] || data[3] < 28 || data[10] || data[11])
        return {};
      if (!announced || hasIdentification())
        attempts = 0;
      clearInput();
      announced = true;
      identification.reset();
      stage = Stage::Recovering;
      break;
    case Command::Input:
      if (flags || data[3] < 14)
        return {};
      stage = Stage::InputActive;
      break;
    case Command::Guide:
      if (flags != internal || data[3] != 2 || data[4] > 1 || data[5] != 0x5b)
        return {};
      guideChanged = guide != bool(data[4]);
      guide = bool(data[4]);
      break;
    default:
      return {};
    }
    if (!(data[1] & ackWanted))
      return {};
    return {{uint8_t(Command::Ack), internal, data[2], 9, 0, data[0], internal, data[3], 0, 0, 0, 0, 0}};
  }

  ControllerOutputReport rumble(uint8_t left, uint8_t right, uint8_t duration, uint8_t lt = 0, uint8_t rt = 0,
                                bool all = false) {
    if (!allowsRumble() || left > 100 || right > 100 || lt > 100 || rt > 100)
      return {};
    return {{uint8_t(Command::Rumble), 0, next(), 9, 0, uint8_t(all || lt || rt ? 15 : 3), lt, rt, left,
             right, duration, 0, 0}};
  }
};
} // namespace gipusb
