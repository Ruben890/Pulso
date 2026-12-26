#pragma once
#include "domain/model.hpp"
#include <chrono>
#include <iostream>

class LabStream {
  using Clock = std::chrono::steady_clock;
  Clock::time_point last{};

  static void emit(const ControllerState &state) {
    for (auto axis : state.axes)
      std::cout << ' ' << axis;
    std::cout << ' ' << state.buttons;
  }

public:
  void send(const ControllerState &raw, const ControllerState &output) {
    auto now = Clock::now();
    auto micros = std::chrono::duration_cast<std::chrono::microseconds>(now - last).count();
    std::cout << 1 << ' ' << (last == Clock::time_point{} ? 0 : micros);
    emit(raw);
    emit(output);
    std::cout << ' ' << int(raw.hat) << ' ' << raw.triggers[0] << ' ' << raw.triggers[1] << std::endl;
    last = now;
  }
};
