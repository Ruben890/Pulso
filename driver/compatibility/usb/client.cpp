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
  std::mutex mutex;
  bool disconnected = false;
  std::deque<Request> pending;
  std::deque<share::Frame> backlog;
  std::jthread reader;

  static void deliver(Request request, const share::Frame &frame) {
    auto length = std::min(request.size, int(frame.length));
    std::copy_n(frame.data.data(), length, request.bytes);
    if (frame.hasState)
      writeGipState({request.bytes, size_t(length)}, frame.output);
    request.done(request.context, length, 0);
  }

  void readLoop() {
    pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
    share::Frame frame;
    while (share::receive(fd, frame)) {
      std::lock_guard lock(mutex);
      if (pending.empty()) {
        if (backlog.size() >= 8)
          backlog.pop_front();
        backlog.push_back(frame);
      } else {
        auto request = pending.front();
        pending.pop_front();
        deliver(request, frame);
      }
    }
    std::lock_guard lock(mutex);
    disconnected = true;
    for (auto request : pending)
      request.done(request.context, 0, LIBUSB_ERROR_NO_DEVICE);
    pending.clear();
  }

public:
  explicit Client(int socket) : fd(socket), reader([this] { readLoop(); }) {}

  ~Client() {
    shutdown(fd, SHUT_RDWR);
    reader.join();
    close(fd);
  }

  int submit(Request request, bool input) {
    std::lock_guard lock(mutex);
    if (disconnected)
      return LIBUSB_ERROR_NO_DEVICE;
    if (request.size < 0 || !request.bytes)
      return LIBUSB_ERROR_INVALID_PARAM;
    if (!input) {
      if (request.size > 64)
        return LIBUSB_ERROR_INVALID_PARAM;
      share::Frame frame;
      frame.length = request.size;
      std::copy_n(request.bytes, request.size, frame.data.begin());
      if (frame.length && send(fd, &frame, sizeof(frame), MSG_DONTWAIT) != sizeof(frame)) {
        shutdown(fd, SHUT_RDWR);
        return LIBUSB_ERROR_IO;
      }
      request.done(request.context, request.size, 0);
    } else if (!backlog.empty()) {
      deliver(request, backlog.front());
      backlog.pop_front();
    } else
      pending.push_back(request);
    return 0;
  }

  int cancel(void *context) {
    std::lock_guard lock(mutex);
    auto it = std::find_if(pending.begin(), pending.end(), [&](auto &r) { return r.context == context; });
    if (it == pending.end())
      return LIBUSB_ERROR_NOT_FOUND;
    auto done = it->done;
    pending.erase(it);
    done(context, 0, LIBUSB_ERROR_INTERRUPTED);
    return 0;
  }
};
} // namespace

extern "C" void *udc_join(unsigned long long session) {
  int fd = share::join(session);
  if (fd < 0)
    return nullptr;
  try {
    return new Client(fd);
  } catch (...) {
    close(fd);
    return nullptr;
  }
}

extern "C" void udc_leave(void *client) { delete static_cast<Client *>(client); }

extern "C" int udc_submit(void *client, void *context, unsigned char *data, int length, int input,
                          udc_complete done) {
  try {
    return static_cast<Client *>(client)->submit({context, data, length, done}, input);
  } catch (...) {
    return LIBUSB_ERROR_NO_MEM;
  }
}

extern "C" int udc_cancel(void *client, void *context) {
  return static_cast<Client *>(client)->cancel(context);
}
