#import "PulsoRadio.h"
#include "domain/bluetooth.hpp"
#import <CoreBluetooth/CoreBluetooth.h>
#import <IOBluetooth/IOBluetooth.h>

static NSString *const hidServiceUUID = @"1812";

@interface PulsoCandidate ()
@property(nonatomic, copy) NSString *identifier;
@property(nonatomic, copy) NSString *name;
@property(nonatomic) BOOL paired;
@property(nonatomic) BOOL connected;
@property(nonatomic) BOOL lowEnergy;
@end
@implementation PulsoCandidate
@end

@interface PulsoRadio () <CBCentralManagerDelegate, IOBluetoothDeviceInquiryDelegate>
@property(nonatomic) PulsoRadioState state;
@end

@implementation PulsoRadio {
  CBCentralManager *_manager;
  IOBluetoothDeviceInquiry *_inquiry;
  NSMutableDictionary<NSString *, PulsoCandidate *> *_rows;
  NSTimer *_timer;
}

- (NSArray<PulsoCandidate *> *)devices {
  return
      [_rows.allValues sortedArrayUsingComparator:^NSComparisonResult(PulsoCandidate *a, PulsoCandidate *b) {
        return [a.name localizedStandardCompare:b.name];
      }]
          ?: @[];
}

- (void)notify {
  if (self.changed)
    self.changed();
}

- (void)start {
  if (_manager)
    return;
  _rows = [NSMutableDictionary dictionary];
  _manager = [[CBCentralManager alloc] initWithDelegate:self
                                                  queue:dispatch_get_main_queue()
                                                options:@{CBCentralManagerOptionShowPowerAlertKey : @NO}];
}

- (void)finish {
  [_timer invalidate];
  _timer = nil;
  _inquiry.delegate = nil;
  [_inquiry stop];
  _inquiry = nil;
  if (_manager.isScanning)
    [_manager stopScan];
}

- (void)stop {
  [self finish];
  _manager.delegate = nil;
  _manager = nil;
  [_rows removeAllObjects];
  self.state = PulsoRadioStateWaiting;
}

- (void)record:(IOBluetoothDevice *)device {
  if (!wireless::controllerClass(device.classOfDevice) || !device.addressString.length ||
      (_rows.count >= 64 && !_rows[device.addressString]))
    return;
  PulsoCandidate *row = [PulsoCandidate new];
  row.identifier = device.addressString;
  row.name = device.name ?: @"";
  row.paired = device.isPaired;
  row.connected = device.isConnected;
  _rows[row.identifier] = row;
}

- (void)paired {
  for (IOBluetoothDevice *device in IOBluetoothDevice.pairedDevices)
    [self record:device];
}

- (void)centralManagerDidUpdateState:(CBCentralManager *)manager {
  if (manager != _manager)
    return;
  [self finish];
  [_rows removeAllObjects];
  switch (manager.state) {
  case CBManagerStatePoweredOn:
    self.state = PulsoRadioStateReady;
    [self search];
    return;
  case CBManagerStatePoweredOff:
    self.state = PulsoRadioStateOff;
    break;
  case CBManagerStateUnauthorized:
    self.state = PulsoRadioStateDenied;
    break;
  case CBManagerStateUnsupported:
    self.state = PulsoRadioStateUnsupported;
    break;
  default:
    self.state = PulsoRadioStateWaiting;
    break;
  }
  [self notify];
}

- (void)search {
  if (_manager.state != CBManagerStatePoweredOn || _timer)
    return;
  [_rows removeAllObjects];
  [self paired];
  self.state = PulsoRadioStateSearching;
  _inquiry = [IOBluetoothDeviceInquiry inquiryWithDelegate:self];
  _inquiry.inquiryLength = 8;
  _inquiry.updateNewDeviceNames = YES;
  if ([_inquiry start] != kIOReturnSuccess)
    _inquiry = nil;
  [_manager scanForPeripheralsWithServices:nil options:@{CBCentralManagerScanOptionAllowDuplicatesKey : @NO}];
  __weak PulsoRadio *weak = self;
  _timer = [NSTimer scheduledTimerWithTimeInterval:10
                                           repeats:NO
                                             block:^(NSTimer *timer) {
                                               PulsoRadio *owner = weak;
                                               if (!owner || owner->_timer != timer)
                                                 return;
                                               if (owner->_manager.state != CBManagerStatePoweredOn) {
                                                 [owner centralManagerDidUpdateState:owner->_manager];
                                                 return;
                                               }
                                               [owner finish];
                                               [owner paired];
                                               owner.state = PulsoRadioStateReady;
                                               [owner notify];
                                             }];
  [self notify];
}

- (void)deviceInquiryDeviceFound:(IOBluetoothDeviceInquiry *)sender device:(IOBluetoothDevice *)device {
  if (sender != _inquiry || _manager.state != CBManagerStatePoweredOn)
    return;
  [self record:device];
  [self notify];
}

- (void)deviceInquiryDeviceNameUpdated:(IOBluetoothDeviceInquiry *)sender
                                device:(IOBluetoothDevice *)device
                      devicesRemaining:(uint32_t)remaining {
  [self deviceInquiryDeviceFound:sender device:device];
}

- (void)centralManager:(CBCentralManager *)manager
    didDiscoverPeripheral:(CBPeripheral *)device
        advertisementData:(NSDictionary<NSString *, id> *)advertisement
                     RSSI:(NSNumber *)rssi {
  if (manager != _manager || manager.state != CBManagerStatePoweredOn ||
      self.state != PulsoRadioStateSearching || (_rows.count >= 64 && !_rows[device.identifier.UUIDString]))
    return;
  NSString *name = advertisement[CBAdvertisementDataLocalNameKey] ?: device.name;
  if (!name.length)
    return;
  NSArray<CBUUID *> *services = advertisement[CBAdvertisementDataServiceUUIDsKey];
  BOOL hid = [services containsObject:[CBUUID UUIDWithString:hidServiceUUID]];
  const char *model = name.UTF8String;
  if (!model ||
      !wireless::advertisedController(hid, {model, [name lengthOfBytesUsingEncoding:NSUTF8StringEncoding]}))
    return;
  PulsoCandidate *row = [PulsoCandidate new];
  row.identifier = device.identifier.UUIDString;
  row.name = name;
  row.lowEnergy = YES;
  row.connected = device.state == CBPeripheralStateConnected;
  _rows[row.identifier] = row;
  [self notify];
}

- (void)disconnect:(NSString *)identifier completion:(void (^)(BOOL))completion {
  PulsoCandidate *row = _rows[identifier];
  if (!row.connected || row.lowEnergy || _manager.state != CBManagerStatePoweredOn) {
    completion(NO);
    return;
  }
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    IOBluetoothDevice *device = [IOBluetoothDevice deviceWithAddressString:identifier];
    BOOL ok = device && wireless::controllerClass(device.classOfDevice) && device.isConnected &&
              [device closeConnection] == kIOReturnSuccess;
    dispatch_async(dispatch_get_main_queue(), ^{
      if (ok && self->_manager.state == CBManagerStatePoweredOn)
        [self record:device];
      [self notify];
      completion(ok && !device.isConnected);
    });
  });
}

@end
