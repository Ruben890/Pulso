#include "const/device.hpp"
#include "const/sdlHint.hpp"
#include "infrastructure/hid/haptic_session.hpp"
#include "motor.hpp"
#include <SDL3/SDL.h>
#include <iostream>
#include <memory>

namespace {
struct Runtime {
  ~Runtime() { SDL_Quit(); }
};
} // namespace

int main(int argc, char **argv) try {
  if (argc != 2 && argc != 8)
    return 2;
  haptics::Session session(argv[1]);
  std::string path = std::string(sdlDevice::prefix) + argv[1];
  SDL_SetHint(SDL_HINT_JOYSTICK_HIDAPI_COMBINE_JOY_CONS, sdlHint::disabled);
  SDL_SetHint(SDL_HINT_JOYSTICK_MFI, sdlHint::disabled);
  SDL_SetHint(SDL_HINT_JOYSTICK_IOKIT, sdlHint::disabled);
  if (!SDL_Init(SDL_INIT_JOYSTICK))
    return 1;
  Runtime runtime;
  int count{};
  std::unique_ptr<SDL_JoystickID, decltype(&SDL_free)> ids(SDL_GetJoysticks(&count), SDL_free);
  SDL_JoystickID match{};
  for (int i = 0; i < count; ++i) {
    auto id = ids.get()[i];
    auto candidate = SDL_GetJoystickPathForID(id);
    if (!candidate || path != candidate || SDL_IsJoystickVirtual(id))
      continue;
    if (match)
      return 1;
    match = id;
  }
  if (!match && argc == 2 && ids) {
    std::cout << 0;
    return 0;
  }
  if (!match)
    return 1;
  std::unique_ptr<SDL_Joystick, decltype(&SDL_CloseJoystick)> stick(SDL_OpenJoystick(match),
                                                                    SDL_CloseJoystick);
  if (!stick || !SDL_JoystickConnected(stick.get()))
    return 1;
  auto props = SDL_GetJoystickProperties(stick.get());
  pulso::Motor motor{stick.get(),
                     {SDL_GetBooleanProperty(props, SDL_PROP_JOYSTICK_CAP_RUMBLE_BOOLEAN, false),
                      SDL_GetBooleanProperty(props, SDL_PROP_JOYSTICK_CAP_TRIGGER_RUMBLE_BOOLEAN, false)}};
  if (argc == 2) {
    std::cout << int(motor.caps.rumble) + 2 * int(motor.caps.triggers);
    return 0;
  }
  std::array<std::string_view, 6> values{};
  for (size_t i = 0; i < values.size(); ++i)
    values[i] = argv[i + 2];
  auto effect = haptics::parse(values, motor.caps);
  return effect && haptics::play(motor, *effect, haptics::Session::wait) ? 0 : 1;
} catch (const std::exception &) {

  return 1;
}
