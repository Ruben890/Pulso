#include "clock.hpp"
#include "const/axisProbe.hpp"
#include "domain/protocol/adapter.hpp"
#include "target.hpp"
#include <cstdio>
#include <dlfcn.h>
#include <libusb-1.0/libusb.h>
#include <mutex>
#include <unordered_map>

namespace {
std::mutex accessLock;
std::unordered_map<libusb_transfer *, libusb_transfer_cb_fn> callbacks;

void completed(libusb_transfer *t) {
  auto timestamp = micros();
  {
    std::lock_guard guard(accessLock);
    t->callback = callbacks.at(t);
    callbacks.erase(t);
  }
  if (t->status == LIBUSB_TRANSFER_COMPLETED && t->actual_length > 0) {
    auto s = gip().parse({t->buffer, size_t(t->actual_length)});
    if (s)
      std::printf(axisProbe::usbReport, timestamp, s->axes[0], s->axes[1], s->axes[2], s->axes[3]);
  }
  t->callback(t);
}
} // namespace

// Only the diagnostic executable uses this forwarding library. Preserve the original buffer and callback.
extern "C" int libusb_submit_transfer(libusb_transfer *t) {
  static auto submit =
      reinterpret_cast<decltype(&libusb_submit_transfer)>(dlsym(RTLD_NEXT, axisProbe::submitTransfer));
  if (!submit)
    return LIBUSB_ERROR_NOT_SUPPORTED;
  static const auto target = diagnosticTarget();
  if (!target)
    return submit(t);
  libusb_device_descriptor d{};
  if (t->type != LIBUSB_TRANSFER_TYPE_INTERRUPT || !(t->endpoint & LIBUSB_ENDPOINT_IN) || !t->callback ||
      libusb_get_device_descriptor(libusb_get_device(t->dev_handle), &d) || d.idVendor != target->vendor ||
      d.idProduct != target->product)
    return submit(t);
  {
    std::lock_guard guard(accessLock);
    if (!callbacks.emplace(t, t->callback).second)
      return LIBUSB_ERROR_BUSY;
    t->callback = completed;
  }
  int r = submit(t);
  if (r < 0) {
    std::lock_guard guard(accessLock);
    t->callback = callbacks.at(t);
    callbacks.erase(t);
  }
  return r;
}
