#include "session.hpp"
#include "context.hpp"
#include "domain/protocol/adapter.hpp"
#include "domain/protocol/gip_controls.hpp"
#include "domain/protocol/receiver.hpp"
#include "domain/protocol/usb_haptics.hpp"
#include "features/calibration/reload.hpp"
#include "features/haptics/play.hpp"
#include "features/service/access.hpp"
#include "infrastructure/hid/bridge.hpp"
#include "infrastructure/hid/haptic_session.hpp"
#include "infrastructure/hid/route.hpp"
#include "infrastructure/share/observer.hpp"
#include "infrastructure/share/server.hpp"
#include "interrupt.hpp"
#include "lab.hpp"
#include "output.hpp"
#include "share_watchdog.hpp"

#include <charconv>
#include <chrono>
#include <cstdlib>
#include <iostream>

namespace {
pid_t authorizedWriter() {
  auto value = std::getenv("PULSO_RUMBLE_PID");
  if (!value)
    return 0;
  std::string_view text(value);
  pid_t pid{};
  auto end = text.data() + text.size();
  auto result = std::from_chars(text.data(), end, pid);
  return result.ec == std::errc{} && result.ptr == end && pid > 0 ? pid : 0;
}

struct DeviceLease {
  UsbContext context;
  libusb_device_handle *h{};
  int claimed = -1;

  ~DeviceLease() {
    if (claimed >= 0)
      libusb_release_interface(h, claimed);
    if (h)
      libusb_close(h);
  }
};

struct Session {
  std::shared_ptr<DeviceLease> lease = std::make_shared<DeviceLease>();
  std::shared_ptr<UsbEvents> events = UsbEvents::acquire();
  std::atomic<uint8_t> stopEndpoint{};

  int output(uint8_t endpoint, std::span<uint8_t> bytes, unsigned timeout) noexcept {
    try {
      if (!endpoint || (endpoint & LIBUSB_ENDPOINT_IN))
        return LIBUSB_ERROR_INVALID_PARAM;
      InterruptInput transfer(lease->h, endpoint, bytes, events, {}, lease, timeout);
      int sent{};
      int result = transfer.read(sent, {});
      if (result)
        return result;
      return sent == int(bytes.size()) ? 0 : LIBUSB_ERROR_IO;
    } catch (...) {
      return LIBUSB_ERROR_IO;
    }
  }

  ~Session() {
    if (stopEndpoint) {
      uint8_t stop[]{9, 0, 1, 9, 0, 15, 0, 0, 0, 0, 0, 0, 0};
      output(stopEndpoint, stop, 100);
    }
  }

  void open(Device &v) {
    auto &h = lease->h;
    auto i = v.d.port;
    check(libusb_open(v.usb, &h));
    int config;
    check(libusb_get_configuration(h, &config));
    if (!config)
      check(libusb_set_configuration(h, i.config));
    else if (config != i.config)
      throw std::runtime_error("Other configuration active");
    int active = libusb_kernel_driver_active(h, i.number);
    check(active);
    if (active == 1)
      throw std::runtime_error("Native driver active");
    check(libusb_claim_interface(h, i.number));
    lease->claimed = i.number;
  }

  void write(Interface i, ControllerOutputReport report) {
    auto &b = report.data;
    if (b.empty())
      return;
    check(output(i.out, b, 1000));
  }
};
} // namespace

