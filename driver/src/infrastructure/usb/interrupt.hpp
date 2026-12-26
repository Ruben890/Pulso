#pragma once
#include "events.hpp"
#include <condition_variable>
#include <libusb-1.0/libusb.h>
#include <memory>
#include <span>
#include <stop_token>

class InterruptInput {
  std::unique_ptr<libusb_transfer, decltype(&libusb_free_transfer)> transfer{libusb_alloc_transfer(0),
                                                                             libusb_free_transfer};
  std::shared_ptr<UsbEvents> events = UsbEvents::acquire();
  std::condition_variable signal;
  std::mutex mutex;
  bool completed{};

  static void LIBUSB_CALL finish(libusb_transfer *t) {
    auto &input = *static_cast<InterruptInput *>(t->user_data);
    std::lock_guard guard(input.mutex);
    input.completed = true;
    input.signal.notify_one();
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
    std::unique_lock lock(mutex);
    while (!completed) {
      signal.wait_for(lock, std::chrono::milliseconds(100), [this] { return completed; });
      if (!completed && !result && (result = events->error()) < 0) {
        lock.unlock();
        libusb_cancel_transfer(t);
        lock.lock();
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
