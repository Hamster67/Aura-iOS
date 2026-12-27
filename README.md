# MuTool

MuTool is a focused iOS app for tuning SpringBoard's app open/close animation
speed live, enabling blank-area double-tap to lock, and showing seconds in the
system status bar. It uses the Terminus kernel exploit.

## Supported devices

Animation settings are available only on the exact device/build
pairs with a verified offset table:

| Device | iOS version | Build |
| --- | --- | --- |
| iPhone Duo (`iPhone19,4`) | 27.1 | `24A94425` |
| iPhone 18 Pro (`iPhone19,2`) | 27.0.1 | `24A446` |
| iPhone 17 Pro (`iPhone18,1`) | 27.2.1 | `24B156` |
| iPhone 17 Pro Max (`iPhone18,2`) | 27.2 | `24B119` |

## Usage

1. Build and install `MuTool.xcodeproj` on a supported device.
2. Choose the open and close animation speeds (`1.00x` is stock; lower values
   are slower and smoother, higher values are faster), and/or enable
   **Enable Double-Tap to Lock** and/or **在狀態欄顯示秒數**.
3. Tap **Apply to SpringBoard**. All enabled settings are applied together in
   one RemoteCall session.

MuTool resolves KASLR, initializes the kernel read/write primitive, connects
to its in-process foreground worker, and uses RemoteCall to divide SpringBoard's
live `SBFluidSwitcherAnimationSettings` response values by the chosen speed. No
respring is required.

With **Enable Double-Tap to Lock** turned on, MuTool also installs a
transparent catcher behind every Home Screen icon list with a two-tap
recognizer that invokes SpringBoard's `-_simulateLockButtonPress`. Icons and
widgets keep their normal taps; only blank wallpaper/empty-area double taps
reach the catcher. The tweak stays active until SpringBoard resprings or the
device reboots.

With **在狀態欄顯示秒數** turned on, MuTool appends seconds to the two native
SpringBoard status-bar NSDateFormatter formats and installs a one-second timer
targeting `SBStatusBarStateAggregator -_updateTimeItems`. The seconds clock is
system-wide in the status bar, not a per-app overlay, and stays active until
SpringBoard resprings or the device reboots. The timer's fire date is aligned
to the next whole-second boundary so the displayed second changes on the real
second. The once-per-second status-bar update has a small ongoing battery cost.

You can change values and apply again while MuTool remains open. If an apply
fails, reboot before retrying. A log is written to `Documents/MuTool.log` and
can be viewed from the Status section of the app.

## Building

- Open `MuTool.xcodeproj` in Xcode and set your development team.
- The target builds for `arm64e` and iOS 27.0+.
- The kernelcache is downloaded on demand from Apple's firmware CDN by the
  vendored `libgrabkernel2` and cached under the app's Caches directory.

## Layout

- `MuTool/MuToolApp.swift`, `ContentView.swift` — SwiftUI interface
- `MuTool/MuToolRun.m`, `bridging_header.h` — apply pipeline and UI phases
- `MuTool/remotecall/duo_milestone.{h,m}` — RemoteCall core, animation-speed logic, double-tap lock, and status-bar seconds
- `MuTool/remotecall/duo_worker_io.{h,m}` — authenticated worker I/O
- `MuTool/remotecall/offsets_24a94425.h` — exact x1 target layouts
- `sources/krw`, `sources/kaslr` — Terminus kernel read/write and KASLR recovery
- `resources/` — ANE HWX templates
- `third_party/` — libgrabkernel2 and partial (MIT)

## Credits

Based on Terminus by 0xjohnny.

- 0xjohnny for the ANE kernel exploit
- ecc521 for the freed-page KASLR slide resolver
- forcequit for the RemoteCall work
- htrowii for ANE research
- weezerOSINT and Zword
- Alfie CG for libgrabkernel2
- opa334 for XPF and Dopamine
- wh1te4ever for darksword-kexploit-fun
- Siguza for libkrw

## License

MuTool is licensed under the GNU General Public License 3.0. See
[`LICENSE.txt`](LICENSE.txt). Vendored dependencies keep their own licenses in
`third_party/`.
