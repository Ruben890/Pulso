#pragma once
#include "../../compatibility/sdl/motor.hpp"
#include <cassert>

namespace simulation {
struct Motors {
  SDL_JoystickID id{};
  SDL_Joystick *stick{};
  Uint16 low{}, high{}, left{}, right{};

  Motors() {
    SDL_VirtualJoystickDesc desc{};
    SDL_INIT_INTERFACE(&desc);
    desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
    desc.nbuttons = SDL_GAMEPAD_BUTTON_COUNT;
    desc.userdata = this;
    desc.Rumble = [](void *ctx, Uint16 l, Uint16 r) {
      auto &pad = *static_cast<Motors *>(ctx);
      pad.low = l;
      pad.high = r;
      return true;
    };
    desc.RumbleTriggers = [](void *ctx, Uint16 l, Uint16 r) {
      auto &pad = *static_cast<Motors *>(ctx);
      pad.left = l;
      pad.right = r;
      return true;
    };
    id = SDL_AttachVirtualJoystick(&desc);
    stick = SDL_OpenJoystick(id);
    assert(stick);
  }

  ~Motors() {
    SDL_CloseJoystick(stick);
    assert(SDL_DetachVirtualJoystick(id));
  }
};

inline void motorTests() {
  Motors first, second;
  pulso::Motor motor{first.stick, {true, true}};
  assert(haptics::play(motor, {100, 0, 0, 50, 100, 2}, [&](unsigned ms) {
    if (ms) {
      assert(first.low == 65535 && first.right == 32767 && !first.high && !first.left);
      assert(!second.low && !second.right);
      return false;
    }
    return true;
  }));
  assert(!first.low && !first.right);
  assert(SDL_RumbleJoystick(second.stick, 0, 100, 100));
  assert(second.high == 100 && !first.high);
  assert(SDL_RumbleJoystick(second.stick, 0, 0, 0));
}
} // namespace simulation
