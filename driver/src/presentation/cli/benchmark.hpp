#pragma once
#include "../../../shared/const/json/diagnostic.hpp"
#include "const/diagnostics.hpp"
#include "const/errors.hpp"
#include "domain/protocol/adapter.hpp"
#include "infrastructure/hid/bridge.hpp"
#include "infrastructure/json/json.hpp"
#include <algorithm>
#include <chrono>
#include <stdexcept>

namespace diagnostics {
inline Json benchmark() {
  using Clock = std::chrono::steady_clock;
  constexpr size_t samples = 10000;
  constexpr size_t batch = 64;
  std::vector<int64_t> times(samples);
  ControllerConfiguration config;
  config.calibration.stickRadii = {3932, 4915};
  config.buttonMap = {1, 0, 2, 3, 4, 5, 6, 7, 8, 9};
  std::array<uint8_t, 18> raw{0x20, 0, 1, 14, 16};
  uint64_t check{};
  auto &parser = gip();
  for (size_t i = 0; i < samples; ++i) {
    const auto begin = Clock::now();
    for (size_t j = 0; j < batch; ++j) {
      raw[10] = uint8_t(i * batch + j);
      raw[11] = uint8_t((i * batch + j) >> 8);
      auto state = parser.parse(raw);
      if (!state)
        throw std::runtime_error(pulso::cliErrors::benchmarkInputRejected);
      auto report = encode(calibrated(*state, config));
      check += report[4] + report[5] + report[1];
    }
    times[i] = std::chrono::duration_cast<std::chrono::nanoseconds>(Clock::now() - begin).count() / batch;
  }
  std::sort(times.begin(), times.end());
  auto result = object();
  put(result, jsonFields::diagnostic::scope, diagnosticText::benchmark);
  put(result, jsonFields::diagnostic::batch, int(batch));
  put(result, jsonFields::diagnostic::samples, int(samples));
  put(result, jsonFields::diagnostic::checksum, int(check));
  auto metric = [&](const char *name, size_t index) {
    json_object_object_add(result.get(), name, json_object_new_int64(times[index]));
  };
  metric(jsonFields::diagnostic::median, samples / 2 - 1);
  metric(jsonFields::diagnostic::p95, samples * 95 / 100 - 1);
  metric(jsonFields::diagnostic::p99, samples * 99 / 100 - 1);
  metric(jsonFields::diagnostic::p999, samples * 999 / 1000 - 1);
  metric(jsonFields::diagnostic::maximum, samples - 1);
  return result;
}
} // namespace diagnostics
