#include "infrastructure/hid/route.hpp"
#include <cassert>

void publicationTests() {
  ControllerDescriptor d;
  d.approved = true;
  assert(selectHidRoute(d, VirtualProfile::Automatic, false) == HidRoute::Permission);
  assert(selectHidRoute(d, VirtualProfile::GenericHID, true) == HidRoute::Generic);
  assert(selectHidRoute(d, VirtualProfile::AppleGameControllerCompatible, true) == HidRoute::Unavailable);
  d.state = ControllerConnectionState::Native;
  assert(selectHidRoute(d, VirtualProfile::Automatic, true) == HidRoute::Physical);
  d.state = ControllerConnectionState::Managed;
  assert(selectHidRoute(d, VirtualProfile::Automatic, true) == HidRoute::Existing);
}
