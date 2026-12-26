#include "domain/dsu/protocol.hpp"
#include "domain/protocol/gip_session.hpp"
#include "domain/protocol/hid_descriptor.hpp"
#include "domain/protocol/receiver.hpp"
#include "domain/protocol/sony.hpp"
#include "domain/protocol/switch.hpp"
#include "domain/protocol/switch_command.hpp"
#include "domain/protocol/switch_imu.hpp"
#include "infrastructure/share/wire.hpp"

extern "C" int LLVMFuzzerTestOneInput(const uint8_t *data, size_t size) {
  std::span<const uint8_t> bytes(data, size);
  (void)dsu::parse(bytes);
  (void)nintendo::Calibration::factory(bytes);
  if (auto layout = hid::parse(bytes)) {
    for (auto &field : layout->fields)
      (void)field.read(bytes);
    for (auto &array : layout->arrays)
      (void)array.visit(bytes, [](uint32_t) {});
  }
  for (auto model : {sony::Family::DualSense, sony::Family::DualSenseEdge, sony::Family::DualShock4,
                     sony::Family::DualShock3})
    (void)sony::decode(model, sony::Link::USB, bytes);
  (void)sony::bluetooth(sony::Family::DualSense, bytes);
  (void)sony::bluetooth(sony::Family::DualSenseEdge, bytes);
  (void)sony::bluetooth(sony::Family::DualShock4, bytes);
  (void)nintendo::decode(nintendo::Model::Pro, bytes);
  xboxreceiver::Slot slot;
  (void)slot.consume(std::array<uint8_t, 2>{8, 128});
  (void)slot.consume(bytes);
  nintendo::ResponseWindow ack(nintendo::Command::Motion);
  ack.arm();
  (void)ack.receive(bytes);
  gipusb::Engine engine;
  engine.discover();
  engine.opened();
  engine.start();
  engine.started();
  (void)engine.receive(bytes);
  (void)gip().parse(bytes);
  share::Packet p;
  if (size >= p.header && size <= p.bytes.size()) {
    std::copy(bytes.begin(), bytes.end(), p.bytes.begin());
    share::Frame f;
    p.size = size;
    (void)p.decode(f);
  }
  return 0;
}
