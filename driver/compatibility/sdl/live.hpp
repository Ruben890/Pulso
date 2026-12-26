#pragma once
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
    std::array<char, 5200> bytes{};
    std::string previous;
    while (!stop.stop_requested()) {
      std::this_thread::sleep_for(std::chrono::milliseconds(250));
      const File file{openat(dir.fd, "settings", O_RDONLY | O_NOFOLLOW | O_NONBLOCK | O_CLOEXEC)};
      if (file.fd < 0 && errno == ENOENT)
        return;
      if (!file.valid(S_IFREG))
        continue;
      auto length = read(file.fd, bytes.data(), bytes.size());
      if (length <= 0 || size_t(length) >= bytes.size())
        continue;
      std::string_view text(bytes.data(), length);
      if (text == previous || !text.ends_with("\nEND"))
        continue;
      try {
        auto next = State::decode(text.substr(0, text.size() - 4));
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
    const auto token = std::getenv("PULSO_LIVE_V1");
    if (!token)
      return;
    std::string_view key(token);
    if (key.size() != 36 || key.find_first_not_of("0123456789ABCDEF-") != key.npos)
      return;
    worker = std::jthread([this, path = "/private/tmp/pulso-live-" + std::string(key)](std::stop_token stop) {
      poll(stop, path);
    });
  }

  auto snapshot() const noexcept { return std::atomic_load(&current); }
};
} // namespace live
