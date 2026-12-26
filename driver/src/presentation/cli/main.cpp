#include "benchmark.hpp"
#include "diagnostics.hpp"
#include "domain/protocol/adapter.hpp"
#include "features/service/service.hpp"
#include "infrastructure/hid/joycon.hpp"
#include "infrastructure/hid/lab.hpp"
#include "infrastructure/hid/paired.hpp"
#include "infrastructure/hid/sony_pulse.hpp"
#include "infrastructure/hid/switch_command.hpp"
#include "infrastructure/usb/context.hpp"
#include "infrastructure/usb/session.hpp"
#include "signature.hpp"
#include <iostream>
#include <map>
int compatibility();
using Args = std::vector<std::string>;

namespace {
int execute(const Args &args) {
  if (args == Args{"paired", "--json"} || args == Args{"paired", "--json", "--all"}) {
    std::cout << dump(bluetooth::systemInventory(args.size() == 3)) << std::endl;
    return 0;
  }
  if (args == Args{"permissions"}) {
    std::cout << dump(diagnostics::permissions()) << std::endl;
    return 0;
  }
  if (args == Args{"signing", "status"}) {
    std::cout << dump(diagnostics::signature()) << std::endl;
    return 0;
  }
  if (args == Args{"benchmark"}) {
    std::cout << dump(diagnostics::benchmark()) << std::endl;
    return 0;
  }
  if (args == Args{"protocols"}) {
    for (auto name : names)
      std::cout << name << "\n";
    return 0;
  }
  if (args == Args{"native", "status"} || args == Args{"virtual", "status"}) {
    Native().status(args.front() == "virtual");
    return 0;
  }
  if ((args.size() == 3 || args.size() == 4) && args[0] == "joycon-lab") {
    using Source = nintendo::Source;
    static const std::map<std::string, Source> choices{
        {"left", Source::Left}, {"right", Source::Right}, {"rigid", Source::Rigid}};
    auto choice = choices.find(args.size() == 4 ? args[3] : "right");
    if (choice == choices.end())
      throw std::invalid_argument("Invalid motion source");
    hid::joyConLab(args[1], args[2], choice->second);
    return 0;
  }
  if ((args.size() == 3 || (args.size() == 9 && args[1] == "pulse")) && args[0] == "bluetooth") {
    static const std::map<std::string, hid::Capture> captures{
        {"lab", hid::Capture::Lab}, {"center", hid::Capture::Center}, {"circle", hid::Capture::Circle}};

    using Command = nintendo::Command;
    static const std::map<std::string, std::pair<Command, uint8_t>> switchCommands{
        {"switch-full", {Command::Full, 0x30}},    {"switch-simple", {Command::Full, 0x3f}},
        {"motion-on", {Command::Motion, 1}},       {"motion-off", {Command::Motion, 0}},
        {"player-1", {Command::Lights, 1}},        {"player-2", {Command::Lights, 3}},
        {"player-3", {Command::Lights, 7}},        {"player-4", {Command::Lights, 15}},
        {"vibration-on", {Command::Vibration, 1}}, {"vibration-off", {Command::Vibration, 0}}};
    Native inventory;
    for (const auto &pad : inventory.pads) {
      auto identifier = json_object_object_get(pad.info.get(), "registryID");
      if (pad.bluetooth && !pad.published && identifier && args[2] == json_object_get_string(identifier)) {
        if (args[1] == "pulse") {
          std::optional<haptics::Effect> effect;
          if (args.size() == 9) {
            std::array<std::string_view, 6> values{};
            for (size_t i = 0; i < values.size(); ++i)
              values[i] = args[3 + i];
            effect = haptics::parse(values, {true, true});
            if (!effect)
              throw std::invalid_argument("Invalid effect");
          }
          testBluetoothPulse(pad, args[2], effect ? &*effect : nullptr);
        } else if (auto op = switchCommands.find(args[1]); op != switchCommands.end())
          hid::requestSwitch(pad, op->second.first, op->second.second);
        else
          hid::capture(pad, args[2], captures.at(args[1]));
        return 0;
      }
    }
    throw std::runtime_error("Physical HID registry ID not found");
  }
  if ((args.size() == 3 || args.size() == 9) && args[0] == "native" && args[1] == "sony-pulse") {
    std::optional<haptics::Effect> effect;
    if (args.size() == 9) {
      std::array<std::string_view, 6> fields{};
      for (size_t i = 0; i < 6; ++i)
        fields[i] = args[i + 3];
      effect = haptics::parse(fields, {true, false});
      if (!effect)
        throw std::invalid_argument("Invalid Sony effect");
    }
    Native inventory;
    for (const auto &pad : inventory.pads) {
      auto id = json_object_object_get(pad.info.get(), "registryID");
      if (id && args[2] == json_object_get_string(id)) {
        hid::sonyPulse(pad, args[2], effect ? &*effect : nullptr);
        if (!effect)
          std::cout << 1;
        return 0;
      }
    }
    throw std::runtime_error("Physical HID registry ID not found");
  }
  if (args.size() == 3 && args[0] == "native" &&
      (args[1] == "test" || args[1] == "monitor" || args[1] == "lab")) {
    Native inventory;
    for (auto &pad : inventory.pads) {
      auto identifier = json_object_object_get(pad.info.get(), "registryID");
      if (!pad.published && identifier && args[2] == json_object_get_string(identifier)) {
        if (args[1] == "lab")
          hid::capture(pad, args[2], hid::Capture::Lab);
        else
          observe(pad.handle, args[1] == "test", pad.vid, pad.pid, pad.bluetooth);
        return 0;
      }
    }
    throw std::runtime_error("Physical HID registry ID not found");
  }
  if (args == Args{"compatibility"})
    return compatibility();
  if (args == Args{"profiles"} || args == Args{"profiles", "reload"} ||
      args == Args{"profiles", "validate"}) {
    std::cout << dump(Profiles().all) << std::endl;
    return 0;
  }
  UsbContext usb;
  Profiles profiles;
  if (args == Args{"transport"} || args == Args{"protocol"}) {
    auto result = diagnostics::summary(profiles, Inventory(profiles));
    auto rows = json_object_object_get(result.get(), "observedInterfaces");
    for (size_t n = 0; n < json_object_array_length(rows); ++n)
      json_object_object_del(json_object_array_get_idx(rows, n),
                             args.front() == "transport" ? "protocol" : "transport");
    std::cout << dump(result) << std::endl;
    return 0;
  }
  if (args == Args{"doctor"} || args == Args{"export-diagnostics"}) {
    std::cout << dump(diagnostics::summary(profiles, Inventory(profiles))) << std::endl;
    return 0;
  }
  if (args == Args{"serve"}) {
    serve();
    return 0;
  }
  Inventory inv(profiles);
  if (!args.empty() && args[0] == "devices") {
    bool all = false, json = false, identified = false, bluetooth = false;
    for (size_t n = 1; n < args.size(); n++) {
      if (args[n] == "--bluetooth")
        bluetooth = true;
      else if (args[n] == "--all")
        all = true;
      else if (args[n] == "--identified")
        identified = true;
      else if (args[n] == "--json")
        json = true;
      else
        throw std::runtime_error("Unknown flag");
    }
    auto list = array();
    for (auto &v : inv.devices) {
      auto &d = v.d;
      auto &i = d.identity;
      if (!all && d.protocol == Protocol::Unknown)
        continue;
      if (identified && (d.approved || d.state == ControllerConnectionState::Managed))
        put(v.info, "serial", i.serial);
      if (identified && v.native && d.state == ControllerConnectionState::Native) {
        for (const auto &pad : inv.native.pads)
          if (pad.handle == v.native && !pad.serial.empty() && pad.serial.size() <= 100)
            put(v.info, "transportSerial", pad.serial);
      }
      if (json)
        append(list, v.info);
      else
        std::cout << i.id << " " << i.manufacturer << " " << i.product << " " << names[int(d.protocol)] << " "
                  << json_object_get_string(json_object_object_get(v.info.get(), "status")) << "\n";
    }
    if (bluetooth) {
      if (!json || !identified)
        throw std::runtime_error("Bluetooth inventory requires --json --identified");
      inv.native.appendBluetooth(list);
    }
    if (json)
      std::cout << dump(list) << std::endl;
    if (inv.devices.empty())
      std::cerr << "No USB devices visible. Check sandbox permissions.\n";
    return 0;
  }
  if (args.size() >= 3 && args[args.size() - 2] == "--device") {
    auto &v = inv.find(args.back());
    auto &d = v.d;
    auto &i = d.identity;
    auto cmd = args.front();
    static const std::map<std::string, ReceiverAction> receiverActions{
        {"receiver-lab", ReceiverAction::Observe},
        {"receiver-led", ReceiverAction::Identify},
        {"receiver-pulse", ReceiverAction::Pulse}};
    if (auto action = receiverActions.find(cmd); action != receiverActions.end() && args.size() == 5 &&
                                                 args[1].size() == 1 && args[1][0] >= '1' &&
                                                 args[1][0] <= '4') {
      receiverLab(v, unsigned(args[1][0] - '1'), args[2], action->second);
      return 0;
    }
    if (args.size() == 4 && cmd == "profiles" && args[1] == "generate") {
      auto j = object();
      put(j, "vid", i.vid);
      put(j, "pid", i.pid);
      put(j, "protocol", names[int(d.protocol)]);
      json_object_object_add(j.get(), "enabled", json_object_new_boolean(false));
      std::cout << dump(j) << std::endl;
      return 0;
    }
    if (cmd == "usb-pulse" && args.size() == 10) {
      std::array<std::string_view, 6> values{};
      for (size_t n = 0; n < values.size(); ++n)
        values[n] = args[n + 2];
      auto effect = haptics::parse(values, {true, true});
      if (!effect)
        throw std::invalid_argument("Invalid effect");
      usbPulse(v, args[1], *effect);
      return 0;
    }
    if (args.size() != 3)
      throw std::runtime_error("Invalid arguments");
    if (cmd == "inspect" || cmd == "diagnose" || cmd == "descriptors" || cmd == "capabilities") {
      if (cmd == "inspect")
        put(v.info, "serial", i.serial);
      if (auto a = probe(d.port); a && d.approved) {
        auto c = a->capabilities();
        auto j = object();
        put(j, "buttons", c.buttons);
        put(j, "axes", c.axes);
        put(j, "triggers", c.triggers);
        put(j, "sticks", c.sticks);
        put(j, "hat", c.hat);
        put(v.info, "pendingValidation", j);
      }
      std::cout << dump(v.info) << std::endl;
      return 0;
    }
    static const std::map<std::string, Mode> modes{
        {"share", Mode::Share},   {"lab", Mode::Lab},         {"circle", Mode::Circle},
        {"center", Mode::Center}, {"monitor", Mode::Monitor}, {"initialize", Mode::Initialize},
        {"test", Mode::Test},     {"serve", Mode::Serve},     {"capture", Mode::Capture}};
    if (modes.contains(cmd)) {
      run(v, modes.at(cmd));
      return 0;
    }
  }
  throw std::runtime_error(
      "Usage: controllerctl bluetooth pulse REGISTRY_ID | benchmark | signing status | transport | protocol "
      "| joycon-lab LEFT_ID RIGHT_ID [left|right|rigid] "
      "| doctor | permissions | export-diagnostics | "
      "devices [--all] [--json --identified "
      "--bluetooth] | "
      "inspect|diagnose|capabilities|descriptors|share|lab|monitor|capture|initialize|test|serve --device ID "
      "| "
      "serve | "
      "profiles [validate|reload|generate --device ID] | protocols | native|virtual status | native "
      "test|monitor REGISTRY_ID");
}
} // namespace

int main(int argc, char **argv) {
  try {
    return execute({argv + 1, argv + argc});
  } catch (const std::exception &e) {
    std::cerr << e.what() << std::endl;
    return 1;
  }
}
