#pragma once
#include "features/haptics/play.hpp"
#include <SDL3/SDL.h>

namespace pulso {
struct Motor {
  SDL_Joystick *stick;
  haptics::Capabilities caps;

  haptics::Capabilities capabilities() const { return caps; }

  bool start(const haptics::Effect &e) const {
    return SDL_JoystickConnected(stick) &&
           (!(e.low || e.high) || SDL_RumbleJoystick(stick, haptics::intensity(e.low),
                                                     haptics::intensity(e.high), e.milliseconds)) &&
           (!(e.left || e.right) || SDL_RumbleJoystickTriggers(stick, haptics::intensity(e.left),
                                                               haptics::intensity(e.right), e.milliseconds));
  }

  bool stop() const {
    bool body = !caps.rumble || SDL_RumbleJoystick(stick, 0, 0, 0);
    bool triggers = !caps.triggers || SDL_RumbleJoystickTriggers(stick, 0, 0, 0);
    return body && triggers;
  }
};

} // namespace pulso
