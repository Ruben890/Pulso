#include "live_test.hpp"
#include "live_token_test.hpp"
#include "stick_test.hpp"
#include <array>
#include <cassert>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <thread>

extern "C" void pulso_xbox_ble(const char *, uint8_t *, int) noexcept;

extern "C" void pulso_motor_power(const char *, uint16_t *, uint16_t *) noexcept;

int main() {
  LiveTest live;
  assert(!setenv("PULSO_HAPTICS_V1", "41,0;42,50;", 1));
  const char *profiles = "41,35,35,100,100,100,100,100,100,100,100,0,40,100,0,100,100,0,1,0,2,3,4,5,6,7,8,9;"
                         "42,0,0,100,80,100,100,100,100,100,100,0,100,100,0,100,100,0,0,1,2,3,4,5,6,7,8,9;";
  assert(setenv("PULSO_BLE_V1", profiles, 1) == 0);
  stickTests();
  std::array<uint16_t, 4> motors{10, 20, 80, 65535};
  for (unsigned channel : {0u, 2u})
    pulso_motor_power("DevSrvsID:43", &motors[channel], &motors[channel + 1]);
  assert(motors[0] == 10 && motors[3] == 65535);
  for (unsigned channel : {0u, 2u})
    pulso_motor_power("DevSrvsID:42", &motors[channel], &motors[channel + 1]);
  assert((motors == std::array<uint16_t, 4>{5, 10, 40, 32768}));
  for (unsigned channel : {0u, 2u})
    pulso_motor_power("DevSrvsID:41", &motors[channel], &motors[channel + 1]);
  assert((motors == std::array<uint16_t, 4>{}));
  const std::array<uint8_t, 17> raw{1, 0, 144, 255, 127, 0, 128, 255, 127, 0, 2, 0, 0, 4, 1, 16, 1};
  for (int i = 0; i < 1000; ++i) {
    auto first = raw, second = raw;
    pulso_xbox_ble("DevSrvsID:42", second.data(), 17);
    pulso_xbox_ble("DevSrvsID:41", first.data(), 17);
    assert(first[1] == 0 && first[2] == 128 && first[9] == 255 && first[10] == 3 && first[14] == 2);
    assert(second[1] == 0 && second[2] == 148 && second[9] == 0 && second[10] == 2 && second[14] == 1);
    assert(first[13] == 4 && first[15] == 16 && first[16] == 1);
  }
  for (auto path : {"DevSrvsID:0", "DevSrvsID:43", "DevSrvsID:41X", "41", ""}) {
    auto input = raw;
    pulso_xbox_ble(path, input.data(), 17);
    assert(input == raw);
  }
  for (int length = 0; length < 17; ++length) {
    auto input = raw;
    pulso_xbox_ble("DevSrvsID:41", input.data(), length);
    assert(input == raw);
  }

  auto level = []() {
    uint16_t low = 100, high = 100;
    pulso_motor_power("DevSrvsID:41", &low, &high);
    return low;
  };
  live.publish(std::string(profiles) + "\n41,67;42,50;\n\nEND");
  for (int i = 0; i < 100 && level() != 67; ++i)
    std::this_thread::sleep_for(std::chrono::milliseconds(20));
  assert(level() == 67);
  live.publish(std::string(profiles) + "\n41,0;43,50;\n\nEND");
  std::this_thread::sleep_for(std::chrono::milliseconds(400));
  assert(level() == 67);
}
