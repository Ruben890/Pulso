#include "const/gameProbe.hpp"
#include <SDL2/SDL.h>
#include <iostream>

int main() {
  if (SDL_Init(SDL_INIT_GAMECONTROLLER)) {
    std::cerr << SDL_GetError();
    return 1;
  }
  int n = SDL_NumJoysticks();
  std::cout << gameProbe::sdl2Count << n << '\n';
  for (int i = 0; i < n; i++)
    std::cout << SDL_JoystickNameForIndex(i) << gameProbe::gamepad << SDL_IsGameController(i) << '\n';
  SDL_Quit();
  return n < 0;
}
