#ifndef KRW_REMOTECALL_OFFSETS_24A94425_H
#define KRW_REMOTECALL_OFFSETS_24A94425_H

#include <dispatch/dispatch.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <sys/sysctl.h>

/*
 * iPhone19,4 / 24A94425 only.
 *
 * Every value below was checked in the exact full-fileset IDA database for
 * kernelcache.release.iPhone19,4.  This table is intentionally separate from
 * the older 24B156 preflight layout.
 */
typedef struct {
    uint64_t allproc;
    uint64_t pid_hash_descriptor;
    uint64_t platform_task_policy;

    uint32_t proc_list_next;
    uint32_t proc_ro;
    uint32_t proc_ro_ucred;
    uint32_t proc_pid;
    uint32_t proc_name;
    uint32_t proc_task;
    uint32_t proc_pid_hash_link;
    uint32_t proc_uthlist;
    uint32_t proc_sigacts;
    uint32_t proc_sigmask;
    uint32_t proc_sigignore;
    uint32_t proc_sigcatch;

    uint32_t task_threads;
    uint32_t task_map;
    uint32_t task_itk_space;
    uint32_t task_exc_guard;
    uint32_t task_map_access_flags;
    uint32_t task_shared_region_slide;

    uint32_t vm_map_pmap;

    uint32_t pmap_tte;
    uint32_t pmap_ttep;
    uint32_t pmap_min;
    uint32_t pmap_max;
    uint32_t pmap_pt_attr;

    uint32_t thread_task_threads;
    uint32_t thread_t_tro;
    uint32_t thread_options;
    uint32_t thread_machine_flags;
    uint32_t thread_control_port;
    uint32_t thread_machine_user_state;
    uint32_t thread_machine_kstackptr;
    uint32_t thread_machine_cpu_data;
    uint32_t thread_rop_pid;
    uint32_t thread_jop_pid;
    uint32_t thread_mutex_lck_mtx_data;
    uint32_t thread_ctid;
    uint32_t thread_mach_exc_os_reason;
    uint32_t thread_mach_exc_type;
    uint32_t thread_mach_exc_code;
    uint32_t thread_mach_exc_subcode;
    uint32_t thread_ipc_active;
    uint32_t thread_ast;
    uint32_t thread_size;

    uint32_t cpu_active_thread;
    uint32_t cpu_pending_ast;

    uint32_t uthread_siglist;
    uint32_t uthread_sigmask;
    uint32_t uthread_list;
    uint32_t thread_zone_element_size;

    uint32_t thread_ro_owner;
    uint32_t thread_ro_task;
    uint32_t thread_ro_exc_actions;

    uint32_t arm_kernel_saved_state_sp;

    uint32_t ipc_space_table;
    uint32_t ipc_entry_object;
    uint32_t ipc_entry_size;
    uint32_t ipc_port_kobject;
} KRWDuoRemoteCallOffsets;

