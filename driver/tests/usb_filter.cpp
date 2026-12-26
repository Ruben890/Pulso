#include "../compatibility/usb/udc.h"
#include <array>
#include <cassert>

void usbFilterTests() {
  std::array<unsigned char, 36> packet{0x20, 0, 6, 32, 1, 2, 3, 0, 5, 0, 0, 128, 2, 170, 180, 220, 63, 6};
  const auto original = packet;
  udc_input_filter filter{0x81, 0, 3932, 4915, {}, 0, {}, {}};
  udc_correct(&filter, packet.data(), packet.size());
  assert(packet == original);

  filter.gain = 395;
  udc_correct(&filter, packet.data(), 17);
  assert(packet == original);
  packet[0] = 7;
  udc_correct(&filter, packet.data(), packet.size());
  packet[0] = original[0];
  assert(packet == original);

  udc_correct(&filter, packet.data(), packet.size());
  for (size_t i = 0; i < packet.size(); ++i) {
    if (i >= 14 && i < 18)
      assert(packet[i] == 0);
    else
      assert(packet[i] == original[i]);
  }
  filter.custom = 1;
  filter.gain = 0;
  packet = original;
  packet[10] = 0;
  packet[11] = 64;
  filter.travel[1] = 80;
  udc_correct(&filter, packet.data(), packet.size());
  assert(packet[10] == 0 && packet[11] == 80);
  for (int j = 0; j < 10; j++)
    filter.mapping[j] = (j + 1) % 10;
  for (unsigned j = 0; j < 10; j++) {
    packet = original;
    unsigned bits = 1u << j;
    packet[4] = 3 | ((bits & 15) << 4) | ((bits >> 6) & 12);
    packet[5] = 9 | (bits & 240);
    udc_correct(&filter, packet.data(), packet.size());
    bits = 1u << ((j + 1) % 10);
    assert(packet[4] == (3 | ((bits & 15) << 4) | ((bits >> 6) & 12)));
    assert(packet[5] == (9 | (bits & 240)));
    for (int k = 6; k < 10; k++)
      assert(packet[k] == original[k]);
  }

  packet = original;
  packet[6] = 0;
  packet[7] = 2;
  filter.trigger_curve[1] = 40;
  filter.trigger_curve[2] = 180;
  udc_correct(&filter, packet.data(), packet.size());
  assert(packet[6] == 255 && packet[7] == 3);
  assert(packet[8] == original[8] && packet[9] == original[9]);
}
