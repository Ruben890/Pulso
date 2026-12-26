#pragma once
#include <poll.h>
#include <stdexcept>
#include <string>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

namespace haptics {
class Session {
  int fd = -1;

public:
  explicit Session(const std::string &registry) {
    if (registry.empty() || registry.size() > 20 ||
        registry.find_first_not_of("0123456789") != std::string::npos || registry.front() == '0')
      throw std::invalid_argument("Invalid registry");
    std::string path = "/tmp/pulso-haptic-" + std::to_string(getuid()) + "-" + registry;
    fd = open(path.c_str(), O_CREAT | O_NOFOLLOW | O_CLOEXEC | O_RDWR | O_NONBLOCK, 0600);
    struct stat info{};
    if (fd < 0 || fstat(fd, &info) || !S_ISREG(info.st_mode) || info.st_uid != getuid() ||
        info.st_nlink != 1 || flock(fd, LOCK_EX | LOCK_NB)) {
      if (fd >= 0)
        close(fd);
      throw std::runtime_error("Haptic session unavailable");
    }
  }

  Session(const Session &) = delete;
  Session &operator=(const Session &) = delete;

  ~Session() { close(fd); }

  static bool wait(unsigned ms) {
    pollfd input{STDIN_FILENO, POLLIN, 0};
    return poll(&input, 1, int(ms)) == 0;
  }
};
} // namespace haptics
