<p align="center">
  <img src="assets/layerkill-mark.svg.png" width="200" alt="LayerKill logo"/>
</p>

<h1 align="center">LayerKill</h1>
<p align="center">
  <b>Two-finger long-press removes any UIView in a running iOS app.</b><br/>
  A Flex-style custom tweak built to stress-test RASP defenses that stop at "show a popup."
</p>

<p align="center">
  <img alt="iOS 15+" src="https://img.shields.io/badge/iOS-15%2B-0ea5e9?style=flat-square"/>
  <img alt="arm64 + arm64e" src="https://img.shields.io/badge/arch-arm64%20%2B%20arm64e-7c3aed?style=flat-square"/>
  <img alt="Rootless + Rootful" src="https://img.shields.io/badge/package-rootless%20%2F%20rootful%20%2F%20TrollStore-db2777?style=flat-square"/>
  <img alt="License MIT" src="https://img.shields.io/badge/license-MIT-16a34a?style=flat-square"/>
</p>

---

## Why

A lot of mobile RASP products respond to jailbreak / SSL-pinning-bypass / screen-recording / debugger detection by presenting a **modal** and waiting for the user. If the user is the attacker, that modal is one gesture away from the trash.

LayerKill is the red-team proof of exactly that. If your product fails this tool, your "defense" is a UI suggestion, not a control.

## Gestures

| Gesture | What it does |
| --- | --- |
| **Two-finger long-press** (0.3 s) | Action sheet showing the picked layer's **class · frame · subview count · enclosing VC · ancestor path** with **Remove / Send to Last / Hide / Close App / Hierarchy** actions. |
| **Two-finger triple tap** | Full ancestor hierarchy of the hit view up to the UIWindow. Each row opens the same action sheet on that layer. |
| **Three-finger single tap** | Undo the last action — up to 32 steps. Works for Remove, Send to Last, and Hide. |

## Target view coverage

`UIView`, `UIScrollView`, `UITextView`, `UICollectionView`, `UITableView`, `UIStackView`, `UIVisualEffectView`, `UIControl`, `UINavigationBar`, `UITabBar`, `UIToolbar`, `UIImageView`, `UILabel`, `UIPickerView`, `UIAlertController`, `WKWebView`, `_UIBackdropView`, `_UITransitionView`, `_UIRemoteView`, the enclosing `UIViewController`'s root view, and **any view with a visible drop shadow**.

The key window's root view is **never** removable — the gesture downgrades to Hide so the app stays interactive.

## Install

Grab the latest from [**Releases**](../../releases).

### Rootless jailbreak (Dopamine, palera1n-rootless, XinaA15)
```bash
scp *_iphoneos-arm64-rootless.deb mobile@<device>:/var/mobile/
ssh mobile@<device> 'su root -c "dpkg -i /var/mobile/*.deb && killall -9 SpringBoard"'
```

### Rootful jailbreak (checkra1n, unc0ver, palera1n-rootful)
```bash
scp *_iphoneos-arm-rootful.deb root@<device>:/tmp/
ssh root@<device> 'dpkg -i /tmp/*.deb && killall -9 SpringBoard'
```

Or drop the `.deb` into **Filza / Sileo / Zebra**.

### TrollStore / Sideload (no jailbreak)
Inject `libSystemUIShim.dylib` with **TrollFools** / Sideloadly / ESign.

## Configure (Settings.app → LayerKill)

- Master **Enable** switch
- Haptic feedback / undo / hierarchy-browser toggles
- Minimum press duration (seconds)
- **Choose apps…** — auto-fetched list of every installed app with a per-app switch
- Raw bundle allowlist (advanced)
- Class-name filter

Changes apply live via a Darwin notification — no respring needed.

## Build from source

Requires [Theos](https://theos.dev/docs/installation). Tested with iPhoneOS 16.5 SDK (installed into `$THEOS/sdks/`) and macOS 15.

```bash
cd LayerKill
./build.sh                                # randomised dylib name per build
LK_DYLIB_NAME=libSystemUIShim ./build.sh  # pin a specific base name
```

Outputs land in `build/`:
- `*_iphoneos-arm64-rootless.deb`
- `*_iphoneos-arm-rootful.deb`
- `<name>.dylib` (fat arm64 + arm64e, for TrollStore)
- `<name>.plist`

The dylib filename is randomised per build from a curated pool of system-looking names (`libSystemUIShim`, `libCoreUIAssist`, `libUIKitHelper`, `libFoundationShim`, `libAccessibilityUI`, `libSystemSupport`, `libMobileInputKit`, `libRenderUIBridge`, `libCoreAnimationExt`, `libBackBoardShim`, `libRemoteUIX`), so static file-name scans aren't a detection path.

## Demo app

The companion [`demo/`](demo) folder is a complete Xcode project — **LayerKillDemo** — with **34 popup types** across six sections:

- Standard `UIAlertController` variants (alert, action sheet, with text field, destructive, many actions)
- Custom popups and sheets (centered card, bottom sheet, top banner, toast, side drawer)
- Content-view popups (UITextView, UIScrollView, UITableView, UICollectionView, UIStackView, blur, WKWebView, UIImageView, UIPickerView, UIDatePicker)
- Overlays and loaders (spinner, progress bar, full-screen blocking loader, drop-shadow card, **screen-mirroring warning**)
- **RASP / security popups** — jailbreak detected, screen recording in progress, debugger attached, session expired, transaction blocked
- Container-controller modals (full-screen, navigation stack, tab bar, page sheet)

Open [`demo/LayerKillDemo.xcodeproj`](demo/LayerKillDemo.xcodeproj), pick your team under Signing & Capabilities, ⌘R. Then add `com.wardil.LayerKillDemo` to the LayerKill allowlist and practice.

## Project layout

```
.
├── Tweak.x                             # main hook (UIWindow attach, gesture, action sheet, hierarchy)
├── Makefile
├── control                             # dpkg metadata — Package: com.wardil.layerkill
├── LayerKill.plist                     # MobileSubstrate filter (com.apple.UIKit)
├── build.sh                            # rootless + rootful + raw dylib, with per-build rename
├── layerkillprefs/                     # Preferences bundle (PSListController + LSApplicationWorkspace)
├── assets/                             # Logo SVG + PNG
└── demo/                               # LayerKillDemo Xcode project (34 popup types)
```

## Credits

Built by **[Wardil](https://github.com/aiwin-siby)** (Aiwin Siby) at Protectt.ai.

Released under the [MIT License](LICENSE). Use only on devices and apps you own or are authorized to test.
