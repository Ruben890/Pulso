#pragma once
#include "discovery.hpp"
#include "enum/mode.hpp"
#include "enum/receiver_action.hpp"
#include <stop_token>
void run(Device &, Mode, std::stop_token = {});

void usbPulse(Device &, const std::string &, const haptics::Effect &);

void receiverLab(Device &, unsigned, const std::string &, ReceiverAction);