void run(Device &v, Mode mode, std::stop_token stop) {
  if (v.native && (mode == Mode::Capture || mode == Mode::Monitor || mode == Mode::Test))
    return observe(v.native, mode == Mode::Test);
  if ((mode == Mode::Lab || mode == Mode::Center || mode == Mode::Circle) &&
      (v.d.approved || v.d.state == ControllerConnectionState::Managed) && observeShared(v, mode))
    return;
  if (v.d.profile == VirtualProfile::MonitorOnly && mode != Mode::Capture)
    throw std::runtime_error("Passive capture only");
  if (!v.d.approved)
    throw std::runtime_error("USB access blocked: native, unknown or disabled profile");
  auto i = v.d.port;
  auto a = probe(i);
  if (!a || a->kind() != v.d.protocol)
    throw std::runtime_error("Protocol mismatch");
  if (mode == Mode::Serve) {
    requireVirtualHid();
    if (selectHidRoute(v.d, v.d.profile, true) != HidRoute::Generic)
      throw std::runtime_error("Virtual publication unavailable or already active");
  }
  if (mode == Mode::Share) {
    int fd = share::join(libusb_get_session_data(v.usb));
    if (fd >= 0) {
      close(fd);
      std::cout.put(std::getenv("PULSO_LAUNCH_PIPE") ? 2 : 1).flush();
      return;
    }
  }
  const auto expected = std::getenv("PULSO_USB_SESSION");
  const bool supervised = mode == Mode::Share && expected && std::getenv("PULSO_LAUNCH_PIPE");
  if (supervised && std::to_string(libusb_get_session_data(v.usb)) != expected)
    throw std::runtime_error("USB session changed before launch");
  usb::ShareWatchdog watchdog(supervised);
  Session session;
  gipusb::Engine engine;
  bool useGip = v.d.protocol == Protocol::Gip && mode != Mode::Capture;
  if (useGip)
    engine.discover();
  session.open(v);
  if (useGip)
    engine.opened();
  std::atomic<uint8_t> motorPower{v.d.config.motorPower};
  using Kind = usb::Output::Kind;
  std::array<uint8_t, 64> outputBuffer{};
  std::optional<InterruptInput> writer;
  std::optional<usb::Output> queue;
  std::atomic<bool> accepting{};
  auto effect = [&](std::span<const uint8_t> command) {
    if (command.size() != 13 || !accepting.load())
      return;
    const bool active =
        std::any_of(command.begin() + 6, command.begin() + 10, [](uint8_t value) { return value != 0; });
    session.stopEndpoint = i.out;
    queue->push(command, active ? Kind::Effect : Kind::Stop);
  };
  std::unique_ptr<share::Server> server;
  if (mode == Mode::Share || mode == Mode::Serve) {
    try {
      server = std::make_unique<share::Server>(
          libusb_get_session_data(v.usb),
          [&](std::span<const uint8_t> bytes) {
            if (mode != Mode::Share || v.d.protocol != Protocol::Gip || !share::rumble(bytes) || !i.out)
              return;
            std::array<uint8_t, 13> command{};
            std::copy(bytes.begin(), bytes.end(), command.begin());
            auto percent = motorPower.load();
            for (size_t index = 6; index <= 9; ++index)
              command[index] = haptics::scale(command[index], percent);
            effect(command);
          },
          mode == Mode::Share ? authorizedWriter() : 0,
          mode == Mode::Share && std::getenv("PULSO_LAUNCH_PIPE") ? STDIN_FILENO : -1, mode == Mode::Share);
    } catch (...) {
      if (mode == Mode::Share)
        throw;
    }
  }
  Publisher publisher;
  const auto output = std::getenv("PULSO_GIP_HID_OUTPUT");
  const bool vibration = mode == Mode::Serve && useGip && i.out && output &&
                         std::string_view(output) == "1" && v.d.identity.vid == 0x20d6 &&
                         v.d.identity.pid == 0x200c;
  PreferenceReload reload;
  if (useGip && (mode == Mode::Serve || mode == Mode::Lab || mode == Mode::Share))
    reload.start(v.d.identity, v.d.config);
  if (useGip) {
    session.write(i, engine.start());
    engine.started();
    if (mode != Mode::Initialize && i.out) {
      writer.emplace(session.lease->h, i.out, outputBuffer, session.events, TransferOperations{},
                     session.lease, 100);
      queue.emplace([&](std::span<uint8_t> packet) -> int {
        if (packet.empty() || packet.size() > outputBuffer.size())
          return LIBUSB_ERROR_INVALID_PARAM;
        std::copy(packet.begin(), packet.end(), outputBuffer.begin());
        int sent = 0;
        const auto status = writer->read(sent, {}, packet.size());
        if (status)
          return status;
        return sent == int(packet.size()) ? 0 : LIBUSB_ERROR_IO;
      });
    }
  } else if (mode != Mode::Capture)
    session.write(i, a->initialize());
  if (mode == Mode::Share)
    std::cout.put(1).flush();
  if (mode == Mode::Initialize) {
    std::cout << "Initialization transferred\n";
    return;
  }
  auto control = [&](const ControllerOutputReport &report) {
    if (!report.data.empty() && (!queue || !queue->push(report.data, Kind::Control)))
      throw std::runtime_error("USB output unavailable or saturated");
  };
  bool sampling = mode == Mode::Center || mode == Mode::Circle;
  auto until = std::chrono::steady_clock::now() + std::chrono::seconds(mode == Mode::Circle ? 8 : 5);
  Bytes b(i.size);
  InterruptInput input(session.lease->h, i.in, b, session.events, {}, session.lease);
  int packets = 0;
  LabStream stream;
  while ((mode != Mode::Test && !sampling) || std::chrono::steady_clock::now() < until) {
    if (stop.stop_requested() || (mode == Mode::Share && server->expired()))
      return;
    if (queue && !queue->healthy())
      throw std::runtime_error("USB writer failed");
    int n = 0;
    int r = input.read(n, stop);
    watchdog.tick();
    if (supervised && r == LIBUSB_ERROR_IO && (input.retired() || session.events->error() < 0))
      std::_Exit(EX_TEMPFAIL);
    if (stop.stop_requested())
      return;
    if (reload.apply(v.d.config)) {
      motorPower.store(v.d.config.motorPower);
      if (!v.d.config.motorPower && session.stopEndpoint) {
        uint8_t stopAll[]{9, 0, 1, 9, 0, 15, 0, 0, 0, 0, 0, 0, 0};
        effect(stopAll);
      }
    }
    if (vibration && (r == 0 || r == LIBUSB_ERROR_TIMEOUT)) {
      if (auto request = publisher.take()) {
        session.stopEndpoint = i.out;
        effect(engine
                   .rumble(haptics::scale(request->left, v.d.config.motorPower),
                           haptics::scale(request->right, v.d.config.motorPower), request->duration)
                   .data);
      }
    }
    if (r == LIBUSB_ERROR_TIMEOUT) {
      if (useGip)
        control(engine.requestIdentity());
      continue;
    }
    check(r);
    if (mode != Mode::Share && mode != Mode::Lab && !sampling && mode != Mode::Serve &&
        (mode != Mode::Test || packets++ < 6))
      std::cout << hexBytes(b.data(), n) << std::endl;
    if (useGip) {
      control(engine.receive({b.data(), size_t(n)}));
      if (queue && accepting.exchange(engine.allowsRumble()) && !engine.allowsRumble() &&
          session.stopEndpoint) {
        constexpr std::array<uint8_t, 13> neutral{9, 0, 1, 9, 0, 15};
        queue->push(neutral, Kind::Stop);
      }
      if (engine.status() == gipusb::Stage::Recovering) {
        if (publisher.active())
          publisher.send({});
        if (mode == Mode::Lab)
          stream.send({}, {});
        control(engine.start());
        engine.started();
      }
      control(engine.requestIdentity());
    }
    auto s = a->parse({b.data(), size_t(n)});
    auto shareButton = useGip ? gipusb::shareState(v.d.identity, {b.data(), size_t(n)}) : std::nullopt;
    if (useGip && !sampling) {
      if (s && shareButton.value_or(false))
        s->buttons |= gipusb::shareMask;
      s = engine.mergeGuide(s);
    }
    if (mode == Mode::Share && !s) {
      server->publish({b.data(), size_t(n)}, nullptr);
      continue;
    }
    if (!s || mode == Mode::Capture)
      continue;
    if (sampling) {
      for (auto x : s->axes)
        std::cout << x << " ";
      std::cout << "\n";
      if (++packets == 500 && mode == Mode::Center)
        return;
      continue;
    }
    auto outputState = calibrated(*s, v.d.config);
    if (useGip && v.d.config.buttonMap.size() <= 10)
      outputState.buttons |= s->buttons & gipusb::Engine::guideMask;
    if (mode == Mode::Lab) {
      stream.send(*s, outputState);
      continue;
    }
    *s = outputState;
    if (mode == Mode::Share) {
      server->publish({b.data(), size_t(n)}, &*s);
      continue;
    }
    if (mode == Mode::Serve) {
      if (!publisher.active()) {
        auto caps = a->capabilities();
        if (useGip)
          caps.buttons = shareButton.has_value() ? 12 : 11;
        publisher.start(v.d.identity, caps, vibration);
      }
      publisher.send(*s);
      if (server)
        server->publish({b.data(), size_t(n)}, &*s);
      continue;
    }
    std::cout << "buttons=" << s->buttons << " hat=" << int(s->hat) << " axes=";
    for (auto x : s->axes)
      std::cout << x << " ";
    std::cout << "triggers=" << s->triggers[0] << "," << s->triggers[1] << std::endl;
    if (mode == Mode::Test)
      return;
  }
  if (mode == Mode::Center || (mode == Mode::Circle && packets >= 30))
    return;
  throw std::runtime_error("No valid input in 5 seconds");
}

