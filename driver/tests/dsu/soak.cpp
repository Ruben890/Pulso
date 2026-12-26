#include "domain/dsu/protocol.hpp"
#include "domain/inertial/engine.hpp"
#include <cassert>
#include <chrono>
#include <iostream>

int main() {
  using Clock = std::chrono::steady_clock;
  using namespace std::chrono;
  std::array<inertial::Engine, 4> engines{};
  inertial::Profile profile;
  inertial::Input input;
  dsu::Device device;
  device.connected = true;
  constexpr unsigned frames = 24 * 60 * 60 * 100;
  double maxError{};
  uint64_t sum{};
  const auto start = Clock::now();
  for (unsigned tick = 0; tick < frames; ++tick) {
    for (unsigned i = 0; i < engines.size(); ++i) {
      input.x = double(int((tick + i * 20) % 201) - 100) / 100;
      input.y = double(int((tick + i * 90) % 179) - 89) / 89;
      device.motion = engines[i].step(profile, input, 0.01);
      auto [x, y, z] = device.motion.acceleration;
      const auto error = std::abs(std::hypot(x, y, z) - 1.);
      assert(std::isfinite(error) && error < 1e-8);
      maxError = std::max(error, maxError);
      if (tick % 100 == 0) {
        dsu::Packet packet(dsu::Type::Data, 5, i, device, tick, uint64_t(tick) * 10000);
        sum += dsu::read(packet.bytes, 8);
      }
    }
  }
  const double elapsed = duration<double>(Clock::now() - start).count();
  std::cout << "steps=" << frames * engines.size() << " elapsed_s=" << elapsed
            << " max_gravity_error=" << maxError << " crc_sum=" << sum << '\n';
}
