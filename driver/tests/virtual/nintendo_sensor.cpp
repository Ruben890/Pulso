#include "domain/protocol/switch_imu.hpp"
#include <SDL3/SDL.h>
#include <cassert>
#include <numbers>

namespace {
void check(SDL_Gamepad *game, SDL_SensorType type, const std::array<int, 3> &raw, double scale,
           Uint64 timestamp) {
  std::array<float, 3> sent{}, received{};
  for (size_t i = 0; i < 3; ++i)
    sent[i] = float(raw[i] * scale);
  assert(SDL_SendJoystickVirtualSensorData(SDL_GetGamepadJoystick(game), type, timestamp, sent.data(), 3));
  SDL_UpdateJoysticks();
  assert(SDL_GetGamepadSensorData(game, type, received.data(), 3));
  assert(received == sent);
  SDL_Event event;
  bool found = false;
  while (SDL_PollEvent(&event)) {
    if (event.type != SDL_EVENT_GAMEPAD_SENSOR_UPDATE || event.gsensor.which != SDL_GetGamepadID(game))
      continue;
    assert(event.gsensor.sensor == type && event.gsensor.sensor_timestamp == timestamp);
    assert(std::equal(received.begin(), received.end(), event.gsensor.data));
    found = true;
  }
  assert(found);
}
} // namespace

int main() {
  assert(SDL_Init(SDL_INIT_GAMEPAD));
  SDL_VirtualJoystickDesc desc{};
  SDL_INIT_INTERFACE(&desc);
  const SDL_VirtualJoystickSensorDesc sensors[] = {{SDL_SENSOR_GYRO, 200}, {SDL_SENSOR_ACCEL, 200}};
  desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
  desc.naxes = SDL_GAMEPAD_AXIS_COUNT;
  desc.nbuttons = SDL_GAMEPAD_BUTTON_COUNT;
  desc.nsensors = 2;
  desc.sensors = sensors;
  auto id = SDL_AttachVirtualJoystick(&desc);
  auto *game = SDL_OpenGamepad(id);
  assert(game);
  for (auto &s : sensors)
    assert(SDL_GamepadHasSensor(game, s.type) && SDL_SetGamepadSensorEnabled(game, s.type, true));
  nintendo::Imu imu;
  std::array<uint8_t, 49> packet{0x30};
  for (size_t i = 13; i < 49; ++i)
    packet[i] = uint8_t(i);
  auto report = nintendo::decode(nintendo::Model::Pro, packet);
  assert(report);
  for (auto frame : imu.process(nintendo::Model::Pro, *report, 50000)) {
    check(game, SDL_SENSOR_GYRO, frame.reading.milliDegrees, std::numbers::pi / 180000., frame.micros * 1000);
    check(game, SDL_SENSOR_ACCEL, frame.reading.milliGravity, SDL_STANDARD_GRAVITY / 1000.,
          frame.micros * 1000);
  }
  for (auto &s : sensors)
    assert(SDL_SetGamepadSensorEnabled(game, s.type, false));
  SDL_CloseGamepad(game);
  assert(SDL_DetachVirtualJoystick(id));
  SDL_Quit();
}
