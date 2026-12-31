#pragma once
#include "../../shared/const/environment.hpp"
#include "dto/live_paths.hpp"
#include <array>
#include <chrono>
#include <cstdlib>
#include <fcntl.h>
#include <memory>
#include <string>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>

namespace live {
struct File {
  int fd;

  explicit File(int descriptor) noexcept : fd(descriptor) {}

  File(const File &) = delete;

  File &operator=(const File &) = delete;

  ~File() {
    if (fd >= 0)
      close(fd);
  }

  bool valid(mode_t kind) const {
    struct stat s{};
    return fd >= 0 && fstat(fd, &s) == 0 && (s.st_mode & S_IFMT) == kind && s.st_uid == getuid() &&
           (kind == S_IFDIR ? (s.st_mode & 077) == 0 : s.st_nlink == 1 && !(s.st_mode & 022));
  }
};

template <class State> class Reader {
  std::shared_ptr<const State> current;
  std::jthread worker;

  void poll(std::stop_token stop, const std::string &name) noexcept {
    const File dir{open(name.c_str(), O_DIRECTORY | O_RDONLY | O_NOFOLLOW | O_CLOEXEC)};
    if (!dir.valid(S_IFDIR))
      return;
    std::array<char, contract::bufferSize> bytes{};
    std::string previous;
    while (!stop.stop_requested()) {
      std::this_thread::sleep_for(contract::interval);
      const File file{openat(dir.fd, contract::settings, O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)};
      if (file.fd < 0 && errno == ENOENT)
        return;
      if (!file.valid(S_IFREG))
        continue;
      auto length = read(file.fd, bytes.data(), bytes.size());
      if (length <= 0 || size_t(length) >= bytes.size())
        continue;
      std::string_view text(bytes.data(), length);
      if (text == previous || !text.ends_with(contract::terminator))
        continue;
      try {
        auto next = State::decode(text.substr(0, text.size() - contract::terminator.size()));
        if (next) {
          previous = text;
          std::atomic_store(&current, std::move(next));
        }
      } catch (...) {
      }
    }
  }

public:
  Reader() {
    const auto token = std::getenv(pulso::env::live);
    if (!token)
      return;
    const auto paths = Paths::fromToken(token);
    if (!paths)
      return;
    worker =
        std::jthread([this, path = paths->directory.string()](std::stop_token stop) { poll(stop, path); });
  }

  auto snapshot() const noexcept { return std::atomic_load(&current); }
};
} // namespace live
