#pragma once
#include "domain/model.hpp"
#include <algorithm>
#include <cerrno>
#include <chrono>
#include <poll.h>
#include <span>
#include <sys/socket.h>

namespace share {
enum class Message : uint8_t { Hello = 1, Raw, Input, Output, Input64 };
enum class Access : uint8_t { Read = 1, Rumble = 3 };

constexpr uint32_t nextRequest(uint32_t previous) noexcept {
  return previous == UINT32_MAX ? 1 : previous + 1;
}

struct Frame {
  uint32_t length{};
  uint32_t hasState{};
  ControllerState output{};
  std::array<uint8_t, 1024> data{};
};

struct Packet {
  static constexpr size_t header = 12, stateSize = 15, extendedSize = stateSize + 6;
  std::array<uint8_t, header + extendedSize + 1024> bytes{};
  size_t size = header;

  void word(size_t pos, uint16_t value) {
    bytes[pos] = value;
    bytes[pos + 1] = value >> 8;
  }

  uint16_t word(size_t pos) const { return bytes[pos] | (bytes[pos + 1] << 8); }

  void encode(const Frame &frame, Message type, uint32_t id) {
    if (!frame.length || frame.length > frame.data.size()) {
      size = 0;
      return;
    }
    auto &b = bytes;
    b[0] = 'P';
    b[1] = 'L';
    b[2] = 'S';
    b[3] = 'O';
    b[4] = 3;
    b[5] = uint8_t(type);
    size_t pos = header;
    if (type == Message::Input || type == Message::Input64) {
      const auto &s = frame.output;
      const unsigned width = type == Message::Input64 ? 64 : 16;
      for (unsigned shift = 0; shift < width; shift += 16) {
        word(pos, uint16_t(s.buttons >> shift));
        pos += 2;
      }
      b[pos++] = s.hat;
      for (auto v : s.axes) {
        word(pos, v);
        pos += 2;
      }
      for (auto v : s.triggers) {
        word(pos, v);
        pos += 2;
      }
    }
    std::copy_n(frame.data.begin(), frame.length, b.begin() + pos);
    size = pos + frame.length;
    word(6, size - header);
    word(8, id);
    word(10, id >> 16);
  }

  Message type() const { return Message(bytes[5]); }

  uint32_t id() const { return word(8) | (uint32_t(word(10)) << 16); }

  bool parseHeader() const {
    auto n = word(6);

    if (bytes[0] != 'P' || bytes[1] != 'L' || bytes[2] != 'S' || bytes[3] != 'O' || bytes[4] != 3 || !n ||
        header + n > bytes.size())
      return false;
    switch (type()) {
    case Message::Hello:
      return n == 1 && id() == 0;
    case Message::Raw:
      return n <= 1024;
    case Message::Input:
      return n > stateSize && n <= stateSize + 1024;
    case Message::Input64:
      return n > extendedSize && n <= extendedSize + 1024;
    case Message::Output:
      return n <= 64 && id() != 0;
    }
    return false;
  }

  bool decode(Frame &f) const {
    if (size <= header || size > bytes.size() || size != header + word(6) || !parseHeader() ||
        (type() != Message::Input && type() != Message::Input64 && type() != Message::Raw))
      return false;
    size_t pos = header;
    ControllerState s;
    if (type() != Message::Raw) {
      const unsigned width = type() == Message::Input64 ? 64 : 16;
      for (unsigned shift = 0; shift < width; shift += 16) {
        s.buttons |= uint64_t(word(pos)) << shift;
        pos += 2;
      }
      s.hat = bytes[pos++];
      if (s.hat > 8)
        return false;
      for (auto &v : s.axes) {
        v = int16_t(word(pos));
        pos += 2;
      }
      for (auto &v : s.triggers) {
        v = word(pos);
        pos += 2;
        if (v > 1023)
          return false;
      }
    }
    f.hasState = type() != Message::Raw;
    f.output = s;
    f.length = size - pos;
    std::copy_n(bytes.begin() + pos, f.length, f.data.begin());
    return true;
  }

  bool sendTo(int fd) const {
    if (!size || size > bytes.size())
      return false;
    size_t offset = 0;
    while (offset < size) {
      auto n = send(fd, bytes.data() + offset, size - offset, MSG_DONTWAIT);
      if (n < 0 && errno == EINTR)
        continue;
      if (n <= 0) {
        shutdown(fd, SHUT_RDWR);
        return false;
      }
      offset += n;
    }
    return true;
  }
};

struct Reader {
  using Clock = std::chrono::steady_clock;
  Packet packet;
  size_t used = 0, expected = Packet::header;
  Clock::time_point since{};
  enum class Result { Pending, Complete, Closed };

  Result readSome(int fd, int flags = MSG_DONTWAIT) {
    if (!used) {
      expected = Packet::header;
      packet.size = 0;
    }
    auto n = recv(fd, packet.bytes.data() + used, expected - used, flags);
    if (n < 0 && (errno == EAGAIN || errno == EINTR))
      return Result::Pending;
    if (n <= 0)
      return Result::Closed;
    if (!used)
      since = Clock::now();
    used += n;
    if (used == Packet::header) {
      if (!packet.parseHeader())
        return Result::Closed;
      expected += packet.word(6);
    }
    if (used != expected)
      return Result::Pending;
    packet.size = used;
    used = 0;
    return Result::Complete;
  }

  bool expired() const { return used && Clock::now() - since > std::chrono::seconds(1); }

  bool read(int fd, bool handshake = false) {
    auto start = Clock::now();
    for (;;) {
      auto deadline = handshake ? start : since;
      if ((handshake || used) && Clock::now() >= deadline + std::chrono::seconds(1))
        return false;
      auto previous = used;
      auto result = readSome(fd, (!used && !handshake) ? 0 : MSG_DONTWAIT);
      if (result != Result::Pending)
        return result == Result::Complete;
      if (used != previous)
        continue;
      pollfd event{fd, POLLIN, 0};
      int timeout = -1;
      if (used || handshake) {
        auto remaining = deadline + std::chrono::seconds(1) - Clock::now();
        if (remaining <= Clock::duration::zero())
          return false;
        timeout = int(std::chrono::ceil<std::chrono::milliseconds>(remaining).count());
      }
      int r = poll(&event, 1, timeout);
      if (r < 0 && errno == EINTR)
        continue;
      if (r <= 0)
        return false;
    }
  }
};

inline bool receive(int fd, Frame &f) {
  Reader reader;
  if (!reader.read(fd))
    return false;
  return reader.packet.decode(f);
}
} // namespace share