static const KRWDuoRemoteCallOffsets kKRWDuoRemoteCallOffsets24A94425 = {
    /* proc_iterate / proc_find. */
    .allproc = 0xfffffe000b7cc840ULL,
    .pid_hash_descriptor = 0xfffffe000b883948ULL,
    /* convert_port_to_task policy gate at 0xfffffe000ac04838. */
    .platform_task_policy = 0xfffffe0007ee4d88ULL,

    .proc_list_next = 0x0,
    /* proc_ucred at 0xfffffe000b12bafc: proc->p_ro is a type-5
     * object, owned by the proc at +0x0, with cr_posix at +0x30. */
    .proc_ro = 0x18,
    .proc_ro_ucred = 0x30,
    .proc_pid = 0x60,
    /* 0xfffffe000b11cdfc / 0xfffffe000b11ce40. */
    .proc_name = 0x56d,
    .proc_task = 0x768,
    .proc_pid_hash_link = 0xa0,
    /* Live tagged-list and two-handler differential probes on this build. */
    .proc_uthlist = 0x90,
    .proc_sigacts = 0x190,
    .proc_sigmask = 0x548,
    .proc_sigignore = 0x54c,
    .proc_sigcatch = 0x550,

    /* Thread insertion at 0xfffffe000ac5cdcc. */
    .task_threads = 0x50,
    /* convert_port_to_map at 0xfffffe000ac05ecc. */
    .task_map = 0x28,
    .task_itk_space = 0x310,
    .task_exc_guard = 0x614,
    .task_map_access_flags = 0x6c8,
    /* task_exc_guard is followed by mach_header_vm_address, the I/O and
     * frozen-cseg queue heads, donates_own_pages, then this cached slide. */
    .task_shared_region_slide = 0x644,

    /* Exact authenticated chain at 0xfffffe000ad322fc:
     * task->map is +0x28 / discriminator 0x5ef8 and map->pmap is
     * +0x58 / discriminator 0x250c. */
    .vm_map_pmap = 0x58,

    /* struct pmap on this SPTM build.  The +0x8 ttep use is visible after
     * map->pmap authentication at 0xfffffe000ace388c. */
    .pmap_tte = 0x0,
    .pmap_ttep = 0x8,
    .pmap_min = 0x10,
    .pmap_max = 0x18,
    .pmap_pt_attr = 0x20,
    .thread_task_threads = 0x418,
    .thread_t_tro = 0x428,
    .thread_options = 0xc8,
    /* machine_thread_state_convert_{to,from}_user at
     * 0xfffffe000ad9a820 / 0xfffffe000ad9a4b0 tests bit 0 here before
     * touching the opaque ARM_THREAD_STATE64 pointer fields. */
    .thread_machine_flags = 0x100,
    /* Type-13 thread control port stored at 0xfffffe000ac03b04. */
    .thread_control_port = 0x460,
    /* machine_thread_set_state loads the authenticated arm_saved_state
     * pointer at 0xfffffe000ad9c9f0 before copying ARM_THREAD_STATE64. */
    .thread_machine_user_state = 0x110,
    /* machine_switch_context at 0xfffffe000ab842c8. */
    .thread_machine_kstackptr = 0x150,
    /* arm64e.x1 machine_switch_context at 0xfffffe000ab842c0 loads the
     * per-thread cpu_data pointer from +0x1b8, then publishes the incoming
     * thread at cpu_data+0x30.  This differs from the older A13 layout. */
    .thread_machine_cpu_data = 0x1b8,
    /* machine_thread_create at 0xfffffe000ad97e10. */
    .thread_rop_pid = 0x1d0,
    .thread_jop_pid = 0x1d8,
    /* thread_set_exception_ports lock at 0xfffffe000ac06f1c. */
    .thread_mutex_lck_mtx_data = 0x450,
    .thread_ctid = 0x500,
    /* guard exception setup at 0xfffffe000ac5e250. */
    .thread_mach_exc_os_reason = 0x3c8,
    .thread_mach_exc_type = 0x3cc,
    .thread_mach_exc_code = 0x3d0,
    .thread_mach_exc_subcode = 0x3d8,
    .thread_ipc_active = 0x443,
    .thread_ast = 0x444,
    /* `threads` zone startup at 0xfffffe000b460288 passes 0x7e8.
     * The live first-thread/first-uthread tagged-pointer delta is 0x5e8. */
    .thread_size = 0x5e8,

    /* Guard AST propagation at 0xfffffe000ac5e2f0 ORs the thread AST into
     * cpu_data.cpu_pending_ast at +0x4c. */
    .cpu_active_thread = 0x30,
    .cpu_pending_ast = 0x4c,

    /* uu_siglist and uu_list are live-probed.  uu_sigmask is the adjacent
     * exact-build layout inferred from the bounded structure sequence and is
     * not used until separately read back and validated. */
    .uthread_siglist = 0xf4,
    .uthread_sigmask = 0xfc,
    .uthread_list = 0x118,
    .thread_zone_element_size = 0x7e8,

    /* get_thread_ro / thread_set_exception_ports. */
    .thread_ro_owner = 0x0,
    .thread_ro_task = 0x28,
    .thread_ro_exc_actions = 0x30,

    .arm_kernel_saved_state_sp = 0x60,

    .ipc_space_table = 0x48,
    .ipc_entry_object = 0x0,
    .ipc_entry_size = 0x18,
    /* convert_port_to_thread at 0xfffffe000ac060bc. */
    .ipc_port_kobject = 0x50,
};

