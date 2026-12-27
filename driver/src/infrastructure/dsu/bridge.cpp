#include "bridge.h"
#include "domain/inertial/engine.hpp"
#include "server.hpp"
#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdlib>
#include <memory>
#include <mutex>
#include <new>
#include <thread>

namespace {
using Clock = std::chrono::steady_clock;

void configureTilt(inertial::Profile &profile, PulsoProfile settings) {
  if (settings.horizontalRight)
    profile.rotation = inertial::Rotation::Right;
  else if (settings.horizontalLeft)
    profile.rotation = inertial::Rotation::Left;
  else
    profile.rotation = inertial::Rotation::Flat;
  profile.invertX = settings.invertX != 0;
  profile.invertY = settings.invertY != 0;
  profile.edgeBoost = settings.edgeBoost != 0;
  profile.horizontalAxis = inertial::tiltAxis(settings.horizontalAxis);
  profile.verticalAxis = inertial::tiltAxis(settings.verticalAxis);
  profile.absolute = settings.absoluteTilt != 0;
  profile.vertical = settings.verticalStart != 0;
  profile.tiltLimit = settings.tiltLimit ? std::min<unsigned>(settings.tiltLimit, 90) : 45;
}

struct Slot {
  inertial::Engine engine{};
  inertial::Profile profile{};
  bool right{}, connected{}, reset{}, triggerLeft{}, triggerRight{}, triggerStick{}, held{};
  PulsoInput value{};
  Clock::time_point last{};
  uint64_t edges{};

  dsu::Device sample(uint8_t index, Clock::time_point now, double dt) {
    if (reset) {
      reset = false;
      return {};
    }
    // Reader termination and inventory changes call pulso_reset. Event-only devices
    // can hold the same buttons and stick position indefinitely without new reports.
    if (!connected)
      return {};
    dsu::Device device;
    device.address = {2, 0, 0, 0, 0, uint8_t(index + 1)};
    device.connected = true;
    device.bluetooth = value.bluetooth;
    device.axes = {value.lx, value.ly, value.rx, value.ry};
    device.buttons = value.buttons;
    device.hat = value.hat;
    device.left = value.lt;
    device.right = value.rt;
    inertial::Input input;
    input.buttons = value.buttons;
    if (edges)
      engine.gesture(profile.gesture);
    edges = 0;
    input.x = (right ? value.rx : value.lx) / 32768.;
    input.y = (right ? value.ry : value.ly) / 32768.;
    input.valid = value.physical;
    input.physical = {{value.gx, value.gy, value.gz}, {value.ax, value.ay, value.az}};
    // Never integrate a stale angular rate while waiting for another IMU report.
    constexpr auto angularFreshness = std::chrono::milliseconds(500);
    if (input.valid && now - last > angularFreshness)
      input.physical.gyro = {};
    if (profile.source == inertial::Source::Physical && !input.valid)
      return {};
    device.motion = engine.step(profile, input, dt);
    return device;
  }
};
} // namespace

struct PulsoPreview {
  inertial::Engine engine;
};

PulsoPreview *pulso_preview_create() { return new (std::nothrow) PulsoPreview{}; }

void pulso_preview_free(PulsoPreview *preview) { delete preview; }

void pulso_preview_gesture(PulsoPreview *preview, PulsoProfile settings) {
  if (preview && settings.gesture <= uint8_t(inertial::Gesture::Center))
    preview->engine.gesture(
        {inertial::Gesture(settings.gesture), settings.duration, settings.intensity, settings.cycles, 0});
}

void pulso_preview_center(PulsoPreview *preview) {
  if (preview)
    preview->engine.center();
}

PulsoInput pulso_preview_step(PulsoPreview *preview, PulsoProfile settings, PulsoInput input,
                              double seconds) {
  if (!preview || settings.plane > uint8_t(inertial::Plane::YawRoll))
    return {};
  inertial::Profile profile{};
  configureTilt(profile, settings);
  profile.plane = inertial::Plane(settings.plane);
  profile.gain = {settings.pitch, settings.yaw, settings.roll};
  profile.deadzone = settings.deadzone;
  profile.smoothing = settings.smoothing;
  profile.quadratic = settings.quadratic;
  profile.gate = settings.gate;
  profile.modifier = settings.modifier;
  inertial::Input stick{};
  stick.x = (settings.right ? input.rx : input.lx) / 32768.;
  stick.y = (settings.right ? input.ry : input.ly) / 32768.;
  stick.buttons = input.buttons;
  if (settings.source == uint8_t(inertial::Source::Hybrid) && input.physical) {
    profile.source = inertial::Source::Hybrid;
    stick.valid = true;
    stick.physical = {{input.gx, input.gy, input.gz}, {input.ax, input.ay, input.az}};
  }
  const auto sample = preview->engine.step(profile, stick, seconds);
  PulsoInput result{};
  result.gx = sample.gyro[0];
  result.gy = sample.gyro[1];
  result.gz = sample.gyro[2];
  result.ax = sample.acceleration[0];
  result.ay = sample.acceleration[1];
  result.az = sample.acceleration[2];
  return result;
}

