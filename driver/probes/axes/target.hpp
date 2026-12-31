#pragma once
#include "const/axisProbe.hpp"
#include <charconv>
#include <cstdlib>
#include <optional>
#include <string_view>

struct Target {
  int vendor, product;
};

inline std::optional<Target> diagnosticTarget() {
  const auto input = std::getenv(axisProbe::targetVariable);
  if (!input)
    return {};
  std::string_view value(input);
  if (value.size() != 9 || value[4] != ':')
    return {};
  auto parse = [](std::string_view text, int &result) {
    auto end = text.data() + text.size();
    auto [ptr, err] = std::from_chars(text.data(), end, result, 16);
    return err == std::errc{} && ptr == end && result >= 0;
  };
  Target target{};
  if (!parse(value.substr(0, 4), target.vendor) || !parse(value.substr(5), target.product))
    return {};
  return target;
}
