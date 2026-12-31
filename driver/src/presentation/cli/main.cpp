#include "../../../shared/const/json/device.hpp"
#include "../../../shared/const/json/diagnostic.hpp"
#include "../../../shared/const/protocol_names.hpp"
#include "arguments.hpp"
#include "benchmark.hpp"
#include "const/errors.hpp"
#include "const/output.hpp"
#include "diagnostics.hpp"
#include "domain/protocol/adapter.hpp"
#include "dto/device_options.hpp"
#include "features/service/service.hpp"
#include "infrastructure/hid/joycon.hpp"
#include "infrastructure/hid/lab.hpp"
#include "infrastructure/hid/paired.hpp"
#include "infrastructure/hid/sony_pulse.hpp"
#include "infrastructure/hid/switch_command.hpp"
#include "infrastructure/profiles/export.hpp"
#include "infrastructure/usb/context.hpp"
#include "infrastructure/usb/session.hpp"
#include "signature.hpp"
#include <algorithm>
#include <initializer_list>
#include <iostream>
#include <map>
int compatibility();
using Args = std::vector<std::string>;

namespace {
using cli::Token;

bool matches(const Args &args, std::initializer_list<Token> pattern) {
  return std::equal(args.begin(), args.end(), pattern.begin(), pattern.end(),
                    [](const auto &arg, Token token) { return cli::parse(arg) == token; });
}

using cli::DeviceOptions;

DeviceOptions deviceOptions(const Args &args) {
  DeviceOptions options;
  for (size_t n = 1; n < args.size(); ++n) {
    switch (cli::parse(args[n])) {
    case Token::FlagBluetooth:
      options.bluetooth = true;
      break;
    case Token::FlagAll:
      options.all = true;
      break;
    case Token::FlagIdentified:
      options.identified = true;
      break;
    case Token::FlagJson:
      options.json = true;
      break;
    default:
      throw std::runtime_error(pulso::cliErrors::unknownFlag);
    }
  }
  return options;
}

int bluetoothCommand(const Args &args) {
  static const std::map<Token, hid::Capture> captures{{Token::Lab, hid::Capture::Lab},
                                                      {Token::Center, hid::Capture::Center},
                                                      {Token::Circle, hid::Capture::Circle}};

  using Command = nintendo::Command;
  static const std::map<Token, std::pair<Command, uint8_t>> switchCommands{
      {Token::SwitchFull, {Command::Full, 0x30}},    {Token::SwitchSimple, {Command::Full, 0x3f}},
      {Token::MotionOn, {Command::Motion, 1}},       {Token::MotionOff, {Command::Motion, 0}},
      {Token::Player1, {Command::Lights, 1}},        {Token::Player2, {Command::Lights, 3}},
      {Token::Player3, {Command::Lights, 7}},        {Token::Player4, {Command::Lights, 15}},
      {Token::VibrationOn, {Command::Vibration, 1}}, {Token::VibrationOff, {Command::Vibration, 0}}};
  Native inventory;
  for (const auto &pad : inventory.pads) {
    auto identifier = json_object_object_get(pad.info.get(), jsonFields::device::registryID);
    if (pad.bluetooth && !pad.published && identifier && args[2] == json_object_get_string(identifier)) {
      const auto operation = cli::parse(args[1]);
      if (operation == Token::Pulse) {
        std::optional<haptics::Effect> effect;
        if (args.size() == 9) {
          std::array<std::string_view, 6> values{};
          for (size_t i = 0; i < values.size(); ++i)
            values[i] = args[3 + i];
          effect = haptics::parse(values, {true, true});
          if (!effect)
            throw std::invalid_argument(pulso::cliErrors::invalidEffect);
        }
        testBluetoothPulse(pad, args[2], effect ? &*effect : nullptr);
      } else if (auto op = switchCommands.find(operation); op != switchCommands.end())
        hid::requestSwitch(pad, op->second.first, op->second.second);
      else
        hid::capture(pad, args[2], captures.at(operation));
      return 0;
    }
  }
  throw std::runtime_error(pulso::cliErrors::physicalHidRegistryIdNotFound);
}

int execute(const Args &args) {
  if (matches(args, {Token::Paired, Token::FlagJson}) ||
      matches(args, {Token::Paired, Token::FlagJson, Token::FlagAll})) {
    std::cout << dump(bluetooth::systemInventory(args.size() == 3)) << std::endl;
    return 0;
  }
  if (matches(args, {Token::Permissions})) {
    std::cout << dump(diagnostics::permissions()) << std::endl;
    return 0;
  }
  if (matches(args, {Token::Signing, Token::Status})) {
    std::cout << dump(diagnostics::signature()) << std::endl;
    return 0;
  }
  if (matches(args, {Token::Benchmark})) {
    std::cout << dump(diagnostics::benchmark()) << std::endl;
    return 0;
  }
  if (matches(args, {Token::Protocols})) {
    for (const auto &entry : protocolNames::protocols)
      std::cout << entry.name << '\n';
    return 0;
  }
  if (matches(args, {Token::Native, Token::Status}) || matches(args, {Token::Virtual, Token::Status})) {
    Native().status(cli::parse(args.front()) == Token::Virtual);
    return 0;
  }
  if ((args.size() == 3 || args.size() == 4) && cli::parse(args[0]) == Token::JoyconLab) {
    using Source = nintendo::Source;
    static const std::map<Token, Source> choices{
        {Token::Left, Source::Left}, {Token::Right, Source::Right}, {Token::Rigid, Source::Rigid}};
    auto choice = choices.find(args.size() == 4 ? cli::parse(args[3]) : Token::Right);
    if (choice == choices.end())
      throw std::invalid_argument(pulso::cliErrors::invalidMotionSource);
    hid::joyConLab(args[1], args[2], choice->second);
    return 0;
  }
  if ((args.size() == 3 || (args.size() == 9 && cli::parse(args[1]) == Token::Pulse)) &&
      cli::parse(args[0]) == Token::Bluetooth) {
    return bluetoothCommand(args);
  }
  if ((args.size() == 3 || args.size() == 9) && cli::parse(args[0]) == Token::Native &&
      cli::parse(args[1]) == Token::SonyPulse) {
    std::optional<haptics::Effect> effect;
    if (args.size() == 9) {
      std::array<std::string_view, 6> fields{};
      for (size_t i = 0; i < 6; ++i)
        fields[i] = args[i + 3];
      effect = haptics::parse(fields, {true, false});
      if (!effect)
        throw std::invalid_argument(pulso::cliErrors::invalidSonyEffect);
    }
    Native inventory;
    for (const auto &pad : inventory.pads) {
      auto id = json_object_object_get(pad.info.get(), jsonFields::device::registryID);
      if (id && args[2] == json_object_get_string(id)) {
        hid::sonyPulse(pad, args[2], effect ? &*effect : nullptr);
        if (!effect)
          std::cout << 1;
        return 0;
      }
    }
    throw std::runtime_error(pulso::cliErrors::physicalHidRegistryIdNotFound);
  }
  if (args.size() == 3 && cli::parse(args[0]) == Token::Native &&
      (cli::parse(args[1]) == Token::Test || cli::parse(args[1]) == Token::Monitor ||
       cli::parse(args[1]) == Token::Lab)) {
    Native inventory;
    for (auto &pad : inventory.pads) {
      auto identifier = json_object_object_get(pad.info.get(), jsonFields::device::registryID);
      if (!pad.published && identifier && args[2] == json_object_get_string(identifier)) {
        if (cli::parse(args[1]) == Token::Lab)
          hid::capture(pad, args[2], hid::Capture::Lab);
        else
          observe(pad.handle, cli::parse(args[1]) == Token::Test, pad.vid, pad.pid, pad.bluetooth);
        return 0;
      }
    }
    throw std::runtime_error(pulso::cliErrors::physicalHidRegistryIdNotFound);
  }
  if (matches(args, {Token::Compatibility}))
    return compatibility();
  if (matches(args, {Token::Profiles}) || matches(args, {Token::Profiles, Token::Reload}) ||
      matches(args, {Token::Profiles, Token::Validate})) {
    std::cout << validatedProfileCatalog() << std::endl;
    return 0;
  }
  UsbContext usb;
  Profiles profiles;
  if (matches(args, {Token::Transport}) || matches(args, {Token::Protocol})) {
    auto result = diagnostics::summary(profiles, Inventory(profiles));
    auto rows = json_object_object_get(result.get(), jsonFields::diagnostic::observedInterfaces);
    for (size_t n = 0; n < json_object_array_length(rows); ++n)
      json_object_object_del(json_object_array_get_idx(rows, n), cli::parse(args.front()) == Token::Transport
                                                                     ? jsonFields::device::protocol
                                                                     : jsonFields::device::transport);
    std::cout << dump(result) << std::endl;
    return 0;
  }
  if (matches(args, {Token::Doctor}) || matches(args, {Token::ExportDiagnostics})) {
    std::cout << dump(diagnostics::summary(profiles, Inventory(profiles))) << std::endl;
    return 0;
  }
  if (matches(args, {Token::Serve})) {
    serve();
    return 0;
  }
  Inventory inv(profiles);
  if (!args.empty() && cli::parse(args[0]) == Token::Devices) {
    const auto [all, json, identified, bluetooth] = deviceOptions(args);
    auto list = array();
    for (auto &v : inv.devices) {
      auto &d = v.d;
      auto &i = d.identity;
      if (!all && d.protocol == Protocol::Unknown)
        continue;
      if (identified && (d.approved || d.state == ControllerConnectionState::Managed))
        put(v.info, jsonFields::device::serial, i.serial);
      if (identified && v.native && d.state == ControllerConnectionState::Native) {
        for (const auto &pad : inv.native.pads)
          if (pad.handle == v.native && !pad.serial.empty() && pad.serial.size() <= 100)
            put(v.info, jsonFields::device::transportSerial, pad.serial);
      }
      if (json)
        append(list, v.info);
      else
        std::cout << i.id << " " << i.manufacturer << " " << i.product << " "
                  << protocolNames::encode(d.protocol) << " "
                  << json_object_get_string(json_object_object_get(v.info.get(), jsonFields::device::status))
                  << '\n';
    }
    if (bluetooth) {
      if (!json || !identified)
        throw std::runtime_error(pulso::cliErrors::bluetoothInventoryRequiresJsonIdentified);
      inv.native.appendBluetooth(list);
    }
    if (json)
      std::cout << dump(list) << std::endl;
    if (inv.devices.empty())
      std::cerr << cliText::noDevices;
    return 0;
  }
  if (args.size() >= 3 && cli::parse(args[args.size() - 2]) == Token::FlagDevice) {
    auto &v = inv.find(args.back());
    auto &d = v.d;
    auto &i = d.identity;
    const auto command = cli::parse(args.front());
    static const std::map<Token, ReceiverAction> receiverActions{
        {Token::ReceiverLab, ReceiverAction::Observe},
        {Token::ReceiverLed, ReceiverAction::Identify},
        {Token::ReceiverPulse, ReceiverAction::Pulse}};
    if (auto action = receiverActions.find(command); action != receiverActions.end() && args.size() == 5 &&
                                                     args[1].size() == 1 && args[1][0] >= '1' &&
                                                     args[1][0] <= '4') {
      receiverLab(v, unsigned(args[1][0] - '1'), args[2], action->second);
      return 0;
    }
    if (args.size() == 4 && command == Token::Profiles && cli::parse(args[1]) == Token::Generate) {
      auto j = object();
      put(j, jsonFields::device::vid, i.vid);
      put(j, jsonFields::device::pid, i.pid);
      put(j, jsonFields::device::protocol, protocolNames::encode(d.protocol));
      json_object_object_add(j.get(), jsonFields::device::enabled, json_object_new_boolean(false));
      std::cout << dump(j) << std::endl;
      return 0;
    }
    if (command == Token::UsbPulse && args.size() == 10) {
      std::array<std::string_view, 6> values{};
      for (size_t n = 0; n < values.size(); ++n)
        values[n] = args[n + 2];
      auto effect = haptics::parse(values, {true, true});
      if (!effect)
        throw std::invalid_argument(pulso::cliErrors::invalidEffect);
      usbPulse(v, args[1], *effect);
      return 0;
    }
    if (args.size() != 3)
      throw std::runtime_error(pulso::cliErrors::invalidArguments);
    if (command == Token::Inspect || command == Token::Diagnose || command == Token::Descriptors ||
        command == Token::Capabilities) {
      if (command == Token::Inspect)
        put(v.info, jsonFields::device::serial, i.serial);
      if (auto a = probe(d.port); a && d.approved) {
        auto c = a->capabilities();
        auto j = object();
        put(j, jsonFields::device::buttons, c.buttons);
        put(j, jsonFields::device::axes, c.axes);
        put(j, jsonFields::device::triggers, c.triggers);
        put(j, jsonFields::device::sticks, c.sticks);
        put(j, jsonFields::device::hat, c.hat);
        put(v.info, jsonFields::device::pendingValidation, j);
      }
      std::cout << dump(v.info) << std::endl;
      return 0;
    }
    static const std::map<Token, Mode> modes{
        {Token::Share, Mode::Share},   {Token::Lab, Mode::Lab},         {Token::Circle, Mode::Circle},
        {Token::Center, Mode::Center}, {Token::Monitor, Mode::Monitor}, {Token::Initialize, Mode::Initialize},
        {Token::Test, Mode::Test},     {Token::Serve, Mode::Serve},     {Token::Capture, Mode::Capture}};
    if (modes.contains(command)) {
      run(v, modes.at(command));
      return 0;
    }
  }
  throw std::runtime_error(cliText::usage);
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
