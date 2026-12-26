import CoreHID
import Foundation

let report = Data([
  5, 1, 9, 5, 161, 1, 5, 9, 25, 1, 41, 8, 21, 0, 37, 1, 117, 1, 149, 8, 129, 2, 192,
])
let configuration = HIDVirtualDevice.Properties(
  descriptor: report, vendorID: 0, productID: 1, product: "Pulso HID diagnostic")
if HIDVirtualDevice(properties: configuration) == nil {
  print("CoreHID declined virtual gamepad creation.")
  exit(1)
}
print("CoreHID created an inactive device. No input sent.")
