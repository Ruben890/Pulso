#pragma once
#include "domain/inertial/orientation.hpp"
#include "enum/type.hpp"
#include <algorithm>
#include <bit>
#include <cstdint>
#include <optional>
#include <span>

namespace dsu {
constexpr uint16_t version = 1001;
constexpr size_t capacity = 4;
using Bytes = std::span<const uint8_t>;

inline uint32_t checksum(Bytes bytes) {
  uint32_t value = ~0u;
  for (size_t i = 0; i < bytes.size(); ++i) {
    if (i < 8 || i >= 12)
      value ^= bytes[i];
    for (int bit = 0; bit < 8; ++bit)
      value = (value >> 1) ^ ((value & 1) ? 0xedb88320u : 0);
  }
  return ~value;
}

inline uint32_t read(Bytes bytes, size_t offset, size_t width = 4) {
  if (width > 4 || offset > bytes.size() || width > bytes.size() - offset)
    return 0;
  uint32_t value{};
  for (size_t i = 0; i < width; ++i)
    value |= uint32_t(bytes[offset + i]) << (8 * i);
  return value;
}

using Address = std::array<uint8_t, 6>;

struct Request {
  Type type;
  uint8_t slots{};
  std::optional<Address> address{};
};

inline std::optional<Request> parsePorts(Bytes data, Request request) {
  auto count = read(data, 20);
  if (!count || count > capacity || data.size() != 24 + count)
    return {};
  for (auto slot : data.subspan(24)) {
    if (slot >= capacity)
      return {};
    request.slots |= 1u << slot;
  }
  return request;
}

inline std::optional<Request> parseData(Bytes data, Request request) {
  if (data.size() != 28 || data[20] > 3)
    return {};
  if (data[20] & 1) {
    if (data[21] >= capacity)
      return {};
    request.slots = 1u << data[21];
  } else
    request.slots = 15;
  if (data[20] & 2) {
    Address address{};
    std::copy_n(data.begin() + 22, 6, address.begin());
    request.address = address;
  }
  return request;
}

inline std::optional<Request> parse(Bytes data) {
  if (data.size() < 20 || data.size() > 28 || read(data, 0) != 0x43555344 || read(data, 4, 2) != version ||
      read(data, 6, 2) != data.size() - 16 || read(data, 8) != checksum(data))
    return {};
  Request request{Type(read(data, 16))};
  switch (request.type) {
  case Type::Version:
    if (data.size() != 20)
      return {};
    return request;
  case Type::Ports:
    return parsePorts(data, request);
  case Type::Data:
    return parseData(data, request);
  }
  return {};
}

struct Device {
  Address address{};
  bool connected{}, bluetooth{};
  inertial::Sample motion{};
  std::array<int16_t, 4> axes{};
  uint64_t buttons{};
  uint8_t hat = 8, left{}, right{};
};

struct Packet {
  std::array<uint8_t, 100> bytes{};
  size_t length{};

  void put(size_t offset, uint64_t value, size_t width = 4) {
    if (width > 8 || offset > bytes.size() || width > bytes.size() - offset)
      return;
    for (size_t i = 0; i < width; ++i)
      bytes[offset + i] = uint8_t(value >> (8 * i));
  }

  void finish() {
    put(6, length - 16, 2);
    put(8, checksum({bytes.data(), length}));
  }

  void controls(const Device &device) {
    auto button = [&](int i) { return unsigned((device.buttons >> i) & 1); };
    constexpr std::array<uint8_t, 9> hats{1, 3, 2, 6, 4, 12, 8, 9, 0};
    if (device.hat < hats.size())
      bytes[36] = hats[device.hat] << 4;
    bytes[36] |= button(9) | button(6) << 1 | button(7) << 2 | button(8) << 3;
    bytes[37] = button(3) << 7 | button(1) << 6 | button(0) << 5 | button(2) << 4 | button(5) << 3 |
                button(4) << 2 | (device.right > 0 ? 2 : 0) | (device.left > 0 ? 1 : 0);
    bytes[38] = button(10);
    for (size_t i = 0; i < 4; ++i) {
      bytes[40 + i] = uint8_t((int(device.axes[i]) + 32768) / 256);
      bytes[44 + i] = bytes[36] & (128 >> i) ? 255 : 0;
    }
    for (size_t i = 0; i < 6; ++i)
      bytes[48 + i] = bytes[37] & (128 >> i) ? 255 : 0;
    bytes[54] = device.right;
    bytes[55] = device.left;
  }

  Packet(Type type, uint32_t server, uint8_t slot, const Device &device, uint32_t sequence,
         uint64_t timestamp) {
    put(0, 0x53555344);
    put(4, version, 2);
    put(12, server);
    put(16, uint32_t(type));
    if (type == Type::Version) {
      length = 22;
      put(20, version, 2);
    } else {
      length = 32;
      bytes[20] = slot;
      if (device.connected) {
        bytes[21] = 2;
        bytes[22] = 2;
        bytes[23] = device.bluetooth ? 2 : 1;
        std::copy(device.address.begin(), device.address.end(), bytes.begin() + 24);
      }
      if (type == Type::Data) {
        length = 100;
        bytes[31] = device.connected;
        put(32, sequence);
        controls(device);
        put(68, timestamp, 8);
        for (size_t i = 0; i < 3; ++i) {
          put(76 + 4 * i, std::bit_cast<uint32_t>(float(-device.motion.acceleration[i])));
          put(88 + 4 * i, std::bit_cast<uint32_t>(float(device.motion.gyro[i] * (i == 0 ? 1 : -1))));
        }
      }
    }
    finish();
  }
};
} // namespace dsu
