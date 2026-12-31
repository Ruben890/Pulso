#include "../../../shared/const/json/device.hpp"
#include "const/errors.hpp"
#include "domain/protocol/xbox_ble.hpp"
#include "features/haptics/play.hpp"
#include "haptic_session.hpp"
#include "native.hpp"
#include <thread>

namespace {
struct XboxMotor {
  IOHIDDeviceRef handle;
  bool triggers{};

  ~XboxMotor() { IOHIDDeviceClose(handle, kIOHIDOptionsTypeNone); }

  haptics::Capabilities capabilities() const { return {true, true}; }

  bool send(const xboxble::Report &report) const {
    return IOHIDDeviceSetReport(handle, kIOHIDReportTypeOutput, xboxble::reportId, report.data(),
                                report.size()) == kIOReturnSuccess;
  }

  bool start(const haptics::Effect &effect) {
    triggers = effect.left || effect.right;
    return send(xboxble::encode(effect));
  }

  bool stop() const {
    auto report = xboxble::stop;
    if (triggers)
      report[1] = 15;
    return send(report);
  }
};
} // namespace

void testBluetoothPulse(const Native::Pad &pad, const std::string &registry, const haptics::Effect *effect) {
  auto capability = json_object_object_get(pad.info.get(), jsonFields::device::pulseAvailable);
  if (!capability || !json_object_get_int(capability) || pad.published || !pad.bluetooth)
    throw std::runtime_error(pulso::hidErrors::unsupportedBluetoothOutput);
  haptics::Session session(registry);
  if (IOHIDDeviceOpen(pad.handle, kIOHIDOptionsTypeNone) != kIOReturnSuccess)
    throw std::runtime_error(pulso::hidErrors::unableToOpenBluetoothController);
  XboxMotor motor{pad.handle};
  constexpr haptics::Effect standard{25, 20, 0, 0, 150, 1};
  if (!haptics::play(motor, effect ? *effect : standard, [&](unsigned ms) {
        if (effect)
          return haptics::Session::wait(ms);
        std::this_thread::sleep_for(std::chrono::milliseconds(ms));
        return true;
      }))
    throw std::runtime_error(pulso::hidErrors::bluetoothPulseOrStopRejected);
}
