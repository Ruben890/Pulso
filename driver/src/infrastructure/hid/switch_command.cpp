#include "switch_command.hpp"
#include "domain/protocol/hid_descriptor.hpp"
#include <stdexcept>

namespace hid {
namespace {
struct Pending {
  nintendo::Command command;
  nintendo::Reply result = nintendo::Reply::Waiting;
  std::array<uint8_t, 512> buffer{};
};

void response(void *context, IOReturn status, void *, IOHIDReportType type, uint32_t id, uint8_t *data,
              CFIndex length) noexcept {
  if (status || type != kIOHIDReportTypeInput || id != 0x21 || !data || (length != 48 && length != 49))
    return;
  auto &pending = *static_cast<Pending *>(context);
  std::array<uint8_t, 49> packet{0x21};
  std::copy_n(data, length, packet.end() - length);
  pending.result = nintendo::reply(pending.command, packet);
  if (pending.result != nintendo::Reply::Waiting)
    CFRunLoopStop(CFRunLoopGetCurrent());
}
} // namespace

void requestSwitch(const Native::Pad &pad, nintendo::Command command, uint8_t value) {
  auto model = nintendo::model(pad.vid, pad.pid);
  nintendo::Commands commands;
  auto report = commands.build(model, command, value);
  if (!report || !pad.bluetooth || pad.published)
    throw std::runtime_error("Unsupported Nintendo controller");
  auto device = pad.handle;
  auto prop = IOHIDDeviceGetProperty(device, CFSTR("ReportDescriptor"));
  if (!prop || CFGetTypeID(prop) != CFDataGetTypeID())
    throw std::runtime_error("Missing HID descriptor");
  auto data = static_cast<CFDataRef>(prop);
  auto layout = parse({CFDataGetBytePtr(data), size_t(CFDataGetLength(data))});
  if (!layout || layout->outputBits[1] != 384 || layout->bits[0x21] != 384)
    throw std::runtime_error("Unsupported Nintendo command layout");
  Pending pending{command};
  auto loop = CFRunLoopGetCurrent();
  if (IOHIDDeviceOpen(device, 0))
    throw std::runtime_error("Cannot open Nintendo controller");
  IOHIDDeviceRegisterInputReportCallback(device, pending.buffer.data(), pending.buffer.size(), response,
                                         &pending);
  IOHIDDeviceScheduleWithRunLoop(device, loop, kCFRunLoopDefaultMode);
  auto result = IOHIDDeviceSetReport(device, kIOHIDReportTypeOutput, 1, report->data(), report->size());
  if (!result && pending.result == nintendo::Reply::Waiting)
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.75, false);
  IOHIDDeviceUnscheduleFromRunLoop(device, loop, kCFRunLoopDefaultMode);
  IOHIDDeviceClose(device, 0);
  if (result || pending.result == nintendo::Reply::Rejected)
    throw std::runtime_error("Nintendo command rejected");
  if (pending.result != nintendo::Reply::Accepted)
    throw std::runtime_error("Nintendo command not acknowledged");
}
} // namespace hid
