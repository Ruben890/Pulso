#pragma once
#include "gip_session.hpp"

namespace gipusb {
inline std::optional<bool> shareState(const ControllerIdentity &id, std::span<const uint8_t> bytes) {
  if (id.vid != 0x045e || id.pid != 0x0b12 || bytes.size() < 4 || bytes[0] != uint8_t(Command::Input) ||
      (bytes[1] & ~ackWanted) || bytes[3] + size_t{4} != bytes.size())
    return {};
  auto payload = bytes.subspan(4);
  switch (payload.size()) {
  case 32:
  case 40:
    return (payload[14] & 1) != 0;
  case 44:
    return (payload[18] & 1) != 0;
  default:
    return {};
  }
}

inline constexpr uint64_t shareMask = uint64_t{1} << 11;

class ObserverControls {
  std::optional<ControllerState> previous;
  bool guide{};

public:
  std::optional<ControllerState> update(const ControllerIdentity &id, std::span<const uint8_t> report,
                                        std::optional<ControllerState> input) {
    if (input) {
      if (shareState(id, report).value_or(false))
        input->buttons |= shareMask;
      previous = input;
    } else {
      if (report.size() != 6 || report[0] != uint8_t(Command::Guide) ||
          (report[1] & ~ackWanted) != internal || report[3] != 2 || report[4] > 1 || report[5] != 0x5b)
        return {};
      guide = report[4] != 0;
      input = previous;
    }
    if (input && guide)
      input->buttons |= Engine::guideMask;
    return input;
  }
};
} // namespace gipusb
