#pragma once
#include "discovery.hpp"
#include <stop_token>
enum class Mode { Initialize, Monitor, Test, Serve, Capture, Center, Circle, Lab, Share };
void run(Device &, Mode, std::stop_token = {});

void usbPulse(Device &, const std::string &, const haptics::Effect &);

enum class ReceiverAction { Observe, Identify, Pulse };

void receiverLab(Device &, unsigned, const std::string &, ReceiverAction);
