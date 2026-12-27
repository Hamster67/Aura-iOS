#import <Foundation/Foundation.h>

#import "krw.h"
#import "duo_worker_io.h"

NS_ASSUME_NONNULL_BEGIN

/// True only for exact, statically verified arm64e.x1 layouts.
FOUNDATION_EXPORT BOOL krw_duo_remotecall_milestone_is_supported(void);

/// Routes this module's mapped I/O through the authenticated foreground
/// worker. A failed RPC never falls back to controller-local ANE I/O.
FOUNDATION_EXPORT BOOL krw_duo_attach_worker_io(
    RCDuoWorkerIO *io, NSError **error);
FOUNDATION_EXPORT void krw_duo_detach_worker_io(void);
FOUNDATION_EXPORT BOOL krw_duo_worker_io_quarantined(void);

/// Applies SpringBoard's live SBFluidSwitcherAnimationSettings response values
/// through RemoteCall without hooking or respring. The shared RemoteCall setup
/// retains boot-scoped exception state.
FOUNDATION_EXPORT BOOL krw_duo_apply_animation_speed(
    BOOL enabled, double openSpeed, double closeSpeed, BOOL syncHome,
    void (^ _Nullable progress)(NSInteger stage),
    krw_log_block_t _Nullable logger,
    NSError **error);

/// Applies the animation speed settings and/or the blank-area double-tap-to-
/// lock tweak through one shared RemoteCall session. Both actions run while
/// SpringBoard's main thread is parked on the same exception port.
FOUNDATION_EXPORT BOOL krw_duo_apply_settings(
    BOOL enabled, double openSpeed, double closeSpeed, BOOL syncHome,
    BOOL doubleTapLock, BOOL statusBarSeconds,
    void (^ _Nullable progress)(NSInteger stage),
    krw_log_block_t _Nullable logger,
    NSError **error);

NS_ASSUME_NONNULL_END
