#include "presentation/cli/arguments.hpp"

namespace {
using cli::Token;
static_assert(cli::parse("devices") == Token::Devices);
static_assert(cli::parse("--device") == Token::FlagDevice);
static_assert(cli::parse("motion-on") == Token::MotionOn);
static_assert(cli::parse("motion-off") == Token::MotionOff);
static_assert(cli::parse("switch-full") == Token::SwitchFull);
static_assert(cli::parse("bluetooth") == Token::Bluetooth);
static_assert(cli::parse("--bluetooth") == Token::FlagBluetooth);
static_assert(cli::parse("Bluetooth") == Token::Unknown);
static_assert(cli::parse("") == Token::Unknown);
static_assert([] {
  for (const auto &entry : cli::tokens)
    if (entry.token == Token::Unknown || cli::parse(entry.name) != entry.token)
      return false;
  return true;
}());
} // namespace
