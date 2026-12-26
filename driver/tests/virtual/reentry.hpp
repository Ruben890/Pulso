#pragma once
#include "../../compatibility/usb/udc.h"
#include "infrastructure/share/server.hpp"
#include <cassert>
#include <libusb-1.0/libusb.h>

namespace simulation {
inline void reentryTest() {
  auto session = (uint64_t(getpid()) << 32) + 99;
  share::Server server(session, [](auto) {});
  auto client = udc_join(session);
  assert(client);
  unsigned char data{};
  auto callback = [](void *context, int, int status) {
    assert(status == LIBUSB_ERROR_INTERRUPTED || status == 0);
    assert(udc_cancel(context, context) == LIBUSB_ERROR_NOT_FOUND);
  };
  assert(udc_submit(client, client, &data, 1, 1, nullptr) == LIBUSB_ERROR_INVALID_PARAM);
  assert(udc_submit(client, client, &data, 1, 1, callback) == 0);
  assert(udc_cancel(client, client) == 0);
  assert(udc_submit(client, client, &data, 1, 0, callback) == 0);
  udc_leave(client);
}
} // namespace simulation
