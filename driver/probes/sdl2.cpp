#include <SDL2/SDL.h>
#include <iostream>

int main() {
  if (SDL_Init(SDL_INIT_GAMECONTROLLER)) {
    std::cerr << SDL_GetError();
    return 1;
  }
  int n = SDL_NumJoysticks();
  std::cout << "SDL2 joysticks=" << n << "\n";
  for (int i = 0; i < n; i++)
    std::cout << SDL_JoystickNameForIndex(i) << " gamepad=" << SDL_IsGameController(i) << "\n";
  SDL_Quit();
  return n < 0;
}
