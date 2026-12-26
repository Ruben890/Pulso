#include "nintendo_motion.h"
#include <cassert>

int main() {
  PulsoImu state{};
  const char *profiles = "42,200,-100,50,50,3,0;0,100,100,100,0,0,1;";
  pulso_imu_open(&state, "DevSrvsID:42", profiles);
  assert(state.active && !state.left);
  float input[3] = {1, 2, 3}, out[3]{};
  pulso_imu_filter(&state, 1000000, 1, input, out);
  assert(out[0] == 0);
  pulso_imu_filter(&state, 6000000, 3, input, out);
  assert(out[0] == 2 && out[1] == -2 && out[2] == 1.5f);
  input[0] = 0;
  pulso_imu_filter(&state, 11000000, 3, input, out);
  assert(out[0] == 1);
  pulso_imu_filter(&state, 200000000, 3, input, out);
  assert(out[0] == 0);
  pulso_imu_open(&state, "nintendo_joycons_combined", profiles);
  assert(state.active && state.left);
  pulso_imu_open(&state, "DevSrvsID:43", profiles);
  assert(!state.active);
  pulso_imu_open(&state, "DevSrvsID:42", "42,999,100,100,0,0,0;");
  assert(!state.active);
  pulso_imu_open(&state, "DevSrvsID:42", "42,100,100,100,0,0,0;42,100,100,100,0,0,1;");
  assert(!state.active);
}
