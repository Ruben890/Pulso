#include "infrastructure/usb/interrupt.hpp"
#include <array>
#include <cassert>

namespace {
int idle(libusb_context *, timeval *) {
  std::this_thread::sleep_for(std::chrono::milliseconds(1));
  return 0;
}

int reject(libusb_transfer *) { return LIBUSB_ERROR_BUSY; }

int cancel(libusb_transfer *t) {
  t->status = LIBUSB_TRANSFER_CANCELLED;
  t->callback(t);
  return 0;
}

template <libusb_transfer_status status, int bytes = 0> int complete(libusb_transfer *t) {
  t->actual_length = bytes;
  t->status = status;
  t->callback(t);
  return 0;
}

std::atomic<bool> submitted{};

int pending(libusb_transfer *) {
  submitted = true;
  submitted.notify_one();
  return 0;
}
} // namespace

void usbInputTests() {
  auto events = std::make_shared<UsbEvents>(idle);
  std::array<uint8_t, 8> buffer{};
  auto expect = [&](decltype(&libusb_submit_transfer) submit, int code, int expectedLength = 0) {
    InterruptInput input(nullptr, 0x81, buffer, events, {submit, cancel});
    int length = 99;
    assert(input.read(length, {}) == code && length == expectedLength);
  };
  expect(reject, LIBUSB_ERROR_BUSY);
  expect(complete<LIBUSB_TRANSFER_COMPLETED, 8>, 0, 8);
  expect(complete<LIBUSB_TRANSFER_COMPLETED, 9>, LIBUSB_ERROR_OVERFLOW);
  expect(complete<LIBUSB_TRANSFER_COMPLETED, -1>, LIBUSB_ERROR_OVERFLOW);
  expect(complete<LIBUSB_TRANSFER_TIMED_OUT>, LIBUSB_ERROR_TIMEOUT);
  expect(complete<LIBUSB_TRANSFER_STALL>, LIBUSB_ERROR_PIPE);
  expect(complete<LIBUSB_TRANSFER_NO_DEVICE>, LIBUSB_ERROR_NO_DEVICE);
  expect(complete<LIBUSB_TRANSFER_OVERFLOW>, LIBUSB_ERROR_OVERFLOW);
  expect(complete<LIBUSB_TRANSFER_ERROR>, LIBUSB_ERROR_IO);
  submitted = false;
  InterruptInput input(nullptr, 0x81, buffer, events, {pending, cancel});
  std::stop_source source;
  int length = 0;
  std::jthread stopper([&] {
    submitted.wait(false);
    source.request_stop();
  });
  assert(input.read(length, source.get_token()) == LIBUSB_ERROR_INTERRUPTED);
  stopper.join();
  submitted = false;
  assert(input.read(length, source.get_token()) == LIBUSB_ERROR_INTERRUPTED && !submitted);
}
