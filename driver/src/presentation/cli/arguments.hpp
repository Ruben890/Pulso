#pragma once
#include "const/tokens.hpp"

namespace cli {
constexpr Token parse(std::string_view argument) {
  for (const auto &entry : tokens)
    if (entry.name == argument)
      return entry.token;
  return Token::Unknown;
}
} // namespace cli
