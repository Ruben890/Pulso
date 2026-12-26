#pragma once
#include "../../compatibility/usb/udc.h"
#include "infrastructure/share/server.hpp"
#include <SDL3/SDL.h>
#include <cassert>
#include <future>
#include <memory>
#include <poll.h>

namespace simulation {
constexpr int rounds = 500;
using Packet = std::array<uint8_t, 18>;

struct VirtualPad {
  share::Server server;
  int observer;
  void *client;
  SDL_JoystickID id;
  SDL_Gamepad *gamepad;
  SDL_Joystick *stick;
  Packet packet{};
  std::promise<int> completion;

  explicit VirtualPad(uint64_t session)
      : server(session, [](auto) {}), observer(share::join(session)), client(udc_join(session)) {
    assert(observer >= 0 && client);
    SDL_VirtualJoystickDesc desc{};
    SDL_INIT_INTERFACE(&desc);
    desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
    desc.name = "Pulso virtual";
    desc.naxes = SDL_GAMEPAD_AXIS_COUNT;
    desc.nbuttons = SDL_GAMEPAD_BUTTON_COUNT;
    id = SDL_AttachVirtualJoystick(&desc);
    gamepad = SDL_OpenGamepad(id);
    assert(gamepad && SDL_IsJoystickVirtual(id));
    stick = SDL_GetGamepadJoystick(gamepad);
  }

  ~VirtualPad() {
    SDL_CloseGamepad(gamepad);
    assert(SDL_DetachVirtualJoystick(id));
    udc_leave(client);
    close(observer);
  }

  void publish(const ControllerState &state, uint8_t seq) {
    completion = {};
    assert(
        udc_submit(client, &completion, packet.data(), packet.size(), 1, [](void *ptr, int size, int error) {
          static_cast<std::promise<int> *>(ptr)->set_value(error ? error : size);
        }) == 0);
    Packet raw{0x20, 0, seq, 14};
    server.publish(raw, &state);
  }

  void transfer(const ControllerState &expected, uint8_t seq) {
    pollfd event{observer, POLLIN, 0};
    share::Frame frame;
    assert(poll(&event, 1, 1500) == 1 && share::receive(observer, frame));
    assert(frame.hasState && frame.data[2] == seq && frame.output.axes == expected.axes &&
           frame.output.triggers == expected.triggers && frame.output.buttons == expected.buttons);
    auto done = completion.get_future();
    assert(done.wait_for(std::chrono::seconds(2)) == std::future_status::ready &&
           done.get() == int(packet.size()));
    assert(packet[2] == seq);
    auto word = [&](int i) { return packet[i] | (packet[i + 1] << 8); };
    for (int i = 0; i < 4; i++) {
      assert(SDL_SetJoystickVirtualAxis(stick, i, static_cast<int16_t>(word(10 + 2 * i))));
      assert(SDL_SetJoystickVirtualButton(stick, i, packet[4] & (16 << i)));
    }
    for (int i = 0; i < 2; i++) {
      int trigger = word(6 + 2 * i);
      assert(SDL_SetJoystickVirtualAxis(stick, SDL_GAMEPAD_AXIS_LEFT_TRIGGER + i,
                                        trigger * 65535 / 1023 - 32768));
    }
  }

  void check(const ControllerState &state) const {
    for (int i = 0; i < 4; i++) {
      assert(SDL_GetGamepadAxis(gamepad, SDL_GamepadAxis(i)) == state.axes[i]);
      assert(SDL_GetGamepadButton(gamepad, SDL_GamepadButton(i)) == bool(state.buttons & (1 << i)));
    }
    for (int i = 0; i < 2; i++) {
      int actual = SDL_GetGamepadAxis(gamepad, SDL_GamepadAxis(SDL_GAMEPAD_AXIS_LEFT_TRIGGER + i));
      assert(std::abs(actual - state.triggers[i] * 32767 / 1023) <= 2);
    }
  }
};

} // namespace simulation
