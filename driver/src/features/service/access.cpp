#include "access.hpp"
#include <Security/SecTask.h>
#include <stdexcept>

void requireVirtualHid() {
  auto task = SecTaskCreateFromSelf(nullptr);
  if (!task)
    throw std::runtime_error("Cannot inspect HID authorization");
  auto value = SecTaskCopyValueForEntitlement(task, CFSTR("com.apple.developer.hid.virtual.device"), nullptr);
  CFRelease(task);
  bool allowed = value && CFEqual(value, kCFBooleanTrue);
  if (value)
    CFRelease(value);
  if (!allowed)
    throw MissingHIDPermission("Missing com.apple.developer.hid.virtual.device. USB left untouched.");
}