void usbPulse(Device &device, const std::string &registry, const haptics::Effect &effect) {
  const auto caps = haptics::usbCapabilities(device.d);
  if (!effect.valid(caps) || std::to_string(libusb_get_session_data(device.usb)) != registry)
    throw std::runtime_error("Unsupported or stale USB session");
  haptics::Session lock(registry);
  Session session;
  auto port = device.d.port;
  const bool gipMode = device.d.protocol == Protocol::Gip;
  gipusb::Engine engine;
  session.open(device);
  if (gipMode) {
    engine.discover();
    engine.opened();
    session.write(port, engine.start());
    engine.started();
    Bytes buffer(port.size);
    InterruptInput input(session.lease->h, port.in, buffer, session.events, {}, session.lease);
    const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(2);
    while (engine.status() != gipusb::Stage::InputActive) {
      if (!haptics::Session::wait(0))
        return;
      if (std::chrono::steady_clock::now() >= until)
        throw std::runtime_error("No GIP input");
      int bytes{};
      int result = input.read(bytes, {});
      if (result == LIBUSB_ERROR_TIMEOUT)
        continue;
      check(result);
      session.write(port, engine.receive({buffer.data(), size_t(bytes)}));
      if (engine.status() == gipusb::Stage::Recovering) {
        session.write(port, engine.start());
        engine.started();
      }
    }
  }

  struct Motor {
    Session &session;
    gipusb::Engine &engine;
    uint8_t endpoint;
    bool gipMode;
    haptics::Capabilities caps;

    haptics::Capabilities capabilities() const { return caps; }

    bool start(const haptics::Effect &e) const {
      auto report =
          gipMode ? engine.rumble(e.low, e.high, (e.milliseconds + 9) / 10, e.left, e.right, caps.triggers)
                  : xbox360().rumble(e.low * 255 / 100, e.high * 255 / 100);
      return !report.data.empty() && !session.output(endpoint, report.data, 100);
    }

    bool stop() const { return start({}); }
  } motor{session, engine, port.out, gipMode, caps};

  if (!haptics::play(motor, effect, haptics::Session::wait))
    throw std::runtime_error("USB pulse rejected");
}

