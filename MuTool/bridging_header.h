#import <Foundation/Foundation.h>
#include <stdint.h>

// UI phases reported to SwiftUI. Keep in sync with ContentView.swift.
typedef NS_ENUM(NSInteger, MuToolPhase) {
    MuToolPhaseIdle = 0,
    MuToolPhaseKASLR = 1,
    MuToolPhaseExploit = 2,
    MuToolPhaseFind = 3,
    MuToolPhaseRemoteCall = 4,   // applying settings... (1/3)
    MuToolPhaseDone = 5,
    MuToolPhaseFailed = 6,
    MuToolPhaseRemoteCall2 = 7,  // applying settings... (2/3)
    MuToolPhaseRemoteCall3 = 8,  // applying settings... (3/3)
};

/// YES only on device/build pairs with an exact Terminus profile and an exact
/// arm64e.x1 RemoteCall offset table.
BOOL MuToolIsSupportedDevice(void);

/// HWX CPU subtype from the exact device/build profile, or zero when the
/// current device/build pair has no profile.
uint32_t MuToolCurrentHWXSubtype(void);

/// Runs KASLR, the kernel exploit (via the KRW engine), and then applies
/// SpringBoard animation speed settings through RemoteCall. Executes on a
/// background queue; the block is called on that queue and must hop to the
/// main queue itself.
void MuToolApplyAnimationSpeed(BOOL enabled, double openSpeed,
                                 double closeSpeed, BOOL syncHome,
                                 void (^phase)(MuToolPhase phase));

/// Same pipeline as MuToolApplyAnimationSpeed, with an optional single
/// RemoteCall installation of the SpringBoard blank-area double-tap lock.
void MuToolApplySettings(BOOL enabled, double openSpeed, double closeSpeed,
                           BOOL syncHome, BOOL doubleTapLock,
                           BOOL statusBarSeconds,
                           void (^phase)(MuToolPhase phase));
