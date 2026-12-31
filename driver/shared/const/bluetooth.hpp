#pragma once
#include "../model/bluetooth.hpp"

namespace wireless::catalog {
inline constexpr AdvertisedController controllers[]{
    {"Xbox Wireless Controller", ControllerModel::Xbox},
    {"Xbox Elite Wireless Controller", ControllerModel::XboxElite},
    {"DualSense Wireless Controller", ControllerModel::DualSense},
    {"DualSense Edge Wireless Controller", ControllerModel::DualSenseEdge},
    {"Nintendo Switch Pro Controller", ControllerModel::SwitchPro},
    {"Joy-Con (L)", ControllerModel::JoyConLeft},
    {"Joy-Con (R)", ControllerModel::JoyConRight},
};

inline constexpr TransportName transports[]{
    {"BluetoothLowEnergy", Link::LowEnergy},
    {"Bluetooth Low Energy", Link::LowEnergy},
    {"Bluetooth LE", Link::LowEnergy},
    {"Bluetooth", Link::ClassicOrUnspecified},
};
} // namespace wireless::catalog
