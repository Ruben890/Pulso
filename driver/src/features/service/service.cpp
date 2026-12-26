#include "service.hpp"
#include "access.hpp"
#include "infrastructure/usb/session.hpp"
#include <atomic>
#include <iostream>
#include <set>
#include <thread>

namespace {
struct Worker {
  std::atomic<bool> done{};
  std::chrono::steady_clock::time_point retry;
  std::jthread thread;

  Worker(Device device) {
    libusb_ref_device(device.usb);
    thread = std::jthread([this, device](std::stop_token stop) mutable {
      try {
        run(device, Mode::Serve, stop);
      } catch (const std::exception &e) {
        std::cerr << device.d.identity.id << " " << e.what() << std::endl;
      }
      libusb_unref_device(device.usb);
      retry = std::chrono::steady_clock::now() + std::chrono::seconds(5);
      done = true;
    });
  }
};
} // namespace

void serve() {
  requireVirtualHid();
  std::map<unsigned long, Worker> workers;
  for (;;) {
    Profiles profiles;
    Inventory inv(profiles);
    std::set<unsigned long> connected;
    for (auto &v : inv.devices) {
      auto session = libusb_get_session_data(v.usb);
      connected.insert(session);
      if (v.d.approved)
        workers.try_emplace(session, v);
    }
    std::erase_if(workers, [&](auto &entry) {
      return !connected.contains(entry.first) ||
             (entry.second.done && std::chrono::steady_clock::now() >= entry.second.retry);
    });
    std::this_thread::sleep_for(std::chrono::seconds(1));
  }
}
