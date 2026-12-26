#pragma once
#include "switch.hpp"
#include <bitset>

namespace nintendo {
enum class Command : uint8_t { Full = 3, Factory = 0x10, Lights = 0x30, Motion = 0x40, Vibration = 0x48 };
enum class Reply { Waiting, Accepted, Rejected };
using Output = std::array<uint8_t, 49>;

class Commands {
  uint8_t counter{};

public:
  explicit Commands(uint8_t sequence = 0) : counter(sequence & 15) {}

  std::optional<Output> build(Model device, Command command, uint8_t value) {
    if (device == Model::Other)
      return {};
    switch (command) {
    case Command::Full:
      if (value != 0x30 && value != 0x3f)
        return {};
      break;
    case Command::Factory:
      if (value != 0x20)
        return {};
      break;
    case Command::Lights:
      if (value > 15)
        return {};
      break;
    case Command::Motion:
    case Command::Vibration:
      if (value > 1)
        return {};
      break;
    default:
      return {};
    }
    Output packet{1, counter, 0, 1, 64, 64, 0, 1, 64, 64, uint8_t(command), value};
    if (command == Command::Factory) {
      packet[12] = 0x60;
      packet[15] = 24;
    }
    counter = (counter + 1) & 15;
    return packet;
  }
};

inline Reply reply(Command requested, std::span<const uint8_t> report) {
  if (report.size() != 49 || report[0] != 0x21 || report[14] != uint8_t(requested))
    return Reply::Waiting;
  return report[13] & 128 ? Reply::Accepted : Reply::Rejected;
}

class ResponseWindow {
  Command expected;
  Reply status = Reply::Waiting;
  bool active = false;
  std::bitset<256> drainedTicks;

public:
  explicit ResponseWindow(Command command) : expected(command) {}

  void arm() { active = true; }

  Reply result() const { return status; }

  bool receive(std::span<const uint8_t> report) {
    if (status != Reply::Waiting)
      return false;
    const auto next = reply(expected, report);
    if (next == Reply::Waiting)
      return false;
    if (!active) {
      drainedTicks.set(report[1]);
      return false;
    }
    // The device clock is eight bits. A repeated tick cannot prove a fresh acknowledgement.
    if (drainedTicks[report[1]])
      return false;
    status = next;
    return status != Reply::Waiting;
  }
};
} // namespace nintendo
