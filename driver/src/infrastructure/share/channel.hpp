#pragma once
#include "wire.hpp"
#include <cstdint>
#include <cstdio>
#include <fcntl.h>
#include <libproc.h>
#include <string_view>
#include <sys/socket.h>
#include <sys/stat.h>
#include <sys/un.h>
#include <unistd.h>

namespace share {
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
  snprintf(addr.sun_path, sizeof(addr.sun_path), "%s/v3-%llu", dir, (unsigned long long)session);
  return addr;
}

inline pid_t peer(int fd) {
  pid_t pid = 0;
  socklen_t length = sizeof(pid);
  return getsockopt(fd, SOL_LOCAL, LOCAL_PEERPID, &pid, &length) == 0 ? pid : 0;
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

inline bool serverProcess(int fd) {
  auto pid = peer(fd);
  if (pid == getpid())
    return true;
  char path[PROC_PIDPATHINFO_MAXSIZE]{};
  return pid > 0 && proc_pidpath(pid, path, sizeof(path)) > 0 &&
         (std::string_view(path).ends_with("/controllerctl") ||
          std::string_view(path).ends_with("/controller-adapter"));
}

inline int join(uint64_t session, Access *granted = nullptr) {
  auto addr = address(session);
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

} // namespace share
