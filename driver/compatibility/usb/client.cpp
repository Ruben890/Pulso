#include "infrastructure/share/channel.hpp"
#include "infrastructure/share/gip_output.hpp"
#include "udc.h"
#include <algorithm>
#include <deque>
#include <libusb-1.0/libusb.h>
#include <mutex>
#include <thread>

namespace {
struct Request {
  void *context;
  unsigned char *bytes;
  int size;
  udc_complete done;
};

class Client {
  int fd;
  share::Access access;
  uint32_t requestId{};
  std::mutex mutex;
  bool disconnected = false;
  std::deque<Request> pending;
  std::deque<share::Frame> backlog;
  std::jthread reader;

  static void complete(Request request, int length, int status) noexcept {
    try {
      request.done(request.context, length, status);
    } catch (...) {
      // Foreign callbacks cannot unwind into the USB reader.
    }
  }

  static void deliver(Request request, const share::Frame &frame) {
    auto length = std::min(request.size, int(frame.length));
    std::copy_n(frame.data.data(), length, request.bytes);
    if (frame.hasState)
      writeGipState({request.bytes, size_t(length)}, frame.output);
    complete(request, length, 0);
  }

  void receiveFrames() {
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
    share::Frame frame;
    while (share::receive(fd, frame)) {
      std::unique_lock lock(mutex);
      if (pending.empty()) {
        if (backlog.size() >= 8)
          backlog.pop_front();
        backlog.push_back(frame);
      } else {
        auto request = pending.front();
        pending.pop_front();
        lock.unlock();
        deliver(request, frame);
      }
    }
  }

  void readLoop() noexcept {
    try {
      receiveFrames();
    } catch (...) {
      shutdown(fd, SHUT_RDWR);
    }
    std::unique_lock lock(mutex);
    disconnected = true;
    lock.unlock();
    for (auto request : pending)
      complete(request, 0, LIBUSB_ERROR_NO_DEVICE);
    pending.clear();
  }

public:
  explicit Client(int socket, share::Access permissions)
      : fd(socket), access(permissions), reader([this] { readLoop(); }) {}

  ~Client() {
    shutdown(fd, SHUT_RDWR);
    reader.join();
    close(fd);
  }

  int submit(Request request, bool input) {
    std::unique_lock lock(mutex);
    if (disconnected)
      return LIBUSB_ERROR_NO_DEVICE;
    if (request.size < 0 || !request.bytes)
      return LIBUSB_ERROR_INVALID_PARAM;
    if (!input) {
      if (request.size <= 0 || request.size > 64)
        return LIBUSB_ERROR_INVALID_PARAM;
      share::Frame frame;
      frame.length = request.size;
      std::copy_n(request.bytes, request.size, frame.data.begin());
      if (access == share::Access::Rumble && share::normalizeRumble({frame.data.data(), frame.length})) {
        share::Packet packet;
        requestId = share::nextRequest(requestId);
        packet.encode(frame, share::Message::Output, requestId);
        if (!packet.sendTo(fd)) {
          shutdown(fd, SHUT_RDWR);
          return LIBUSB_ERROR_IO;
        }
      }
      // The host already initialized GIP. Consume redundant adapter setup locally.
      lock.unlock();
      complete(request, request.size, 0);
    } else if (!backlog.empty()) {
      auto frame = backlog.front();
      backlog.pop_front();
      lock.unlock();
      deliver(request, frame);
    } else if (pending.size() >= 256)
      return LIBUSB_ERROR_BUSY;
    else
      pending.push_back(request);
    return 0;
  }

  int cancel(void *context) {
    std::unique_lock lock(mutex);
    if (disconnected)
      return LIBUSB_ERROR_NO_DEVICE;
    auto it = std::find_if(pending.begin(), pending.end(), [&](auto &r) { return r.context == context; });
    if (it == pending.end())
      return LIBUSB_ERROR_NOT_FOUND;
    auto request = *it;
    pending.erase(it);
    lock.unlock();
    complete(request, 0, LIBUSB_ERROR_INTERRUPTED);
    return 0;
  }
};
} // namespace

extern "C" void *udc_join(unsigned long long session) {
  share::Access permissions{};
  int fd = share::join(session, &permissions);
  if (fd < 0)
    return nullptr;
  try {
    return new Client(fd, permissions);
  } catch (...) {
    close(fd);
    return nullptr;
  }
}

extern "C" void udc_leave(void *client) { delete static_cast<Client *>(client); }

extern "C" int udc_submit(void *client, void *context, unsigned char *data, int length, int input,
                          udc_complete done) {
  if (!client || !done)
    return LIBUSB_ERROR_INVALID_PARAM;
  try {
    return static_cast<Client *>(client)->submit({context, data, length, done}, input);
  } catch (...) {
    return LIBUSB_ERROR_NO_MEM;
  }
}

extern "C" int udc_cancel(void *client, void *context) {
  if (!client)
    return LIBUSB_ERROR_INVALID_PARAM;
  try {
    return static_cast<Client *>(client)->cancel(context);
  } catch (...) {
    return LIBUSB_ERROR_OTHER;
  }
}
