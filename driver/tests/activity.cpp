#include "infrastructure/share/game_activity.hpp"
#include <cassert>

void activityTests() {
  share::InputActivity input;
  ControllerState state;
  assert(!input.changed(state));
  state.axes[0] = 300;
  state.triggers[0] = 10;
  assert(!input.changed(state));
  state.axes[0] = 2100;
  assert(input.changed(state));
  assert(!input.changed(state));
  state.triggers[1] = 512;
  assert(input.changed(state));
  state.buttons = 1;
  assert(input.changed(state));
  state.hat = 3;
  assert(input.changed(state));
  assert(input.changed({}));
  assert(!input.changed({}));
}
