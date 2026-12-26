#include "../../compatibility/usb/udc.h"
#include "infrastructure/share/server.hpp"
#include <cassert>
#include <future>
#ifdef PULSO_SDL2
#include <SDL2/SDL.h>
#else
#include <SDL3/SDL.h>
#endif

namespace {
struct Consumer {
  bool booleanResult{};
  std::promise<unsigned> started;
  std::promise<bool> stopped;
  share::Server server;
  void *client;

  explicit Consumer(uint64_t key)
      : server(
            key,
            [this](auto bytes) {
              if (bytes[8] || bytes[9])
                started.set_value(unsigned(bytes[8]) * 1000 + bytes[9]);
              else
                stopped.set_value(!bytes[6] && !bytes[7]);
            },
            getpid()),
        client(udc_join(key)) {
    assert(client);
  }

  ~Consumer() { udc_leave(client); }

  static bool submit(void *context, Uint16 low, Uint16 high) {
    auto *self = static_cast<Consumer *>(context);
    std::array<uint8_t, 13> packet{
        9, 0, 1, 9, 0, 15, 0, 0, uint8_t(low * 100u / 65535), uint8_t(high * 100u / 65535), 255, 0, 0xeb};
    bool ok = false;
    auto done = [](void *ctx, int length, int error) { *static_cast<bool *>(ctx) = !error && length == 13; };
    return !udc_submit(self->client, &ok, packet.data(), 13, 0, done) && ok;
  }
};

void test() {
  auto key = uint64_t(getpid()) << 32;
  Consumer first(key + 77), second(key + 78);
  auto start = first.started.get_future();
  auto stop = first.stopped.get_future();
  auto other = second.started.get_future();
  SDL_VirtualJoystickDesc desc{};
  desc.userdata = &first;
#ifdef PULSO_SDL2
  desc.type = SDL_JOYSTICK_TYPE_GAMECONTROLLER;
#else
  desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
#endif
  desc.nbuttons = 12;
#ifdef PULSO_SDL2
  desc.version = SDL_VIRTUAL_JOYSTICK_DESC_VERSION;
  // Probe only a disposable virtual joystick. SDL2 uses zero for success,
  // while some SDL2 compatibility builds forward a boolean to SDL3.
  bool called = false;
  desc.userdata = &called;
  desc.Rumble = [](void *ctx, Uint16, Uint16) {
    *static_cast<bool *>(ctx) = true;
    return 0;
  };
  const auto probeID = SDL_JoystickAttachVirtualEx(&desc);
  assert(probeID >= 0);
  auto probe = SDL_JoystickOpen(probeID);
  assert(probe);
  first.booleanResult = SDL_JoystickRumble(probe, 1, 1, 10) != 0;
  assert(called);
  SDL_JoystickClose(probe);
  assert(!SDL_JoystickDetachVirtual(probeID));
  desc.userdata = &first;
  desc.Rumble = [](void *ctx, Uint16 l, Uint16 h) {
    const bool booleanResult = static_cast<Consumer *>(ctx)->booleanResult;
    const bool accepted = Consumer::submit(ctx, l, h);
    if (booleanResult)
      return int(accepted);
    return accepted ? 0 : -1;
  };
  auto id = SDL_JoystickAttachVirtualEx(&desc);
  assert(id >= 0);
  auto stick = SDL_JoystickOpen(id);
  assert(stick && !SDL_JoystickRumble(stick, 65535, 32768, 500));
#else
  desc.version = sizeof(desc);
  desc.Rumble = Consumer::submit;
  auto id = SDL_AttachVirtualJoystick(&desc);
  assert(id);
  auto stick = SDL_OpenJoystick(id);
  assert(stick && SDL_RumbleJoystick(stick, 65535, 32768, 500));
#endif
  using namespace std::chrono_literals;
  assert(start.wait_for(2s) == std::future_status::ready && start.get() == 100050);
#ifdef PULSO_SDL2
  assert(!SDL_JoystickRumble(stick, 0, 0, 0));
  SDL_JoystickClose(stick);
  assert(!SDL_JoystickDetachVirtual(id));
#else
  assert(SDL_RumbleJoystick(stick, 0, 0, 0));
  SDL_CloseJoystick(stick);
  assert(SDL_DetachVirtualJoystick(id));
#endif
  assert(stop.wait_for(2s) == std::future_status::ready && stop.get());
  assert(other.wait_for(10ms) == std::future_status::timeout);
}
} // namespace

int main() {
  SDL_SetHint(SDL_HINT_JOYSTICK_HIDAPI, "0");
#ifdef PULSO_SDL2
  assert(!SDL_Init(SDL_INIT_JOYSTICK));
#else
  assert(SDL_Init(SDL_INIT_JOYSTICK));
#endif
  test();
  SDL_Quit();
}
