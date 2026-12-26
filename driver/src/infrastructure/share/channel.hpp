#pragma once
#include "domain/model.hpp"
#include <cstdint>
#include <cstdio>
#include <fcntl.h>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>

namespace share {
struct Frame {
  uint32_t length{};
  uint32_t hasState{};
  ControllerState output{};
  std::array<uint8_t, 1024> data{};
};

inline sockaddr_un address(uint64_t session) {
  sockaddr_un addr{};
  addr.sun_family = AF_UNIX;
  addr.sun_len = sizeof(addr);
  char dir[48];
  snprintf(dir, sizeof(dir), "/tmp/pulso-%u", getuid());
  mkdir(dir, 0700);
  struct stat st{};
  if (lstat(dir, &st) || !S_ISDIR(st.st_mode) || st.st_uid != getuid() || (st.st_mode & 077))
    return addr;
  snprintf(addr.sun_path, sizeof(addr.sun_path), "%s/v2-%llu", dir, (unsigned long long)session);
  return addr;
}

inline bool prepare(int fd) {
  uid_t uid;
  gid_t gid;
  int on = 1;
  return !getpeereid(fd, &uid, &gid) && uid == getuid() &&
         !setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &on, sizeof(on)) && fcntl(fd, F_SETFD, FD_CLOEXEC) == 0;
}

inline int join(uint64_t session) {
  auto addr = address(session);
  if (!addr.sun_path[0])
    return -1;
  int fd = socket(AF_UNIX, SOCK_STREAM, 0);
  if (fd < 0)
    return -1;
  if (!connect(fd, reinterpret_cast<sockaddr *>(&addr), sizeof(addr)) && prepare(fd))
    return fd;
  close(fd);
  return -1;
}

inline bool receive(int fd, Frame &f) {
  return recv(fd, &f, sizeof(f), MSG_WAITALL) == sizeof(f) && f.length > 0 && f.length <= f.data.size();
}
} // namespace share
