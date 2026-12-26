#pragma once
#include <fcntl.h>
#include <filesystem>
#include <libproc.h>
#include <limits.h>
#include <set>
#include <sys/stat.h>
#include <unistd.h>

namespace share {
class ProcessGrant {
  pid_t pid;
  proc_bsdinfo start{};
  bool valid;

  static bool query(pid_t process, proc_bsdinfo &info) {
    return process > 0 && proc_pidinfo(process, PROC_PIDTBSDINFO, 0, &info, sizeof(info)) == sizeof(info) &&
           info.pbi_uid == getuid();
  }

public:
  explicit ProcessGrant(pid_t process) : pid(process), valid(query(process, start)) {}

  bool matches(pid_t candidate) const {
    proc_bsdinfo current{};
    return valid && candidate == pid && query(pid, current) &&
           start.pbi_start_tvsec == current.pbi_start_tvsec &&
           start.pbi_start_tvusec == current.pbi_start_tvusec;
  }
};

class LaunchRegistry {
  int channel = -1;
  std::set<std::filesystem::path> allowed;
  std::string line;

  void drain() {
    char bytes[4096];
    for (int batch = 0; batch < 16; batch++) {
      auto n = read(channel, bytes, sizeof(bytes));
      if (n < 0 && (errno == EAGAIN || errno == EINTR))
        return;
      if (n <= 0) {
        channel = -1;
        allowed.clear();
        return;
      }
      for (ssize_t i = 0; i < n; ++i) {
        if (bytes[i] == '\n') {
          if (line.starts_with('/') && allowed.size() < 64)
            allowed.emplace(line);
          line.clear();
        } else if (line.size() >= PATH_MAX || !bytes[i]) {
          channel = -1;
          allowed.clear();
          return;
        } else
          line += bytes[i];
      }
    }
  }

public:
  explicit LaunchRegistry(int input) {
    struct stat status{};
    if (input < 0 || fstat(input, &status) || !S_ISFIFO(status.st_mode))
      return;
    auto flags = fcntl(input, F_GETFL);
    if (flags >= 0 && fcntl(input, F_SETFL, flags | O_NONBLOCK) == 0)
      channel = input;
  }

  bool permits(const std::filesystem::path &path) {
    if (channel >= 0)
      drain();
    return !path.empty() && allowed.contains(path);
  }
};
} // namespace share
