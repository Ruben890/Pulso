#pragma once
#include "domain/model.hpp"
#include <filesystem>

int axisCompensation(const ControllerIdentity &id, const std::filesystem::path &file);
int localCompensation(const ControllerIdentity &id);
enum class PreferenceRoute { Driver, NativeUSB, Bluetooth };

bool loadPreferences(const ControllerIdentity &, ControllerConfiguration &,
                     PreferenceRoute route = PreferenceRoute::Driver);
