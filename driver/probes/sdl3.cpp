#include "const/gameProbe.hpp"
#include <SDL3/SDL.h>
#include <iostream>

int main() {
  if (!SDL_Init(SDL_INIT_GAMEPAD)) {
    std::cerr << SDL_GetError();
    return 1;
  }
  int n = 0;
  auto ids = SDL_GetJoysticks(&n);
  if (!ids) {
    std::cerr << SDL_GetError();
    return 1;
  }
  std::cout << gameProbe::sdl3Count << n << '\n';
  for (int i = 0; i < n; i++)
    std::cout << SDL_GetJoystickNameForID(ids[i]) << gameProbe::gamepad << SDL_IsGamepad(ids[i]) << '\n';
  SDL_free(ids);
  SDL_Quit();
}
