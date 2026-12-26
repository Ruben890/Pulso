#pragma once
#include "json.hpp"
#include <cerrno>
#include <fcntl.h>
#include <filesystem>
#include <sys/stat.h>
#include <unistd.h>

namespace preferences {
class Input {
  int fd;

public:
  explicit Input(const std::filesystem::path &file)
      : fd(open(file.c_str(), O_RDONLY | O_CLOEXEC | O_NOFOLLOW | O_NONBLOCK)) {}

  Input(const Input &) = delete;
  Input &operator=(const Input &) = delete;

  ~Input() {
    if (fd >= 0)
      close(fd);
  }

  Json parse() const {
    struct stat info{};
    if (fd < 0 || fstat(fd, &info) || !S_ISREG(info.st_mode) || info.st_size < 1 || info.st_size > 65536)
      return {};
    std::string bytes(size_t(info.st_size) + 1, '\0');
    size_t used{};
    while (used < bytes.size()) {
      auto n = read(fd, bytes.data() + used, bytes.size() - used);
      if (!n)
        break;
      if (n < 0) {
        if (errno == EINTR)
          continue;
        return {};
      }
      used += size_t(n);
    }
    struct stat after{};
    if (used != size_t(info.st_size) || fstat(fd, &after) || after.st_size != info.st_size ||
        after.st_mtimespec.tv_sec != info.st_mtimespec.tv_sec ||
        after.st_mtimespec.tv_nsec != info.st_mtimespec.tv_nsec)
      return {};
    std::unique_ptr<json_tokener, decltype(&json_tokener_free)> parser(json_tokener_new_ex(16),
                                                                       json_tokener_free);
    if (!parser)
      return {};
    json_tokener_set_flags(parser.get(), JSON_TOKENER_STRICT | JSON_TOKENER_VALIDATE_UTF8);
    auto value = own(json_tokener_parse_ex(parser.get(), bytes.data(), int(used)));
    if (json_tokener_get_error(parser.get()) != json_tokener_success ||
        json_tokener_get_parse_end(parser.get()) != used)
      return {};
    return value;
  }
};
} // namespace preferences
