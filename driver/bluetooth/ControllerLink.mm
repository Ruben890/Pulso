#include "../shared/const/hid_properties.hpp"
#import "PulsoRadio.h"
#include "domain/bluetooth.hpp"
#import <IOBluetooth/IOBluetooth.h>
#import <IOKit/hid/IOHIDManager.h>
#include <memory>

namespace {
bool closeController(uint64_t registry) {
  using Owner = std::unique_ptr<const void, decltype(&CFRelease)>;
  Owner manager(IOHIDManagerCreate(nullptr, 0), CFRelease);
  if (!manager)
    return false;
  auto raw = static_cast<IOHIDManagerRef>(const_cast<void *>(manager.get()));
  IOHIDManagerSetDeviceMatching(raw, nullptr);
  NSSet *devices = CFBridgingRelease(IOHIDManagerCopyDevices(raw));
  for (id item in devices) {
    auto device = (__bridge IOHIDDeviceRef)item;
    uint64_t current{};
    auto service = IOHIDDeviceGetService(device);
    if (!service || IORegistryEntryGetRegistryEntryID(service, &current) != KERN_SUCCESS ||
        current != registry)
      continue;
    if (!IOHIDDeviceConformsTo(device, 1, 5) && !IOHIDDeviceConformsTo(device, 1, 4))
      return false;
    id transport = (__bridge id)IOHIDDeviceGetProperty(device, hidProperty::transport);
    id address = (__bridge id)IOHIDDeviceGetProperty(device, hidProperty::address);
    if (![transport isKindOfClass:NSString.class] || ![address isKindOfClass:NSString.class])
      return false;
    const char *name = [transport UTF8String];
    if (!name || wireless::transport(name) == wireless::Link::Other)
      return false;
    auto link = [IOBluetoothDevice deviceWithAddressString:address];
    return link.isPaired && link.isConnected && [link closeConnection] == kIOReturnSuccess;
  }
  return false;
}
} // namespace

@implementation PulsoControllerLink

+ (void)disconnectRegistry:(uint64_t)registry completion:(void (^)(BOOL))completion {
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    BOOL accepted = registry && closeController(registry);
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(accepted);
    });
  });
}

@end
