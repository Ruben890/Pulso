#pragma once
#include "../../../shared/const/json/device.hpp"
#include "const/errors.hpp"
#include "domain/protocol/switch.hpp"
#include "infrastructure/usb/lab.hpp"
#include "native.hpp"
#include "switch_command.hpp"
#include <algorithm>
#include <stdexcept>

namespace hid {
class JoyConInput {
  IOHIDDeviceRef device;
  nintendo::Model model;
  nintendo::Pair &pair;
  LabStream &stream;
  nintendo::Imu imu{};
  nintendo::CombinedImu &combined;
  nintendo::Source source;
  std::array<uint8_t, 512> buffer{};

  static void removed(void *context, IOReturn, void *) noexcept {
    auto &self = *static_cast<JoyConInput *>(context);
    self.pair.disconnect(self.model);
    self.disconnected = true;
    CFRunLoopStop(CFRunLoopGetCurrent());
  }

  static void input(void *context, IOReturn status, void *, IOHIDReportType type, uint32_t id, uint8_t *data,
                    CFIndex size) noexcept {
    auto &self = *static_cast<JoyConInput *>(context);
    if (status || type != kIOHIDReportTypeInput || id != 0x30 || !data || self.disconnected ||
        (size != 48 && size != 49))
      return;
    std::array<uint8_t, 49> report{0x30};
    std::copy_n(data, size, report.end() - size);
    if (!self.pair.update(self.model, report))
      return;
    self.observed = true;
    auto state = self.pair.combined();
    try {
      const auto frames =
          self.imu.process(self.model, *self.pair.current(self.model), LabStream::timeMicros());
      if (auto selected = self.combined.submit(self.model, self.source, frames)) {
        for (const auto &frame : *selected)
          self.stream.send(state, state, frame.reading, frame.micros);
      } else
        self.stream.send(state, state);
    } catch (...) {
      removed(context, 0, nullptr);
    }
  }

public:
  bool observed{}, disconnected{};

  JoyConInput(const Native &inventory, const std::string &registry, nintendo::Model side,
              nintendo::Pair &pair, LabStream &stream, nintendo::CombinedImu &combined,
              nintendo::Source source)
      : device(nullptr), model(side), pair(pair), stream(stream), combined(combined), source(source) {
    for (const auto &pad : inventory.pads) {
      auto key = json_object_object_get(pad.info.get(), jsonFields::device::registryID);
      if (pad.bluetooth && !pad.published && nintendo::model(pad.vid, pad.pid) == side && key &&
          registry == json_object_get_string(key)) {
        imu.calibration = factoryScale(pad);
        device = pad.handle;
        break;
      }
    }
    if (!device || IOHIDDeviceOpen(device, 0))
      throw std::runtime_error(pulso::hidErrors::joyConNotAvailableForThisSide);
    IOHIDDeviceRegisterInputReportCallback(device, buffer.data(), buffer.size(), input, this);
    IOHIDDeviceRegisterRemovalCallback(device, removed, this);
    IOHIDDeviceScheduleWithRunLoop(device, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
  }

  JoyConInput(const JoyConInput &) = delete;
  JoyConInput &operator=(const JoyConInput &) = delete;

  ~JoyConInput() {
    IOHIDDeviceUnscheduleFromRunLoop(device, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    IOHIDDeviceClose(device, 0);
  }
};

inline void joyConLab(const std::string &left, const std::string &right, nintendo::Source source) {
  if (left.empty() || right.empty() || left == right)
    throw std::invalid_argument(pulso::hidErrors::twoDistinctJoyConIdsRequired);
  Native inventory;
  nintendo::Pair pair;
  LabStream stream;
  nintendo::CombinedImu combined;
  JoyConInput l(inventory, left, nintendo::Model::Left, pair, stream, combined, source);
  JoyConInput r(inventory, right, nintendo::Model::Right, pair, stream, combined, source);
  CFRunLoopRunInMode(kCFRunLoopDefaultMode, 30, false);
  stream.send({}, {});
  if (!l.observed || !r.observed || l.disconnected || r.disconnected)
    throw std::runtime_error(pulso::hidErrors::joyConInputIncompleteOrDisconnected);
}
} // namespace hid
