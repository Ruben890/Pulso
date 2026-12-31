#include "clock.hpp"
#include "const/axisProbe.hpp"
#include "target.hpp"
#include <SDL3/SDL.h>
#include <cstdio>
#include <cstring>

int main(int argc, char **argv) {
  auto target = diagnosticTarget();
  if (!target) {
    fprintf(stderr, axisProbe::selectDevice);
    return 2;
  }
  setvbuf(stdout, nullptr, _IOLBF, 0);
  if (!SDL_Init(SDL_INIT_GAMEPAD)) {
    fprintf(stderr, axisProbe::errorLine, SDL_GetError());
    return 1;
  }
  SDL_Gamepad *pad = nullptr;
  for (int n = 0; n < 100 && !pad; n++) {
    SDL_PumpEvents();
    int count = 0;
    auto ids = SDL_GetGamepads(&count);
    for (int j = 0; j < count && !pad; j++)
      if (SDL_GetGamepadVendorForID(ids[j]) == target->vendor &&
          SDL_GetGamepadProductForID(ids[j]) == target->product)
        pad = SDL_OpenGamepad(ids[j]);
    SDL_free(ids);
    SDL_Delay(10);
  }
  if (!pad) {
    fprintf(stderr, axisProbe::controllerError, SDL_GetError());
    SDL_Quit();
    return 1;
  }
  auto start = micros();
  const auto duration = argc == 2 && std::strcmp(argv[1], axisProbe::quick) == 0 ? 3000000 : 60000000;
  while (SDL_GamepadConnected(pad) && micros() - start < duration) {
    SDL_PumpEvents();
    SDL_UpdateGamepads();
    printf(axisProbe::sdlReport, micros(), SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_LEFTX),
           SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_LEFTY), SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_RIGHTX),
           SDL_GetGamepadAxis(pad, SDL_GAMEPAD_AXIS_RIGHTY));
    SDL_Delay(2);
  }
  SDL_CloseGamepad(pad);
  SDL_Quit();
}
