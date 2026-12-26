#pragma once
#include "switch.hpp"

namespace nintendo {
enum class Command : uint8_t { Full = 3, Lights = 0x30, Motion = 0x40, Vibration = 0x48 };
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

public:
  explicit ResponseWindow(Command command) : expected(command) {}

  void arm() { active = true; }

  Reply result() const { return status; }

  bool receive(std::span<const uint8_t> report) {
    if (!active || status != Reply::Waiting)
      return false;
    status = reply(expected, report);
    return status != Reply::Waiting;
  }
};
} // namespace nintendo
