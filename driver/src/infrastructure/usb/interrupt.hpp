#pragma once
#include <atomic>
#include <libusb-1.0/libusb.h>
#include <memory>
#include <span>
#include <stop_token>

class InterruptInput {
  std::unique_ptr<libusb_transfer, decltype(&libusb_free_transfer)> transfer{libusb_alloc_transfer(0),
                                                                             libusb_free_transfer};
  std::atomic<bool> completed{};

  static void LIBUSB_CALL finish(libusb_transfer *t) {
    static_cast<InterruptInput *>(t->user_data)->completed.store(true, std::memory_order_release);
  }

public:
  InterruptInput(libusb_device_handle *handle, uint8_t endpoint, std::span<uint8_t> buffer) {
    if (!transfer)
      throw std::bad_alloc();
    libusb_fill_interrupt_transfer(transfer.get(), handle, endpoint, buffer.data(), int(buffer.size()),
                                   finish, this, 250);
  }

  int read(int &length, std::stop_token stop) {
    auto t = transfer.get();
    completed = false;
    int result = libusb_submit_transfer(t);
    if (result < 0)
      return result;
    std::stop_callback cancel(stop, [t] { libusb_cancel_transfer(t); });
    // Another session may dispatch our completion on the shared default context.
    while (!completed.load(std::memory_order_acquire)) {
      timeval wait{0, 10000};
      int r = libusb_handle_events_timeout(nullptr, &wait);
      if (r < 0 && r != LIBUSB_ERROR_INTERRUPTED && !result) {
        result = r;
        libusb_cancel_transfer(t);
      }
    }
    if (result)
      return result;
    length = t->actual_length;
    switch (t->status) {
    case LIBUSB_TRANSFER_COMPLETED:
      return 0;
    case LIBUSB_TRANSFER_TIMED_OUT:
      return LIBUSB_ERROR_TIMEOUT;
    case LIBUSB_TRANSFER_CANCELLED:
      return LIBUSB_ERROR_INTERRUPTED;
    case LIBUSB_TRANSFER_STALL:
      return LIBUSB_ERROR_PIPE;
    case LIBUSB_TRANSFER_NO_DEVICE:
      return LIBUSB_ERROR_NO_DEVICE;
    case LIBUSB_TRANSFER_OVERFLOW:
      return LIBUSB_ERROR_OVERFLOW;
    default:
      return LIBUSB_ERROR_IO;
    }
  }
};