/*
 * The iPhone19,2 / 24A446 kernel has the same arm64e.x1 structure layout as
 * iPhone19,4 / 24A94425.  The corresponding code sites are instruction-for-
 * instruction matches at a -0x4000 VM shift.  Only these two late __DATA
 * globals move; the platform policy pointer remains at the same address.
 * Keep this as a separate exact target so neither tuple can silently accept a
 * future build.
 */
typedef enum {
    KRWDuoRemoteCallTargetUnsupported = 0,
    KRWDuoRemoteCallTarget24A94425,
    KRWDuoRemoteCallTarget24A446,
    KRWDuoRemoteCallTarget24B156H18,
    KRWDuoRemoteCallTarget24B119H18,
} KRWDuoRemoteCallTarget;

static inline int KRWDuoSystemValueEquals(const char *name,
                                          const char *expected)
{
    char value[64] = {0};
    size_t size = sizeof(value);
    if (sysctlbyname(name, value, &size, NULL, 0) != 0 || size == 0 ||
        size > sizeof(value)) {
        return 0;
    }
    value[sizeof(value) - 1] = '\0';
    return strcmp(value, expected) == 0;
}

static inline KRWDuoRemoteCallTarget KRWDuoRemoteCallCurrentTarget(void)
{
    static dispatch_once_t once;
    static KRWDuoRemoteCallTarget target;
    dispatch_once(&once, ^{
        if (KRWDuoSystemValueEquals("hw.machine", "iPhone19,4") &&
            KRWDuoSystemValueEquals("kern.osversion", "24A94425")) {
            target = KRWDuoRemoteCallTarget24A94425;
        } else if (KRWDuoSystemValueEquals("hw.machine", "iPhone19,2") &&
                   KRWDuoSystemValueEquals("kern.osversion", "24A446")) {
            target = KRWDuoRemoteCallTarget24A446;
        } else if (KRWDuoSystemValueEquals("hw.machine", "iPhone18,1") &&
                   KRWDuoSystemValueEquals("kern.osversion", "24B156")) {
            target = KRWDuoRemoteCallTarget24B156H18;
        } else if (KRWDuoSystemValueEquals("hw.machine", "iPhone18,2") &&
                   KRWDuoSystemValueEquals("kern.osversion", "24B119")) {
            target = KRWDuoRemoteCallTarget24B119H18;
        } else {
            target = KRWDuoRemoteCallTargetUnsupported;
        }
    });
    return target;
}

