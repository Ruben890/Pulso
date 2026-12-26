#pragma once
#include "events.hpp"
#include <condition_variable>
#include <libusb-1.0/libusb.h>
#include <limits>
#include <memory>
#include <span>
#include <stdexcept>
#include <stop_token>
#include <utility>

struct TransferOperations {
  decltype(&libusb_submit_transfer) submit = libusb_submit_transfer;
  decltype(&libusb_cancel_transfer) cancel = libusb_cancel_transfer;
};

class InterruptInput {
  std::unique_ptr<libusb_transfer, decltype(&libusb_free_transfer)> transfer{libusb_alloc_transfer(0),
                                                                             libusb_free_transfer};
  std::shared_ptr<UsbEvents> events;
  TransferOperations operations;
  std::condition_variable signal;
  std::mutex mutex;
  bool completed{};

  static void LIBUSB_CALL finish(libusb_transfer *t) noexcept {
    auto &input = *static_cast<InterruptInput *>(t->user_data);
    std::lock_guard guard(input.mutex);
    input.completed = true;
    input.signal.notify_one();
  }

public:
  InterruptInput(libusb_device_handle *handle, uint8_t endpoint, std::span<uint8_t> buffer,
                 std::shared_ptr<UsbEvents> pump = UsbEvents::acquire(), TransferOperations ops = {})
      : events(std::move(pump)), operations(ops) {
    if (!events || !operations.submit || !operations.cancel || buffer.empty() ||
        buffer.size() > size_t(std::numeric_limits<int>::max()))
      throw std::invalid_argument("Invalid USB input configuration");
    if (!transfer)
      throw std::bad_alloc();
    libusb_fill_interrupt_transfer(transfer.get(), handle, endpoint, buffer.data(), int(buffer.size()),
                                   finish, this, 250);
  }

  int read(int &length, std::stop_token stop) {
    length = 0;
    if (stop.stop_requested())
      return LIBUSB_ERROR_INTERRUPTED;
    auto t = transfer.get();
    completed = false;
    int result = operations.submit(t);
    if (result < 0)
      return result;
    std::stop_callback cancel(stop, [this, t] { operations.cancel(t); });
    std::unique_lock lock(mutex);
    while (!completed) {
      signal.wait_for(lock, std::chrono::milliseconds(100), [this] { return completed; });
      if (!completed && !result && (result = events->error()) < 0) {
        lock.unlock();
        operations.cancel(t);
        lock.lock();
      }
    }
    if (result)
      return result;
    switch (t->status) {
    case LIBUSB_TRANSFER_COMPLETED:
      if (t->actual_length < 0 || t->actual_length > t->length)
        return LIBUSB_ERROR_OVERFLOW;
      length = t->actual_length;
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
