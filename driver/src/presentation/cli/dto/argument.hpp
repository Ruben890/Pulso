#pragma once
#include "../enum/token.hpp"
#include <string_view>

namespace cli {
struct Argument {
  std::string_view name;
  Token token;
};
} // namespace cli
