#pragma once
#include "../../../shared/const/hid_properties.hpp"
#include "const/errors.hpp"
#include "domain/protocol/sony_output.hpp"
#include "features/haptics/play.hpp"
#include "haptic_session.hpp"
#include "native.hpp"

namespace hid {
inline void sonyPulse(const Native::Pad &pad, const std::string &registry, const haptics::Effect *effect) {
  auto prop = IOHIDDeviceGetProperty(pad.handle, hidProperty::descriptor);
  if (pad.published || !prop || CFGetTypeID(prop) != CFDataGetTypeID())
    throw std::runtime_error(pulso::hidErrors::noSonyDescriptor);
  auto blob = static_cast<CFDataRef>(prop);
  auto layout = parse({CFDataGetBytePtr(blob), size_t(CFDataGetLength(blob))});
  if (!layout)
    throw std::runtime_error(pulso::hidErrors::invalidSonyLayout);
  auto protocol = sony::Output::detect(pad.vid, pad.pid,
                                       pad.bluetooth ? sony::Link::Bluetooth : sony::Link::USB, *layout);
  if (!protocol)
    throw std::runtime_error(pulso::hidErrors::unknownSonyLayout);
  if (!effect)
    return;
  haptics::Session exclusive(registry);
  if (IOHIDDeviceOpen(pad.handle, 0))
    throw std::runtime_error(pulso::hidErrors::sonyControllerUnavailable);

  struct Motor {
    IOHIDDeviceRef handle;
    sony::Output output;

    ~Motor() { IOHIDDeviceClose(handle, 0); }

    haptics::Capabilities capabilities() const { return {true, false}; }

    bool send(unsigned low, unsigned high) const {
      auto frame = output.motors(low, high);
      return frame && IOHIDDeviceSetReport(handle, kIOHIDReportTypeOutput, output.id, frame->bytes.data(),
                                           frame->length) == kIOReturnSuccess;
    }

    bool start(const haptics::Effect &e) const { return send(e.low, e.high); }

    bool stop() const { return send(0, 0); }
  } motor{pad.handle, *protocol};

  if (!haptics::play(motor, *effect, haptics::Session::wait))
    throw std::runtime_error(pulso::hidErrors::sonyOutputRejected);
}
} // namespace hid
