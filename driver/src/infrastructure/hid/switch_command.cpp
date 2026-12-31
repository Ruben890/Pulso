#include "switch_command.hpp"
#include "../../../shared/const/hid_properties.hpp"
#include "../../../shared/const/json/device.hpp"
#include "const/errors.hpp"
#include "domain/protocol/hid_descriptor.hpp"
#include "haptic_session.hpp"
#include <chrono>
#include <stdexcept>

namespace hid {
namespace {
struct Pending {
  nintendo::ResponseWindow window;
  std::optional<nintendo::Calibration> scale{};
  bool removed{};
  std::array<uint8_t, 512> buffer{};
};

void removed(void *context, IOReturn, void *) noexcept {
  static_cast<Pending *>(context)->removed = true;
  CFRunLoopStop(CFRunLoopGetCurrent());
}

void response(void *context, IOReturn status, void *, IOHIDReportType type, uint32_t id, uint8_t *data,
              CFIndex length) noexcept {
  if (status || type != kIOHIDReportTypeInput || id != 0x21 || !data || (length != 48 && length != 49))
    return;
  auto &pending = *static_cast<Pending *>(context);
  std::array<uint8_t, 49> packet{0x21};
  std::copy_n(data, length, packet.end() - length);
  if (packet[14] == uint8_t(nintendo::Command::Factory) && (packet[13] & 128) &&
      !nintendo::Calibration::factory(packet))
    return;
  if (pending.window.receive(packet)) {
    pending.scale = nintendo::Calibration::factory(packet);
    CFRunLoopStop(CFRunLoopGetCurrent());
  }
}
} // namespace

std::optional<nintendo::Calibration> requestSwitch(const Native::Pad &pad, nintendo::Command command,
                                                   uint8_t value) {
  auto model = nintendo::model(pad.vid, pad.pid);
  auto id = json_object_object_get(pad.info.get(), jsonFields::device::registryID);
  if (!id)
    throw std::runtime_error(pulso::hidErrors::missingControllerIdentity);
  haptics::Session exclusive(json_object_get_string(id));
  nintendo::Commands commands(uint8_t(std::chrono::steady_clock::now().time_since_epoch().count()));
  auto report = commands.build(model, command, value);
  if (!report || !pad.bluetooth || pad.published)
    throw std::runtime_error(pulso::hidErrors::unsupportedNintendoController);
  auto device = pad.handle;
  auto prop = IOHIDDeviceGetProperty(device, hidProperty::descriptor);
  if (!prop || CFGetTypeID(prop) != CFDataGetTypeID())
    throw std::runtime_error(pulso::hidErrors::missingHidDescriptor);
  auto data = static_cast<CFDataRef>(prop);
  auto layout = parse({CFDataGetBytePtr(data), size_t(CFDataGetLength(data))});
  if (!layout || layout->outputBits[1] != 384 || layout->bits[0x21] != 384)
    throw std::runtime_error(pulso::hidErrors::unsupportedNintendoCommandLayout);
  Pending pending{nintendo::ResponseWindow(command)};
  auto loop = CFRunLoopGetCurrent();
  if (IOHIDDeviceOpen(device, 0))
    throw std::runtime_error(pulso::hidErrors::cannotOpenNintendoController);
  IOHIDDeviceRegisterInputReportCallback(device, pending.buffer.data(), pending.buffer.size(), response,
                                         &pending);
  IOHIDDeviceRegisterRemovalCallback(device, removed, &pending);
  IOHIDDeviceScheduleWithRunLoop(device, loop, kCFRunLoopDefaultMode);
  // ACK contains the command, but does not echo the output sequence. Drain queued replies first.
  CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.03, false);
  pending.window.arm();
  IOReturn result = kIOReturnNoDevice;
  if (!pending.removed)
    result = IOHIDDeviceSetReport(device, kIOHIDReportTypeOutput, 1, report->data(), report->size());
  if (!result && pending.window.result() == nintendo::Reply::Waiting)
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.75, false);
  IOHIDDeviceUnscheduleFromRunLoop(device, loop, kCFRunLoopDefaultMode);
  IOHIDDeviceClose(device, 0);
  if (pending.removed)
    throw std::runtime_error(pulso::hidErrors::nintendoControllerDisconnected);
  if (result || pending.window.result() == nintendo::Reply::Rejected)
    throw std::runtime_error(pulso::hidErrors::nintendoCommandRejected);
  if (pending.window.result() != nintendo::Reply::Accepted)
    throw std::runtime_error(pulso::hidErrors::nintendoCommandNotAcknowledged);
  return pending.scale;
}

nintendo::Calibration factoryScale(const Native::Pad &pad) noexcept {
  if (pad.bluetooth && !pad.published && nintendo::model(pad.vid, pad.pid) != nintendo::Model::Other) {
    try {
      if (auto scale = requestSwitch(pad, nintendo::Command::Factory, 0x20))
        return *scale;
    } catch (const std::exception &) {
      // A busy command channel must not disable passive input.
    }
  }
  return {};
}
} // namespace hid
