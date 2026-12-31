#pragma once
#include "const/output.hpp"
#include "domain/model.hpp"
#include "domain/motion.hpp"
#include <chrono>
#include <iostream>

class LabStream {
  using Clock = std::chrono::steady_clock;
  Clock::time_point last{};

  static void emit(const ControllerState &state) {
    for (auto axis : state.axes)
      std::cout << ' ' << axis;
    std::cout << ' ' << uint16_t(state.buttons);
  }

public:
  static int64_t timeMicros() {
    return std::chrono::duration_cast<std::chrono::microseconds>(Clock::now().time_since_epoch()).count();
  }

  void send(const ControllerState &raw, const ControllerState &output,
            const std::optional<motion::Reading> &sensors = {}, int64_t timestamp = 0) {
    auto now = timestamp ? Clock::time_point(std::chrono::microseconds(timestamp)) : Clock::now();
    if (now <= last)
      now = last + std::chrono::microseconds(1);
    auto micros = std::chrono::duration_cast<std::chrono::microseconds>(now - last).count();
    std::cout << 1 << ' ' << (last == Clock::time_point{} ? 0 : micros);
    emit(raw);
    emit(output);
    std::cout << ' ' << int(raw.hat) << ' ' << raw.triggers[0] << ' ' << raw.triggers[1];
    if (sensors || (raw.buttons | output.buttons) >> 16)
      std::cout << sessionText::extendedButtons << (raw.buttons >> 16) << ' ' << (output.buttons >> 16);
    if (sensors) {
      for (auto value : sensors->milliDegrees)
        std::cout << ' ' << value;
      for (auto value : sensors->milliGravity)
        std::cout << ' ' << value;
      std::cout << ' ' << sensors->touch[0] << ' ' << sensors->touch[1] << ' ' << sensors->battery;
    }
    if (sensors && sensors->secondTouch[0] >= 0)
      std::cout << ' ' << sensors->secondTouch[0] << ' ' << sensors->secondTouch[1];
    std::cout << std::endl;
    last = now;
  }
};
