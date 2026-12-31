#include <cstdint>
#include <iostream>
#include <string>
void switchCommandTests();

void switchTests();
void sonyTests();
void sonyOutputTests();
void usbInputTests();

void usbEventTests();
void usbOutputTests();
void selectorTests();

void hidStateTests();
void hapticTests();
void motionTests();
void inertialTests();
void dsuTests();

void bluetoothTests();
void advertisedModelTests();
void bluetoothTransportTests();
void pairedTests();
void peerTests();
void revocationTests();
int activeWriter(uint64_t);
int probePeer(uint64_t, bool);
void slowClientTests();
void permissionTests();
void publicationTests();
void publisherLifecycleTests();
void descriptorTests();
void hidItemTests();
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
void portPreferenceTests();
void preferencePathTests();
void catalogLocationTests();
void profileCatalogTests();

int main(int argc, char **argv) {
  if (argc == 3 && std::string_view(argv[1]) == "active-writer")
    return activeWriter(std::stoull(argv[2]));
  if (argc == 3)
    return probePeer(std::stoull(argv[2]), std::string_view(argv[1]) == "grant");
  switchCommandTests();
  switchTests();
  sonyTests();
  sonyOutputTests();
  usbInputTests();
  usbEventTests();
  usbOutputTests();
  selectorTests();
  hidStateTests();
  hapticTests();
  motionTests();
  inertialTests();
  dsuTests();
  bluetoothTests();
  advertisedModelTests();
  bluetoothTransportTests();
  pairedTests();
  peerTests();
  revocationTests();
  slowClientTests();
  permissionTests();
  publicationTests();
  publisherLifecycleTests();
  descriptorTests();
  hidItemTests();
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
  portPreferenceTests();
  preferencePathTests();
  catalogLocationTests();
  profileCatalogTests();
  std::cout << "GIP, Xbox360, HID and profile checks passed\n";
}
