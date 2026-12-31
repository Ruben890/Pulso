#include "lab.hpp"
#include "../../../shared/const/hid_properties.hpp"
#include "center.hpp"
#include "const/errors.hpp"
#include "domain/protocol/hid_state.hpp"
#include "domain/protocol/sony.hpp"
#include "domain/protocol/switch.hpp"
#include "features/calibration/reload.hpp"
#include "infrastructure/usb/lab.hpp"
#include "switch_command.hpp"
#include <chrono>
#include <stdexcept>

namespace hid {
namespace {
struct Session {
  const Layout &layout;
  StateReader reader;
  Capture mode;
  sony::Family family;
  sony::Link link;
  nintendo::Model switchModel;
  ControllerConfiguration config{};
  PreferenceReload reload{};
  LabStream stream{};
  std::array<uint8_t, 8193> prefixed{};
  unsigned samples{};
  bool removed{};
  nintendo::Imu imu{};
};

void stop(void *context, IOReturn, void *) {
  static_cast<Session *>(context)->removed = true;
  CFRunLoopStop(CFRunLoopGetCurrent());
}

void input(void *context, IOReturn result, void *, IOHIDReportType, uint32_t id, uint8_t *bytes,
           CFIndex size) noexcept {
  auto &session = *static_cast<Session *>(context);
  if (result || !bytes || size <= 0 || id >= 256 || size > 8193)
    return;
  try {
    std::span<const uint8_t> report(bytes, size_t(size));
    if (id && report.size() == (session.layout.bits[id] + 7) / 8) {
      session.prefixed[0] = uint8_t(id);
      std::copy(report.begin(), report.end(), session.prefixed.begin() + 1);
      report = {session.prefixed.data(), report.size() + 1};
    }
    std::optional<ControllerState> state;
    std::optional<motion::Reading> sensors;
    if (session.switchModel != nintendo::Model::Other && id == 0x30 && report.size() == 49) {
      if (auto reading = nintendo::decode(session.switchModel, report)) {
        state = reading->input;
        if (session.mode == Capture::Lab) {
          session.reload.apply(session.config);
          const auto output = calibrated(*state, session.config);
          for (const auto &frame :
               session.imu.process(session.switchModel, *reading, LabStream::timeMicros()))
            session.stream.send(*state, output, frame.reading, frame.micros);
          return;
        }
      }
    } else if (session.family != sony::Family::Other &&
               (id == 17 || id == 49 ||
                (id == 1 && (report.size() == 10 || session.family == sony::Family::DualShock3 ||
                             session.link == sony::Link::USB)))) {
      if (report.empty() || report.front() != id)
        return;
      if (auto reading = sony::decode(session.family, session.link, report)) {
        state = reading->input;
        if (reading->extended) {
          sensors = motion::normalize(reading->gyro, reading->acceleration, motion::Layout::Standard);
          if (reading->battery)
            sensors->battery = int(*reading->battery);
          for (const auto &contact : reading->contacts) {
            if (!contact.active)
              continue;
            auto &target = sensors->touch[0] < 0 ? sensors->touch : sensors->secondTouch;
            target = {contact.x, contact.y};
          }
        }
      }
    } else {
      state = session.reader.decode(session.layout, id, report, session.mode != Capture::Lab);
    }
    if (!state)
      return;
    ++session.samples;
    if (session.mode == Capture::Lab) {
      session.reload.apply(session.config);
      session.stream.send(*state, calibrated(*state, session.config), sensors);
    } else {
      for (auto axis : state->axes)
        std::cout << axis << ' ';
      std::cout << '\n';
      if (session.mode == Capture::Center && session.samples >= 500)
        CFRunLoopStop(CFRunLoopGetCurrent());
    }
  } catch (...) {
    stop(context, 0, nullptr);
  }
}
} // namespace

void capture(const Native::Pad &pad, const std::string &registry, Capture mode) {
  auto device = pad.handle;
  auto descriptor = IOHIDDeviceGetProperty(device, hidProperty::descriptor);
  if (!descriptor || CFGetTypeID(descriptor) != CFDataGetTypeID())
    throw std::runtime_error(pulso::hidErrors::unsupportedHidLayout);
  auto data = static_cast<CFDataRef>(descriptor);
  auto layout = parse({CFDataGetBytePtr(data), size_t(CFDataGetLength(data))});
  if (!layout)
    throw std::runtime_error(pulso::hidErrors::unsupportedHidLayout);
  Session session{*layout,
                  StateReader(*layout, pad.vid == 0x045e && pad.pid == 0x0b13),
                  mode,
                  sony::family(pad.vid, pad.pid),
                  pad.bluetooth ? sony::Link::Bluetooth : sony::Link::USB,
                  nintendo::model(pad.vid, pad.pid)};
  ControllerIdentity identity{pad.vid, pad.pid, registry, "", "", pad.serial};
  if (mode == Capture::Lab) {
    session.imu.calibration = factoryScale(pad);
    const auto route = pad.bluetooth ? PreferenceRoute::Bluetooth : PreferenceRoute::NativeUSB;
    if (!pad.bluetooth) {
      identity.serial.clear();
      identity.id = std::to_string(uint32_t(pad.location));
    }
    loadPreferences(identity, session.config, route);
    session.reload.start(identity, session.config, route);
  }
  Bytes buffer(65536);
  if (IOHIDDeviceOpen(device, 0))
    throw std::runtime_error(pulso::hidErrors::hidOpenFailedCheckAccessOrBusy);
  auto loop = CFRunLoopGetCurrent();
  IOHIDDeviceRegisterInputReportCallback(device, buffer.data(), buffer.size(), input, &session);
  IOHIDDeviceRegisterRemovalCallback(device, stop, &session);
  IOHIDDeviceScheduleWithRunLoop(device, loop, kCFRunLoopDefaultMode);
  if (mode == Capture::Center && pad.vid == 0x045e && pad.pid == 0x0b13) {
    // BLE may only report changes. Poll current axis values across the same measurement window.
    XboxCenter center(device);
    using Clock = std::chrono::steady_clock;
    auto deadline = Clock::now() + std::chrono::seconds(5);
    while (!session.removed && session.samples < 500 && Clock::now() < deadline) {
      CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
      if (session.removed)
        break;
      if (auto axes = center.read(device)) {
        for (auto value : *axes)
          std::cout << value << ' ';
        std::cout << '\n';
        ++session.samples;
      }
    }
  } else if (mode == Capture::Lab)
    CFRunLoopRun();
  else
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, mode == Capture::Circle ? 8 : 5, false);
  IOHIDDeviceUnscheduleFromRunLoop(device, loop, kCFRunLoopDefaultMode);
  IOHIDDeviceClose(device, 0);
  if (session.removed || (!session.samples && mode != Capture::Center))
    throw std::runtime_error(pulso::hidErrors::noNativeHidInputObserved);
}
} // namespace hid
