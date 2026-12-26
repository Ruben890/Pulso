#pragma once
#include <stdint.h>

typedef struct PulsoMotionState {
  uint64_t timestamp;
  unsigned chord;
  unsigned flags;
  unsigned side;
  uint8_t latch;
  float previous[2];
} PulsoMotionState;
