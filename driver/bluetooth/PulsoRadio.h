#pragma once
#include "../src/infrastructure/dsu/bridge.h"
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN
typedef NS_ENUM(NSInteger, PulsoRadioState) {
  PulsoRadioStateWaiting = 0,
  PulsoRadioStateOff = 1,
  PulsoRadioStateDenied = 2,
  PulsoRadioStateUnsupported = 3,
  PulsoRadioStateReady = 4,
  PulsoRadioStateSearching = 5,
  PulsoRadioStateFailed = 6
};

@interface PulsoCandidate : NSObject
@property(nonatomic, readonly, copy) NSString *identifier;
@property(nonatomic, readonly, copy) NSString *name;
@property(nonatomic, readonly) BOOL paired;
@property(nonatomic, readonly) BOOL connected;
@property(nonatomic, readonly) BOOL lowEnergy;
@end

@interface PulsoRadio : NSObject
@property(nonatomic, readonly) PulsoRadioState state;
@property(nonatomic, readonly, copy) NSArray<PulsoCandidate *> *devices;
@property(nonatomic, nullable, copy) void (^changed)(void);
- (void)start;
- (void)search;
- (void)stop;
- (void)disconnect:(NSString *)identifier completion:(void (^)(BOOL))completion;
@end
@interface PulsoControllerLink : NSObject
+ (void)disconnectRegistry:(uint64_t)registry completion:(void (^)(BOOL))completion;
@end
NS_ASSUME_NONNULL_END
