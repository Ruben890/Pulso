#include "features/service/access.hpp"
#include "features/service/const/errors.hpp"
#include <Security/SecTask.h>
#include <stdexcept>

static const CFStringRef virtualHidEntitlement = CFSTR("com.apple.developer.hid.virtual.device");

void requireVirtualHid() {
  auto task = SecTaskCreateFromSelf(nullptr);
  if (!task)
    throw std::runtime_error(pulso::serviceErrors::cannotInspectHidAuthorization);
  auto value = SecTaskCopyValueForEntitlement(task, virtualHidEntitlement, nullptr);
  CFRelease(task);
  bool allowed = value && CFEqual(value, kCFBooleanTrue);
  if (value)
    CFRelease(value);
  if (!allowed)
    throw MissingHIDPermission(pulso::serviceErrors::missingPermission);
}
