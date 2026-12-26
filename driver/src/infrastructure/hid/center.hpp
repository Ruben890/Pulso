#pragma once
#include <IOKit/hid/IOHIDManager.h>
#include <array>
#include <memory>
#include <optional>

namespace hid {
// Borrow the elements from the retained list only while the physical device is open.
class XboxCenter {
  std::unique_ptr<const void, decltype(&CFRelease)> elements{nullptr, CFRelease};
  std::array<IOHIDElementRef, 4> sticks{};

public:
  explicit XboxCenter(IOHIDDeviceRef device) {
    if (!device)
      return;
    auto list = IOHIDDeviceCopyMatchingElements(device, nullptr, 0);
    elements.reset(list);
    if (!list)
      return;
    constexpr std::array<unsigned, 4> usages{0x30, 0x31, 0x32, 0x35};
    for (CFIndex i = 0; i < CFArrayGetCount(list); ++i) {
      auto e = static_cast<IOHIDElementRef>(const_cast<void *>(CFArrayGetValueAtIndex(list, i)));
      if (IOHIDElementGetUsagePage(e) != 1 || IOHIDElementGetReportID(e) != 1 || IOHIDElementIsRelative(e) ||
          IOHIDElementGetLogicalMin(e) != 0 || IOHIDElementGetLogicalMax(e) != 65535)
        continue;
      for (size_t j = 0; j < usages.size(); ++j)
        if (IOHIDElementGetUsage(e) == usages[j])
          sticks[j] = e;
    }
  }

  std::optional<std::array<int16_t, 4>> read(IOHIDDeviceRef device) const {
    std::array<int16_t, 4> axes{};
    for (size_t i = 0; i < sticks.size(); ++i) {
      IOHIDValueRef value = nullptr;
      if (!sticks[i] || IOHIDDeviceGetValue(device, sticks[i], &value) != kIOReturnSuccess || !value ||
          !IOHIDValueGetTimeStamp(value))
        return {};
      auto raw = IOHIDValueGetIntegerValue(value);
      if (raw < 0 || raw > 65535)
        return {};
      axes[i] = int16_t(i % 2 ? 32767 - raw : raw - 32768);
    }
    return axes;
  }
};
} // namespace hid