void receiverLab(Device &device, unsigned slot, const std::string &connection, ReceiverAction action) {
  using namespace xboxreceiver;
  if (slot >= device.receiverPorts.size() || device.native ||
      device.d.state != ControllerConnectionState::Unknown || device.d.protocol != Protocol::Unknown ||
      !libusb_get_session_data(device.usb) ||
      std::to_string(libusb_get_session_data(device.usb)) != connection)
    throw std::runtime_error("Receiver unavailable");
  const auto port = device.receiverPorts[slot];
  if (xboxreceiver::slot(device.d.identity, port) != slot)
    throw std::runtime_error("Receiver interface mismatch");
  auto selected = device;
  selected.d.port = port;
  Session session;
  session.open(selected);
  auto send = [&](auto command) { check(session.output(port.out, command, 250)); };
  std::array<uint8_t, 32> buffer{};
  InterruptInput input(session.lease->h, port.in, buffer, session.events, {}, session.lease);
  auto identity = device.d.identity;
  identity.serial = "receiver-" + (identity.serial.empty() ? identity.id : identity.serial) + "-slot-" +
                    std::to_string(slot + 1);
  ControllerConfiguration profile;
  loadPreferences(identity, profile);
  PreferenceReload reload;
  if (action == ReceiverAction::Observe)
    reload.start(identity, profile);
  Slot player;
  LabStream stream;
  send(inquiry);
  const auto until = std::chrono::steady_clock::now() + std::chrono::seconds(30);
  bool received = false;
  while (std::chrono::steady_clock::now() < until) {
    int length{};
    int status = input.read(length, {});
    if (status == LIBUSB_ERROR_TIMEOUT)
      continue;
    check(status);
    switch (player.consume({buffer.data(), size_t(length)})) {
    case Slot::Event::Connected:
      std::cerr << "Receiver slot " << slot + 1 << " connected\n";
      break;
    case Slot::Event::RequestCapabilities:
      if (player.battery)
        std::cerr << "Receiver slot " << slot + 1 << " battery " << *player.battery << "%\n";
      if (action == ReceiverAction::Identify) {
        auto command = player.led(slot);
        if (!command)
          throw std::runtime_error("LED unavailable");
        send(*command);
        return;
      }
      send(capabilities);
      break;
    case Slot::Event::Battery:
      std::cerr << "Receiver slot " << slot + 1 << " battery " << *player.battery << "%\n";
      break;
    case Slot::Event::Capabilities:
      if (action == ReceiverAction::Pulse) {
        auto start =
            player.motors(haptics::scale(25, profile.motorPower), haptics::scale(20, profile.motorPower));
        auto stop = player.motors(0, 0);
        if (!start || !stop || !profile.motorPower)
          throw std::runtime_error("Receiver rumble unavailable");
        auto result = session.output(port.out, *start, 100);
        if (!result)
          std::this_thread::sleep_for(std::chrono::milliseconds(150));
        send(*stop);
        check(result);
        return;
      }
      std::cerr << "Receiver slot " << slot + 1 << " rumble " << player.rumble << "\n";
      break;
    case Slot::Event::Input:
      received = true;
      if (action == ReceiverAction::Observe) {
        reload.apply(profile);
        stream.send(player.state, calibrated(player.state, profile));
      }
      break;
    case Slot::Event::Disconnected:
      std::cerr << "Receiver slot " << slot + 1 << " disconnected\n";
      if (action != ReceiverAction::Observe)
        throw std::runtime_error("Player disconnected");
      stream.send({}, {});
      break;
    default:
      break;
    }
  }
  if (!received || action != ReceiverAction::Observe)
    throw std::runtime_error("No receiver response");
}
