#pragma once
#include "const/channel.hpp"
#include "enum/input_format.hpp"
#include "peer.hpp"
#include "wire.hpp"
#include <cstdint>
#include <cstdio>
#include <fcntl.h>

#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>

namespace share {

inline sockaddr_un address(uint64_t session, InputFormat format = InputFormat::Legacy) {
  sockaddr_un addr{};
  addr.sun_family = AF_UNIX;
  addr.sun_len = sizeof(addr);
  char dir[48];
  snprintf(dir, sizeof(dir), channel::folder, getuid());
  mkdir(dir, 0700);
  struct stat st{};
  if (lstat(dir, &st) || !S_ISDIR(st.st_mode) || st.st_uid != getuid() || (st.st_mode & 077))
    return addr;
  snprintf(addr.sun_path, sizeof(addr.sun_path), channel::socketPath, dir,
           format == InputFormat::Legacy ? channel::legacy : channel::extended, (unsigned long long)session);
  return addr;
}

inline bool prepare(int fd) {
  uid_t uid;
  gid_t gid;
  int on = 1;
  int flags = fcntl(fd, F_GETFL);
  return flags >= 0 && fcntl(fd, F_SETFL, flags | O_NONBLOCK) == 0 && peer(fd) > 0 &&
         !getpeereid(fd, &uid, &gid) && uid == getuid() &&
         !setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof(on)) && fcntl(fd, F_SETFD, FD_CLOEXEC) == 0;
}

inline bool rumble(std::span<const uint8_t> b) {
  return b.size() == 13 && b[0] == 9 && b[1] == 0 && b[3] == 9 && b[4] == 0 && b[5] <= 15 && b[6] <= 100 &&
         b[7] <= 100 && b[8] <= 100 && b[9] <= 100 && b[12] == 0;
}

// SDL Xbox One requests use a repeating envelope. Forward only finite one-shot effects.
inline bool normalizeRumble(std::span<uint8_t> data) {
  if (data.size() != 13)
    return false;
  if (data[5] == 15 && data[10] == 255 && !data[11] && data[12] == 0xeb)
    data[12] = 0;
  if (!rumble(data))
    return false;
  bool active = data[6] || data[7] || data[8] || data[9];
  if (active && !data[10])
    return false;
  data[10] = active ? std::min<uint8_t>(data[10], 100) : 0;
  data[11] = 0;
  return true;
}

inline int connectFormat(uint64_t session, InputFormat format, Access *granted) {
  auto addr = address(session, format);
  if (!addr.sun_path[0])
    return -1;
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0)
    return -1;
  if (!connect(fd, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)) && prepare(fd) && serverProcess(fd)) {
    Reader reader;
    if (reader.read(fd, true) && reader.packet.type() == Message::Hello) {
      auto access = Access(reader.packet.bytes[Packet::header]);
      if (access == Access::Read || access == Access::Rumble) {
        if (granted)
          *granted = access;
        return fd;
      }
    }
  }
  close(fd);
  return -1;
}

inline int join(uint64_t session, Access *granted = nullptr) {
  int fd = connectFormat(session, InputFormat::Extended, granted);
  return fd >= 0 ? fd : connectFormat(session, InputFormat::Legacy, granted);
}

} // namespace share
