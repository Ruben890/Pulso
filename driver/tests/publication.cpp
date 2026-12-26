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
  hid::OutputRouter router;
  auto now = std::chrono::steady_clock::now();
  Bytes command{2, 10, 20, 5};
  assert(!router.submit(1, command, now) && !router.submit(2, Bytes{2, 101, 1, 5}, now));
  assert(!router.submit(2, Bytes{2, 1, 1, 0}, now) && !router.submit(2, Bytes{2}, now));
  assert(router.submit(2, command, now) && !router.submit(2, command, now));
  assert(router.take()->right == 20 && !router.take());
  const Bytes stop{2, 0, 0, 0};
  assert(router.submit(2, stop, now) && !router.submit(2, stop, now));
  assert(router.take()->right == 0);
  router.close();
  assert(!router.submit(2, command, now + std::chrono::seconds(1)));
  ControllerDescriptor d;
  d.approved = true;
  assert(selectHidRoute(d, VirtualProfile::Automatic, false) == HidRoute::Permission);
  assert(selectHidRoute(d, VirtualProfile::GenericHID, true) == HidRoute::Generic);
  assert(selectHidRoute(d, VirtualProfile::AppleGameControllerCompatible, true) == HidRoute::Unavailable);
  assert(selectHidRoute(d, VirtualProfile::MonitorOnly, false) == HidRoute::Monitor);
  assert(selectHidRoute(d, VirtualProfile::NativePassthrough, true) == HidRoute::Unavailable);
  assert(selectHidRoute(d, VirtualProfile::CompatibilityAdapter, false) == HidRoute::Adapter);
  d.state = ControllerConnectionState::Native;
  assert(selectHidRoute(d, VirtualProfile::GenericHID, true) == HidRoute::Physical);
  assert(selectHidRoute(d, VirtualProfile::Automatic, true) == HidRoute::Physical);
  d.state = ControllerConnectionState::Managed;
  assert(selectHidRoute(d, VirtualProfile::Automatic, true) == HidRoute::Existing);
}
