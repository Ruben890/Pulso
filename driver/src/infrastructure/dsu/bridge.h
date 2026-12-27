#pragma once
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif

typedef struct PulsoInput {
  uint64_t buttons;
  int16_t lx, ly, rx, ry;
  uint8_t hat, lt, rt, physical, bluetooth;
  double gx, gy, gz, ax, ay, az;
} PulsoInput;

typedef struct PulsoProfile {
  uint64_t gate, modifier, trigger;
  uint8_t source, plane, right, quadratic, gesture, triggerLeft, triggerRight, triggerStick;
  double pitch, yaw, roll, deadzone, smoothing, duration, intensity, cycles, cooldown;
  uint8_t absoluteTilt, verticalStart, tiltLimit, horizontalRight, horizontalLeft, invertX, invertY,
      edgeBoost, horizontalAxis, verticalAxis;
} PulsoProfile;

typedef struct PulsoPreview PulsoPreview;
PulsoPreview *pulso_preview_create(void);
void pulso_preview_free(PulsoPreview *preview);
void pulso_preview_gesture(PulsoPreview *preview, PulsoProfile profile);
void pulso_preview_center(PulsoPreview *preview);
PulsoInput pulso_preview_step(PulsoPreview *preview, PulsoProfile profile, PulsoInput input, double seconds);

typedef struct PulsoServer PulsoServer;
PulsoServer *pulso_start(uint16_t port, uint16_t frequency);
void pulso_end(PulsoServer *server);
void pulso_configure(PulsoServer *server, uint8_t slot, PulsoProfile profile);
void pulso_input(PulsoServer *server, uint8_t slot, PulsoInput input);
void pulso_reset(PulsoServer *server, uint8_t slot);
void pulso_center(PulsoServer *server, uint8_t slot);
void pulso_gesture(PulsoServer *server, uint8_t slot);
PulsoInput pulso_monitor(PulsoServer *server, uint8_t slot);
unsigned pulso_clients(PulsoServer *server);
#ifdef __cplusplus
}
#endif
