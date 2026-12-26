#include "virtual_pad.hpp"
#include <algorithm>
#include <chrono>
#include <iostream>

namespace simulation {
template <int players> void simulate() {
  std::array<std::unique_ptr<VirtualPad>, players> pads;
  std::array<ControllerState, players> states{};
  for (int i = 0; i < players; i++)
    pads[i] = std::make_unique<VirtualPad>((uint64_t(getpid()) << 32) + i + 1);
  using Clock = std::chrono::steady_clock;
  std::array<double, rounds> elapsed{};
  for (int tick = 0; tick < rounds; tick++) {
    const auto start = Clock::now();
    for (int i = 0; i < players; i++) {
      auto &s = states[i];
      s = {};
      if (tick % (players + 1) == players || tick % (players + 1) == i) {
        s.axes[i % 4] = (i % 2 ? -1 : 1) * (12000 + tick + i * 1000);
        s.buttons = 1 << (i % 4);
        s.triggers[i % 2] = 500 + tick;
      }
      pads[i]->publish(s, tick);
    }
    for (int i = 0; i < players; i++)
      pads[i]->transfer(states[i], tick);
    SDL_UpdateGamepads();
    for (int i = 0; i < players; i++)
      pads[i]->check(states[i]);
    elapsed[tick] = std::chrono::duration<double, std::micro>(Clock::now() - start).count();
  }
  std::sort(elapsed.begin(), elapsed.end());
  std::cout << "SDL3 batch " << players << " (us) median " << elapsed[rounds / 2] << " p95 "
            << elapsed[rounds * 95 / 100] << '\n';
  pads[0].reset();
  SDL_UpdateGamepads();
  for (int i = 1; i < players; i++) {
    assert(SDL_GamepadConnected(pads[i]->gamepad));
    pads[i]->check(states[i]);
  }
}
} // namespace simulation

int main() {
  using namespace simulation;
  SDL_SetHint(SDL_HINT_JOYSTICK_HIDAPI, "0");
  assert(SDL_Init(SDL_INIT_GAMEPAD));
  simulate<4>();
  simulate<6>();
  SDL_Quit();
  std::cout << "4 and 6 virtual pads, " << rounds * 10 << " reports, isolation and disconnect passed\n";
}
