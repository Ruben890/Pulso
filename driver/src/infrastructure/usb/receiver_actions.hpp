#pragma once
#include "const/errors.hpp"
#include "const/receiver.hpp"
#include "domain/protocol/receiver.hpp"
#include "features/haptics/play.hpp"
#include "session.hpp"
#include <chrono>
#include <iostream>
#include <thread>

namespace receiver {
struct Log {
  unsigned number;

  void connected() const { std::cerr << receiverText::prefix << number << receiverText::connected; }

  void disconnected() const { std::cerr << receiverText::prefix << number << receiverText::disconnected; }

  void battery(const xboxreceiver::Slot &player) const {
    if (player.battery)
      std::cerr << receiverText::prefix << number << receiverText::battery << *player.battery
                << receiverText::percentEnd;
  }

  void rumble(const xboxreceiver::Slot &player) const {
    std::cerr << receiverText::prefix << number << receiverText::rumble << player.rumble << '\n';
  }
};

inline void identifyReceiver(const xboxreceiver::Slot &player, unsigned slot, const auto &send) {
  auto command = player.led(slot);
  if (!command)
    throw std::runtime_error(pulso::usbErrors::ledUnavailable);
  send(*command);
}

inline void pulseReceiver(const xboxreceiver::Slot &player, uint8_t power, auto &session, uint8_t endpoint,
                          const auto &send) {
  auto start = player.motors(haptics::scale(25, power), haptics::scale(20, power));
  auto stop = player.motors(0, 0);
  if (!start || !stop || !power)
    throw std::runtime_error(pulso::usbErrors::receiverRumbleUnavailable);
  auto result = session.output(endpoint, *start, 100);
  if (!result)
    std::this_thread::sleep_for(std::chrono::milliseconds(150));
  send(*stop);
  check(result);
}

template <class Transport, class Send> struct Control {
  ReceiverAction action;
  unsigned slot;
  const Log &log;
  Transport &session;
  uint8_t endpoint;
  const Send &send;

  bool handle(xboxreceiver::Slot::Event event, const xboxreceiver::Slot &player, uint8_t power) const {
    if (event == xboxreceiver::Slot::Event::RequestCapabilities) {
      log.battery(player);
      if (action == ReceiverAction::Identify) {
        identifyReceiver(player, slot, send);
        return true;
      }
      send(xboxreceiver::capabilities);
      return false;
    }
    if (action == ReceiverAction::Pulse) {
      pulseReceiver(player, power, session, endpoint, send);
      return true;
    }
    log.rumble(player);
    return false;
  }
};
} // namespace receiver
