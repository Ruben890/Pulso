#pragma once
#include <cassert>
#include <charconv>
#include <dirent.h>
#include <iostream>
#include <mach/mach.h>
#include <string_view>

namespace simulation {
inline size_t descriptors() {
  auto dir = opendir("/dev/fd");
  assert(dir);
  size_t count{};
  while (auto entry = readdir(dir))
    if (entry->d_name[0] != '.')
      ++count;
  closedir(dir);
  return count - 1;
}

inline size_t resident() {
  mach_task_basic_info_data_t info{};
  mach_msg_type_number_t count = MACH_TASK_BASIC_INFO_COUNT;
  assert(task_info(mach_task_self(), MACH_TASK_BASIC_INFO, reinterpret_cast<task_info_t>(&info), &count) ==
         KERN_SUCCESS);
  return info.resident_size;
}

template <class Cycle> int soak(std::string_view argument, Cycle cycle) {
  unsigned iterations{};
  auto end = argument.data() + argument.size();
  auto result = std::from_chars(argument.data(), end, iterations);
  if (result.ec != std::errc{} || result.ptr != end || !iterations || iterations > 100000)
    return 2;
  cycle();
  const auto initial = descriptors();
  std::cout << "baseline fd " << initial << " resident " << resident() << std::endl;
  for (unsigned i = 1; i <= iterations; ++i) {
    cycle();
    auto count = descriptors();
    std::cout << "cycle " << i << " fd " << count << " resident " << resident() << std::endl;
    if (count != initial)
      return 1;
  }
  return 0;
}
} // namespace simulation
