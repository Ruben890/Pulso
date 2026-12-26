#include "domain/protocol/adapter.hpp"
#include "infrastructure/hid/bridge.hpp"
#include <cassert>
#include <stdexcept>

namespace {
struct Probe final : HidSink {
  static inline unsigned live{};
  static inline bool fail{};
  static inline HidInput last{};
  static inline std::shared_ptr<hid::OutputRouter> output;

  Probe() { ++live; }

  ~Probe() override { --live; }

  void write(HidInput report) override {
    if (fail)
      throw std::runtime_error("write failure");
    last = report;
  }
};

std::unique_ptr<HidSink> openProbe(const ControllerIdentity &, const Bytes &bytes,
                                   std::shared_ptr<hid::OutputRouter> router) {
  assert(!bytes.empty());
  if (router)
    Probe::output = router;
  return std::make_unique<Probe>();
}
} // namespace

void publisherLifecycleTests() {
  Publisher one(openProbe), two(openProbe);
  auto caps = gip().capabilities();
  one.start({}, caps, true);
  two.start({}, caps);
  assert(Probe::live == 2);
  try {
    one.start({}, caps);
    assert(false);
  } catch (const std::logic_error &) {
    assert(Probe::live == 2);
  }
  ControllerState held;
  held.axes[0] = 12000;
  two.send(held);
  assert(Probe::last == encode(held));
  two.stop();
  two.stop();
  assert(Probe::last == encode({}) && Probe::live == 1 && one.active());
  auto wide = caps;
  wide.buttons = 64;
  two.start({}, wide);
  held.buttons = uint64_t{1} << 63;
  two.send(held);
  assert(Probe::last.size() == 22 && Probe::last[8] == 128);
  two.stop();
  assert(Probe::last == encode({}, 64));
  Probe::fail = true;
  try {
    one.send(held);
    assert(false);
  } catch (const std::runtime_error &) {
    assert(!one.active() && !Probe::live);
  }
  assert(!Probe::output->submit(2, Bytes{2, 10, 20, 5}));
  Probe::output.reset();
  one.start({}, caps);
  one.stop();
  assert(!Probe::live);
  Probe::fail = false;
}
