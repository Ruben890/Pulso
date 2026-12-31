#include "const/gameProbe.hpp"
#include <CoreFoundation/CoreFoundation.h>
#include <iostream>
#include <objc/message.h>
#include <objc/runtime.h>

namespace {
template <class T> T call(id target, const char *selector) {
  return reinterpret_cast<T (*)(id, SEL)>(objc_msgSend)(target, sel_registerName(selector));
}
} // namespace

int main() {
  auto pool = call<id>((id)objc_getClass(gameProbe::pool), gameProbe::allocate);
  auto gc = (id)objc_getClass(gameProbe::controller);
  if (!gc)
    return 2;
  call<id>(gc, gameProbe::controllers);
  for (int n = 0; n < 20; n++)
    CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.05, false);
  auto devices = call<id>(gc, gameProbe::controllers);
  auto count = call<unsigned long>(devices, gameProbe::count);
  std::cout << gameProbe::countLabel << count << '\n';
  for (unsigned long n = 0; n < count; n++) {
    auto d = reinterpret_cast<id (*)(id, SEL, unsigned long)>(objc_msgSend)(
        devices, sel_registerName(gameProbe::atIndex), n);
    auto name = call<id>(d, gameProbe::vendorName);
    if (name)
      std::cout << call<const char *>(name, gameProbe::utf8) << '\n';
  }
  call<void>(pool, gameProbe::drain);
}
