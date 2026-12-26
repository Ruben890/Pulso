#include "infrastructure/hid/bridge.hpp"
#include "infrastructure/hid/route.hpp"
#include <cassert>
#include <stdexcept>
#include <type_traits>

void publicationTests() {
  static_assert(!std::is_copy_assignable_v<Publisher>);
  Publisher publisher;
  publisher.stop();
  publisher.stop();
  assert(!publisher.active());
  try {
    publisher.send({});
    assert(false);
  } catch (const std::logic_error &) {
    assert(!publisher.active());
  }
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
