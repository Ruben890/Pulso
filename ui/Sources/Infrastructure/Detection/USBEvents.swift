import Foundation
import IOKit

private func drainUSB(_ context: UnsafeMutableRawPointer?, _ iterator: io_iterator_t) {
  while true {
    let entry = IOIteratorNext(iterator)
    if entry == 0 { break }
    IOObjectRelease(entry)
  }
  guard let context else { return }
  let events = Unmanaged<USBEvents>.fromOpaque(context).takeUnretainedValue()
  events.changed()
}

final class USBEvents {
  private var port: IONotificationPortRef?
  private var iterators: [io_iterator_t] = []
  private var action: DispatchWorkItem?
  let onChange: () -> Void

  init(onChange: @escaping () -> Void) {
    self.onChange = onChange
    guard let port = IONotificationPortCreate(kIOMainPortDefault) else { return }
    self.port = port
    IONotificationPortSetDispatchQueue(port, .main)
    for kind in [kIOFirstMatchNotification, kIOTerminatedNotification] {
      for service in ["IOUSBHostDevice", "IOHIDDevice"] {
        var iterator: io_iterator_t = 0
        let result = IOServiceAddMatchingNotification(
          port, kind, IOServiceMatching(service), drainUSB,
          Unmanaged.passUnretained(self).toOpaque(), &iterator)
        if result == KERN_SUCCESS {
          iterators.append(iterator)
          drainUSB(nil, iterator)
        }
      }
    }
  }

  func changed() {
    action?.cancel()
    let item = DispatchWorkItem(block: onChange)
    action = item
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: item)
  }

  deinit {
    action?.cancel()
    if let port { IONotificationPortDestroy(port) }
    for item in iterators { IOObjectRelease(item) }
  }
}
