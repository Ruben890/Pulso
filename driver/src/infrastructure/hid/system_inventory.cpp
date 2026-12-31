#include "const/errors.hpp"
#include "const/inventory.hpp"
#include "paired.hpp"
#include <array>
#include <cstdio>
#include <memory>
#include <stdexcept>

namespace bluetooth {
Json systemInventory(bool includeConnected) {
  // Fixed system utility and arguments. No device, profile or user text enters the command.
  auto input = std::unique_ptr<FILE, decltype(&pclose)>(
      popen(inventory::command, bluetooth::inventory::readMode), pclose);
  if (!input)
    throw std::runtime_error(pulso::hidErrors::cannotOpenBluetoothInventory);
  std::string report;
  std::array<char, 4096> buffer{};
  bool oversized = false;
  while (auto n = fread(buffer.data(), 1, buffer.size(), input.get())) {
    if (report.size() + n > 1024 * 1024)
      oversized = true;
    if (!oversized)
      report.append(buffer.data(), n);
  }
  if (oversized || ferror(input.get()) || pclose(input.release()) != 0)
    throw std::runtime_error(pulso::hidErrors::bluetoothInventoryUnavailable);
  return disconnected(report, includeConnected);
}
} // namespace bluetooth
