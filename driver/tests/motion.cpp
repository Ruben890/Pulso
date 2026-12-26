#include "domain/motion.hpp"
#include <cassert>

void motionTests() {
  using namespace motion;
  auto sony = normalize({16, -16, 0}, {8192, 0, 0}, Layout::Standard);
  assert(sony.milliDegrees[0] == 1000 && sony.milliDegrees[1] == -1000 && sony.milliGravity[0] == 1000);
  auto pro = normalize({0, 0, 0}, {-32768, 4096, 0}, Layout::Rotated);
  auto right = normalize({0, 0, 0}, {-32768, 4096, 0}, Layout::Right);
  assert(pro.milliGravity[2] == 8000 && pro.milliGravity[0] == -1000 && right.milliGravity[0] == 1000);
}