struct PulsoServer {
  dsu::Server socket{arc4random()};
  std::array<Slot, dsu::capacity> slots{};
  dsu::Server::Devices snapshot{};
  std::mutex lock;
  std::atomic<unsigned> clients{};
  std::atomic<bool> stopped{};
  std::thread worker;

  ~PulsoServer() {
    stopped = true;
    if (worker.joinable())
      worker.join();
  }

  void run(unsigned frequency) noexcept {
    using namespace std::chrono;
    const auto interval = microseconds(1000000 / frequency);
    auto previous = Clock::now() - interval;
    while (!stopped) {
      auto now = Clock::now();
      dsu::Server::Devices devices{};
      {
        std::lock_guard guard(lock);
        for (size_t i = 0; i < slots.size(); ++i)
          devices[i] = slots[i].sample(uint8_t(i), now, duration<double>(now - previous).count());
        snapshot = devices;
      }
      previous = now;
      clients = socket.tick(devices, duration_cast<microseconds>(now.time_since_epoch()).count());
      std::this_thread::sleep_until(now + interval);
    }
    socket.tick({}, duration_cast<microseconds>(Clock::now().time_since_epoch()).count());
  }
};

PulsoServer *pulso_start(uint16_t port, uint16_t frequency) {
  if (frequency < 30 || frequency > 200)
    return nullptr;
  try {
    auto server = std::make_unique<PulsoServer>();
    if (!server->socket.open(port))
      return nullptr;
    server->worker = std::thread(&PulsoServer::run, server.get(), frequency);
    return server.release();
  } catch (...) {
    return nullptr;
  }
}

void pulso_end(PulsoServer *server) { delete server; }

void pulso_configure(PulsoServer *server, uint8_t index, PulsoProfile settings) {
  if (!server || index >= dsu::capacity || settings.source > uint8_t(inertial::Source::Automatic) ||
      settings.plane > 2 || settings.gesture > uint8_t(inertial::Gesture::Center))
    return;
  std::lock_guard guard(server->lock);
  auto &slot = server->slots[index];
  slot.engine.center();
  slot.right = settings.right;
  slot.triggerLeft = settings.triggerLeft;
  slot.triggerRight = settings.triggerRight;
  slot.held = false;
  slot.triggerStick = settings.triggerStick;
  slot.edges = 0;
  slot.profile = {inertial::Source(settings.source),
                  inertial::Plane(settings.plane),
                  {settings.pitch, settings.yaw, settings.roll},
                  settings.deadzone,
                  settings.smoothing,
                  bool(settings.quadratic),
                  settings.gate,
                  settings.modifier,
                  settings.trigger,
                  {inertial::Gesture(settings.gesture), settings.duration, settings.intensity,
                   settings.cycles, settings.cooldown}};
  configureTilt(slot.profile, settings);
}

void pulso_input(PulsoServer *server, uint8_t index, PulsoInput input) {
  if (!server || index >= dsu::capacity)
    return;
  auto now = Clock::now();
  std::lock_guard guard(server->lock);
  auto &slot = server->slots[index];
  auto mask = slot.profile.trigger;
  bool held = (slot.triggerLeft && input.lt >= 160) || (slot.triggerRight && input.rt >= 160);
  if (slot.triggerStick) {
    const auto x = slot.right ? input.rx : input.lx;
    const auto y = slot.right ? input.ry : input.ly;
    held |= std::hypot(x, y) > (slot.held ? 22000 : 30000);
  }
  if ((held && !slot.held) || (mask && (input.buttons & mask) == mask && (slot.value.buttons & mask) != mask))
    slot.edges = 1;
  slot.held = held;
  slot.value = input;
  slot.last = now;
  slot.connected = true;
}

void pulso_reset(PulsoServer *server, uint8_t index) {
  if (!server || index >= dsu::capacity)
    return;
  std::lock_guard guard(server->lock);
  auto &slot = server->slots[index];
  slot = Slot{};
  server->snapshot[index] = {};
  slot.reset = true;
}

void pulso_center(PulsoServer *server, uint8_t index) {
  if (!server || index >= dsu::capacity)
    return;
  std::lock_guard guard(server->lock);
  server->slots[index].engine.center();
}

unsigned pulso_clients(PulsoServer *server) { return server ? server->clients.load() : 0; }

void pulso_gesture(PulsoServer *server, uint8_t index) {
  if (!server || index >= dsu::capacity)
    return;
  std::lock_guard guard(server->lock);
  auto &slot = server->slots[index];
  if (slot.connected)
    slot.engine.gesture(slot.profile.gesture);
}

PulsoInput pulso_monitor(PulsoServer *server, uint8_t index) {
  PulsoInput result{};
  if (!server || index >= dsu::capacity)
    return result;
  std::lock_guard guard(server->lock);
  const auto &device = server->snapshot[index];
  result.physical = device.connected;
  result.gx = device.motion.gyro[0];
  result.gy = device.motion.gyro[1];
  result.gz = device.motion.gyro[2];
  result.ax = device.motion.acceleration[0];
  result.ay = device.motion.acceleration[1];
  result.az = device.motion.acceleration[2];
  return result;
}
