#import "bridging_header.h"
#import "remotecall/duo_milestone.h"
#import "remotecall/duo_worker_io.h"
#import "krw.h"
#import "target_profile.h"

#import <sys/sysctl.h>

static void MuToolLog(NSString *line)
{
    NSLog(@"[MuTool] %@", line);
    static NSFileHandle *handle;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSString *path = [NSHomeDirectory()
            stringByAppendingPathComponent:@"Documents/MuTool.log"];
        [NSFileManager.defaultManager createFileAtPath:path
                                              contents:nil
                                            attributes:nil];
        handle = [NSFileHandle fileHandleForWritingAtPath:path];
        [handle seekToEndOfFile];
    });

    NSData *data = [[line stringByAppendingString:@"\n"]
        dataUsingEncoding:NSUTF8StringEncoding];
    @try {
        [handle writeData:data];
    } @catch (__unused NSException *exception) {
    }
}

static void ReportRemoteCallStage(void (^report)(MuToolPhase),
                                  NSInteger stage)
{
    switch (stage) {
        case 0: report(MuToolPhaseFind); break;
        case 1: report(MuToolPhaseRemoteCall); break;
        case 2: report(MuToolPhaseRemoteCall2); break;
        case 3: report(MuToolPhaseRemoteCall3); break;
        default: break;
    }
}

BOOL MuToolIsSupportedDevice(void)
{
    return krw_duo_remotecall_milestone_is_supported() != NO;
}

static BOOL RunSettings(BOOL enabled, double openSpeed,
                        double closeSpeed, BOOL syncHome,
                        BOOL doubleTapLock, BOOL statusBarSeconds,
                        void (^report)(MuToolPhase))
{
    RCDuoWorkerIOPrepareLocalToken();
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        RCDuoWorkerIOServer();
    });

    RCDuoWorkerIO io = {.fd = -1};
    NSError *error = nil;
    BOOL connected = RCDuoWorkerIOConnect(&io, NULL, &error);
    BOOL attached = connected && krw_duo_attach_worker_io(&io, &error);
    BOOL passed = attached && krw_duo_apply_settings(
        enabled, openSpeed, closeSpeed, syncHome, doubleTapLock,
        statusBarSeconds,
        ^(NSInteger stage) {
            ReportRemoteCallStage(report, stage);
        }, ^(NSString *line) {
            MuToolLog(line);
        }, &error);

    if (attached) krw_duo_detach_worker_io();
    if (io.fd >= 0 && !krw_duo_worker_io_quarantined()) {
        RCDuoWorkerIOQuiesce(&io, NULL);
        RCDuoWorkerIOClose(&io);
    }
    if (!passed) {
        MuToolLog([NSString stringWithFormat:
            @"settings failed: %@",
            error.localizedDescription ?: @"unknown error"]);
    }
    return passed;
}

void MuToolApplySettings(BOOL enabled, double openSpeed, double closeSpeed,
                           BOOL syncHome, BOOL doubleTapLock,
                           BOOL statusBarSeconds,
                           void (^phase)(MuToolPhase))
{
    void (^report)(MuToolPhase) = [phase copy];
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        if (!MuToolIsSupportedDevice()) {
            MuToolLog(@"unsupported device or build");
            report(MuToolPhaseFailed);
            return;
        }

        MuToolLog([NSString stringWithFormat:
            @"requested enabled=%d open=%.2f close=%.2f sync_home=%d double_tap_lock=%d status_bar_seconds=%d",
            enabled ? 1 : 0, openSpeed, closeSpeed, syncHome ? 1 : 0,
            doubleTapLock ? 1 : 0, statusBarSeconds ? 1 : 0]);
        report(MuToolPhaseKASLR);
        int status = krw_init(^(NSString *line) {
            MuToolLog(line);
            if ([line containsString:@"KASLR RESOLVED"] ||
                [line containsString:@"KASLR CACHE HIT"]) {
                report(MuToolPhaseExploit);
            }
        });
        if (status != KRWStatusOK) {
            MuToolLog([NSString stringWithFormat:@"krw_init failed: %@",
                krw_last_error()]);
            report(MuToolPhaseFailed);
            return;
        }

        KRWInfo info = krw_info();
        MuToolLog([NSString stringWithFormat:
            @"krw ready slide=%#llx base=%#llx",
            info.kernelSlide, info.kernelBase]);

        BOOL passed = RunSettings(enabled, openSpeed, closeSpeed,
                                  syncHome, doubleTapLock, statusBarSeconds,
                                  report);
        report(passed ? MuToolPhaseDone : MuToolPhaseFailed);
    });
}

void MuToolApplyAnimationSpeed(BOOL enabled, double openSpeed,
                                 double closeSpeed, BOOL syncHome,
                                 void (^phase)(MuToolPhase))
{
    MuToolApplySettings(enabled, openSpeed, closeSpeed, syncHome, NO,
                          NO, phase);
}

uint32_t MuToolCurrentHWXSubtype(void)
{
    char machine[64] = {0};
    char build[64] = {0};
    size_t size = sizeof(machine) - 1;
    if (sysctlbyname("hw.machine", machine, &size, NULL, 0) != 0) return 0;
    size = sizeof(build) - 1;
    if (sysctlbyname("kern.osversion", build, &size, NULL, 0) != 0) return 0;
    const KRWTargetProfile *profile =
        KRWTargetProfileFind(@(machine), @(build));
    return profile ? profile->hwxCPUSubtype : 0;
}
