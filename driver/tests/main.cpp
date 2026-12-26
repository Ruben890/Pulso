#include <cstdint>
#include <iostream>
#include <string>
void switchCommandTests();

void switchTests();
void sonyTests();
void usbInputTests();

void usbEventTests();
void selectorTests();

void hidStateTests();
void hapticTests();
void motionTests();

void bluetoothTests();
void pairedTests();
void peerTests();
int probePeer(uint64_t, bool);
void slowClientTests();
void permissionTests();
void publicationTests();
void publisherLifecycleTests();
void descriptorTests();
void handshakeTests();
void wireTests();
void extendedInputTests();
void activityTests();
void sharingTests();
void stickTests();
void radialTests();
void triggerTests();
void triggerIsolationTests();
void compensationTests();
void gipTests();
void receiverTests();
void xboxTests();
void hidTests();
void policyTests();
void usbFilterTests();
void preferenceTests();

int main(int argc, char **argv) {
  if (argc == 3)
    return probePeer(std::stoull(argv[2]), std::string_view(argv[1]) == "grant");
  switchCommandTests();
  switchTests();
  sonyTests();
  usbInputTests();
  usbEventTests();
  selectorTests();
  hidStateTests();
  hapticTests();
  motionTests();
  bluetoothTests();
  pairedTests();
  peerTests();
  slowClientTests();
  permissionTests();
  publicationTests();
  publisherLifecycleTests();
  descriptorTests();
  handshakeTests();
  wireTests();
  extendedInputTests();
  activityTests();
  sharingTests();
  stickTests();
  radialTests();
  triggerTests();
  triggerIsolationTests();
  compensationTests();
  gipTests();
  receiverTests();
  xboxTests();
  hidTests();
  policyTests();
  usbFilterTests();
  preferenceTests();
  std::cout << "GIP, Xbox360, HID and profile checks passed\n";
}
