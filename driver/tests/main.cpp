void publicationTests();
void descriptorTests();
void handshakeTests();
void wireTests();
#include <iostream>
void activityTests();
void sharingTests();
void stickTests();
void radialTests();
void triggerTests();
void triggerIsolationTests();
void compensationTests();
void gipTests();
void xboxTests();
void hidTests();
void policyTests();
void usbFilterTests();
void preferenceTests();

int main() {
  publicationTests();
  descriptorTests();
  handshakeTests();
  wireTests();
  activityTests();
  sharingTests();
  stickTests();
  radialTests();
  triggerTests();
  triggerIsolationTests();
  compensationTests();
  gipTests();
  xboxTests();
  hidTests();
  policyTests();
  usbFilterTests();
  preferenceTests();
  std::cout << "GIP, Xbox360, HID and profile checks passed\n";
}
