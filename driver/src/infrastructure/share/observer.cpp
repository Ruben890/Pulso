#include "observer.hpp"
#include "channel.hpp"
#include "const/errors.hpp"
#include "domain/protocol/adapter.hpp"
#include "domain/protocol/gip_controls.hpp"
#include "infrastructure/usb/lab.hpp"
#include <poll.h>

bool observeShared(Device &device, Mode mode) {
  using Clock = std::chrono::steady_clock;
  auto port = probe(device.d.port);
  if (!port)
    return false;
  int fd = share::join(libusb_get_session_data(device.usb));
  if (fd < 0)
    return false;

  struct Connection {
    int socket;

    ~Connection() { close(socket); }
  } connection{fd};

  LabStream stream;
  gipusb::ObserverControls controls;
  auto until = Clock::now() + std::chrono::seconds(mode == Mode::Circle ? 8 : 5);
  int samples = 0;
  while (mode == Mode::Lab || Clock::now() < until) {
    pollfd event{fd, POLLIN, 0};
    if (poll(&event, 1, 100) == 0)
      continue;
    share::Frame frame;
    if (!share::receive(fd, frame))
      throw std::runtime_error(pulso::shareErrors::sharedUsbDisconnected);
    auto state = port->parse({frame.data.data(), frame.length});
    if (mode == Mode::Lab && frame.hasState && port->kind() == Protocol::Gip)
      state = controls.update(device.d.identity, {frame.data.data(), frame.length}, state);
    if (!state)
      continue;
    if (mode == Mode::Lab) {
      if (frame.hasState)
        stream.send(*state, frame.output);
    } else {
      for (auto axis : state->axes)
        std::cout << axis << " ";
      std::cout << '\n';
      if (++samples == 500 && mode == Mode::Center)
        return true;
    }
  }
  if (mode == Mode::Circle && samples < 30)
    throw std::runtime_error(pulso::shareErrors::insufficientSamples);
  return true;
}