static inline const KRWDuoRemoteCallOffsets *
KRWDuoRemoteCallOffsetsForCurrentTarget(void)
{
    KRWDuoRemoteCallTarget target = KRWDuoRemoteCallCurrentTarget();
    if (target == KRWDuoRemoteCallTarget24A94425) {
        return &kKRWDuoRemoteCallOffsets24A94425;
    }
    if (target == KRWDuoRemoteCallTarget24A446) {
        static dispatch_once_t once;
        static KRWDuoRemoteCallOffsets offsets;
        dispatch_once(&once, ^{
            offsets = kKRWDuoRemoteCallOffsets24A94425;
            offsets.allproc = UINT64_C(0xfffffe000b7c8840);
            offsets.pid_hash_descriptor = UINT64_C(0xfffffe000b87f948);
            offsets.platform_task_policy = UINT64_C(0xfffffe0007ee4d88);
        });
        return &offsets;
    }
    if (target == KRWDuoRemoteCallTarget24B156H18) {
        static dispatch_once_t once;
        static KRWDuoRemoteCallOffsets offsets;
        dispatch_once(&once, ^{
            // Exact-build H18 layout, checked against the iPhone18,1/24B156
            // kernelcache and validated with a UI-free getpid RemoteCall.
            offsets = kKRWDuoRemoteCallOffsets24A94425;
            offsets.allproc = UINT64_C(0xfffffe000b7f4940);
            offsets.pid_hash_descriptor = UINT64_C(0xfffffe000b8ab7f8);
            offsets.platform_task_policy = UINT64_C(0xfffffe0007eb1600);
            // shared_region_update_task stores the 32-bit slide at +0x640
            // on this build; the inherited +0x644 reads zero.
            offsets.task_shared_region_slide = 0x640;
            offsets.thread_control_port = 0x458;
            offsets.thread_t_tro = 0x420;
            offsets.thread_task_threads = 0x410;
            offsets.thread_mutex_lck_mtx_data = 0x448;
            offsets.thread_ctid = 0x4f8;
            offsets.thread_ipc_active = 0x43b;
            offsets.thread_ast = 0x43c;
            offsets.thread_size = 0x5e0;
            offsets.thread_zone_element_size = 0x7e0;
            offsets.thread_mach_exc_os_reason = 0x3c0;
            offsets.thread_mach_exc_type = 0x3c4;
            offsets.thread_mach_exc_code = 0x3c8;
            offsets.thread_mach_exc_subcode = 0x3d0;
        });
        return &offsets;
    }
    if (target == KRWDuoRemoteCallTarget24B119H18) {
        static dispatch_once_t once;
        static KRWDuoRemoteCallOffsets offsets;
        dispatch_once(&once, ^{
            // Exact-build H18 layout for iPhone18,2 / iOS 27.2 (24B119),
            // checked against the decompressed 24B119 kernelcache:
            //   - proc_find at 0xfffffe000b148248 loads the PID hash
            //     descriptor from 0xfffffe000b8ab7f8 and derives proc from
            //     link-0xa0 after comparing p_pid at link-0x40.
            //   - convert_port_to_task at 0xfffffe000ac1a6e0 loads the
            //     platform policy pointer from 0xfffffe0007eb1600 and
            //     subtracts 0x768 from the task argument to reach proc.
            //   - shared_region_update_task at 0xfffffe000ad456a0 reads and
            //     stores the 32-bit shared-cache slide at task+0x640.
            //   - create_thread at 0xfffffe000ac72ff0 allocates the 0x5e0
            //     thread object; the remaining H18 thread fields below were
            //     checked at their exact-build access sites.
            offsets = kKRWDuoRemoteCallOffsets24A94425;
            offsets.allproc = UINT64_C(0xfffffe000b7f4940);
            offsets.pid_hash_descriptor = UINT64_C(0xfffffe000b8ab7f8);
            offsets.platform_task_policy = UINT64_C(0xfffffe0007eb1600);
            offsets.task_shared_region_slide = 0x640;
            offsets.thread_control_port = 0x458;
            offsets.thread_t_tro = 0x420;
            offsets.thread_task_threads = 0x410;
            offsets.thread_mutex_lck_mtx_data = 0x448;
            offsets.thread_ctid = 0x4f8;
            offsets.thread_ipc_active = 0x43b;
            offsets.thread_ast = 0x43c;
            offsets.thread_size = 0x5e0;
            offsets.thread_zone_element_size = 0x7e0;
            offsets.thread_mach_exc_os_reason = 0x3c0;
            offsets.thread_mach_exc_type = 0x3c4;
            offsets.thread_mach_exc_code = 0x3c8;
            offsets.thread_mach_exc_subcode = 0x3d0;
        });
        return &offsets;
    }
    return NULL;
}

/* Existing call sites use both address-of and direct-member forms. */
#define kKRWDuoRemoteCallOffsetsCurrent \
    (*KRWDuoRemoteCallOffsetsForCurrentTarget())

#endif
