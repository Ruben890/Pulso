#include "motors.hpp"
#include "reentry.hpp"
#include "soak.hpp"
#include "virtual_pad.hpp"
#include <algorithm>
#include <chrono>
#include <ctime>
#include <iostream>
#include <string_view>
#include <sys/resource.h>
#include <thread>

namespace simulation {
template <int players> void simulate(int hz) {
  std::array<std::unique_ptr<VirtualPad>, players> pads;
  std::array<ControllerState, players> states{};
  for (int i = 0; i < players; i++)
    pads[i] = std::make_unique<VirtualPad>((uint64_t(getpid()) << 32) + i + 1);
  using Clock = std::chrono::steady_clock;
  std::array<double, rounds> elapsed{};
  auto startTime = Clock::now();
  auto cpu = std::clock();
  for (int tick = 0; tick < rounds; tick++) {
    if (hz)
      std::this_thread::sleep_until(startTime + std::chrono::microseconds(1000000LL * tick / hz));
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
  auto seconds = std::chrono::duration<double>(Clock::now() - startTime).count();
  auto cpuSeconds = double(std::clock() - cpu) / CLOCKS_PER_SEC;
  rusage usage{};
  assert(getrusage(RUSAGE_SELF, &usage) == 0);
  std::sort(elapsed.begin(), elapsed.end());
  std::cout << "SDL3 batch " << players << " hz_target " << hz << " samples " << rounds << " max_us "
            << elapsed.back() << " (us) median " << elapsed[rounds / 2] << " p95 "
            << elapsed[rounds * 95 / 100] << " p99 " << elapsed[rounds * 99 / 100] << " jitter_p95_p50_us "
            << elapsed[rounds * 95 / 100] - elapsed[rounds / 2] << " reports_s " << players * rounds / seconds
            << " CPU_percent " << 100 * cpuSeconds / seconds << " peak_RSS_bytes " << usage.ru_maxrss << '\n';
  pads[0].reset();
  SDL_UpdateGamepads();
  for (int i = 1; i < players; i++) {
    assert(SDL_GamepadConnected(pads[i]->gamepad));
    pads[i]->check(states[i]);
  }
}
} // namespace simulation

int main(int argc, char **argv) {
  using namespace simulation;
  SDL_SetHint(SDL_HINT_JOYSTICK_HIDAPI, "0");
  assert(SDL_Init(SDL_INIT_GAMEPAD));
  reentryTest();
  motorTests();
  if (argc == 3 && std::string_view(argv[1]) == "--soak") {
    int status = soak(argv[2], [] {
      simulate<8>(0);
      SDL_FlushEvents(SDL_EVENT_FIRST, SDL_EVENT_LAST);
    });
    SDL_Quit();
    return status;
  }
  bool paced = argc == 2 && std::string_view(argv[1]) == "--paced";
  if (argc > 1 && !paced) {
    SDL_Quit();
    return 2;
  }
  for (int hz : {0, 125, 250, 500, 1000}) {
    if (paced != (hz != 0))
      continue;
    simulate<1>(hz);
    simulate<2>(hz);
    simulate<4>(hz);
    simulate<6>(hz);
    simulate<8>(hz);
    simulate<16>(hz);
  }
  SDL_Quit();
  std::cout << "1/2/4/6/8/16 virtual pads, " << rounds * 37 * (paced ? 4 : 1)
            << " reports, isolation and disconnect passed\n";
}
