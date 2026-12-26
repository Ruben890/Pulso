#pragma once
#include <stdbool.h>
#include <stdint.h>

typedef struct PulsoImu {
  int gain[3];
  unsigned smoothing;
  uint32_t buttons;
  bool active;
  bool left;
  float previous[3];
  uint64_t timestamp;
} PulsoImu;

#ifdef __cplusplus
extern "C" {
#endif
void pulso_imu_open(PulsoImu *imu, const char *path, const char *profiles);
void pulso_imu_filter(PulsoImu *imu, uint64_t timestamp, uint32_t buttons, const float *input, float *output);
#ifdef __cplusplus
}
#endif
