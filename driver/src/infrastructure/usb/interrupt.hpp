#pragma once
#include "capacity.hpp"
#include "const/errors.hpp"
#include "events.hpp"
#include <algorithm>
#include <condition_variable>
#include <dispatch/dispatch.h>
#include <libusb-1.0/libusb.h>
#include <limits>
#include <memory>
#include <span>
#include <stdexcept>
#include <stop_token>
#include <utility>
#include <vector>

struct TransferOperations {
  decltype(&libusb_submit_transfer) submit = libusb_submit_transfer;
  decltype(&libusb_cancel_transfer) cancel = libusb_cancel_transfer;
};

class InterruptInput {
  struct State {
    TransferCapacity capacity;
    std::shared_ptr<void> lease;
    std::shared_ptr<UsbEvents> events;
    std::vector<uint8_t> storage;
    std::unique_ptr<libusb_transfer, decltype(&libusb_free_transfer)> transfer{libusb_alloc_transfer(0),
                                                                               libusb_free_transfer};
    std::condition_variable signal;
    std::mutex mutex;
    bool completed{}, retired{};

    State(std::shared_ptr<void> owner, std::shared_ptr<UsbEvents> pump, size_t size, uint64_t device)
        : capacity(device), lease(std::move(owner)), events(std::move(pump)), storage(size) {
      if (!transfer)
        throw std::bad_alloc();
    }
  };

  std::unique_ptr<State> state;
  TransferOperations operations;
  std::span<uint8_t> buffer;

  static void LIBUSB_CALL finish(libusb_transfer *t) noexcept {
    auto *input = static_cast<State *>(t->user_data);
    {
      std::lock_guard guard(input->mutex);
      if (!input->retired) {
        input->completed = true;
        input->signal.notify_one();
        return;
      }
    }
    // The last pump reference must never join its own callback thread.
    dispatch_async_f(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), input,
                     [](void *p) { delete static_cast<State *>(p); });
  }

public:
  InterruptInput(libusb_device_handle *handle, uint8_t endpoint, std::span<uint8_t> bytes,
                 std::shared_ptr<UsbEvents> pump = UsbEvents::acquire(), TransferOperations ops = {},
                 std::shared_ptr<void> lease = {}, unsigned timeout = 250)
      : operations(ops), buffer(bytes) {
    if (!pump || !operations.submit || !operations.cancel || buffer.empty() || buffer.size() > 65535 ||
        (handle && !lease) || !timeout || timeout > 1000)
      throw std::invalid_argument(pulso::usbErrors::invalidUsbTransferConfiguration);
    state = std::make_unique<State>(std::move(lease), std::move(pump), bytes.size(),
                                    handle ? libusb_get_session_data(libusb_get_device(handle)) : 0);
    libusb_fill_interrupt_transfer(state->transfer.get(), handle, endpoint, state->storage.data(),
                                   int(buffer.size()), finish, state.get(), timeout);
  }

  bool retired() const noexcept { return !state; }

  int read(int &length, std::stop_token stop, size_t outgoing = 0) {
    using namespace std::chrono;
    length = 0;
    if (stop.stop_requested())
      return LIBUSB_ERROR_INTERRUPTED;
    if (!state || !state->capacity.available() || state->events->error() < 0)
      return LIBUSB_ERROR_IO;
    auto &s = *state;
    auto t = s.transfer.get();
    if (outgoing > buffer.size() || (outgoing && (t->endpoint & LIBUSB_ENDPOINT_IN)))
      return LIBUSB_ERROR_INVALID_PARAM;
    if (!(t->endpoint & LIBUSB_ENDPOINT_IN)) {
      t->length = int(outgoing ? outgoing : buffer.size());
      std::copy_n(buffer.begin(), t->length, s.storage.begin());
    }
    s.completed = false;
    int result = operations.submit(t);
    if (result < 0)
      return result;
    const auto deadline = steady_clock::now() + milliseconds(t->timeout + 100);
    std::unique_lock lock(s.mutex);
    while (!s.completed) {
      if (stop.stop_requested() || s.events->error() < 0 || steady_clock::now() >= deadline) {
        result = stop.stop_requested() ? LIBUSB_ERROR_INTERRUPTED : LIBUSB_ERROR_IO;
        lock.unlock();
        operations.cancel(t);
        lock.lock();
        if (!s.signal.wait_for(lock, milliseconds(150), [&] { return s.completed; })) {
          // Only finish may dispose this state. No caller memory is referenced.
          s.capacity.retire();
          s.retired = true;
          state.release();
        }
        return result;
      }
      s.signal.wait_for(lock, milliseconds(25), [&] { return s.completed; });
    }
    switch (t->status) {
    case LIBUSB_TRANSFER_COMPLETED:
      if (t->actual_length < 0 || t->actual_length > t->length)
        return LIBUSB_ERROR_OVERFLOW;
      length = t->actual_length;
      if (t->endpoint & LIBUSB_ENDPOINT_IN)
        std::copy_n(s.storage.begin(), length, buffer.begin());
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
