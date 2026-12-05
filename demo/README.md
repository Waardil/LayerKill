# LayerKillDemo

A test harness for the **LayerKill** tweak (by Wardil). Thirty-four buttons,
each one presenting a different popup / overlay / modal so you can rehearse
every LayerKill gesture against every realistic view type — including the
RASP-style alerts your bank app actually ships.

Bundle ID: `com.wardil.LayerKillDemo`
Deployment target: iOS 15.0+

## Open and run

```bash
open LayerKillDemo.xcodeproj
```

Pick your personal / company team under **Signing & Capabilities**, select an
iPhone (or the iOS Simulator), ⌘R. The build is already verified against
Xcode 17 / iPhoneOS 26.2 SDK and uses `IPHONEOS_DEPLOYMENT_TARGET = 15.0`, so
it runs on anything iOS 15+.

## What's in it

The root screen is a grouped `UITableView` with six sections:

| Section                            | Rows                                                                                                                                                         |
|------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **UIAlertController variants**     | simple, destructive, action sheet, with text field, many actions                                                                                             |
| **Custom popups / sheets**         | centered card, bottom sheet, top banner, bottom toast, side drawer                                                                                           |
| **Content views in a popup**       | UITextView, UIScrollView, UITableView, UICollectionView, UIStackView, UIVisualEffectView (blur), WKWebView, UIImageView, UIPickerView, UIDatePicker          |
| **Overlays & loaders**             | activity spinner, UIProgressView, full-screen blocking loader, drop-shadow card, **screen-mirroring warning**                                                |
| **RASP / security popups**         | **jailbreak detected**, **screen recording in progress**, **debugger attached**, **session expired**, **transaction blocked**                                |
| **Container-controller modals**    | full-screen modal, UINavigationController modal with push, UITabBarController modal with 3 tabs, UIKit page-sheet (iOS 15 detents)                           |

Every custom popup is an actual `UIView` subtree added to the window, so
LayerKill's hit-test picks it up the same way it would on a real app.

## Using it with LayerKill

1. Install LayerKill on the device (either the rootless / rootful `.deb` or
   the `libSystemUIShim.dylib` sideloaded via TrollFools).
2. Open **Settings → LayerKill → Choose apps…** and toggle
   **LayerKill Demo** on.
3. Launch LayerKill Demo, open any popup, and:
   - **Two-finger long-press (0.3 s)** — action sheet showing the layer's
     class / frame / path, with **Remove / Send to Last / Hide / Close App /
     Hierarchy** actions.
   - **Two-finger triple tap** — full ancestor hierarchy of the hit view,
     each row openable with the same action set.
   - **Three-finger single tap** — undo the last action (up to 32 steps).

The RASP section is here on purpose: these mimic the exact overlays your
RASP product throws when it detects a jailbreak / screen mirror / debugger,
so you can verify LayerKill reliably removes or sends-to-back the overlay
your attacker would want gone.

## Files

```
LayerKillDemo/
├── LayerKillDemo.xcodeproj/
│   ├── project.pbxproj
│   └── project.xcworkspace/contents.xcworkspacedata
├── LayerKillDemo/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── MainViewController.swift       (all 34 demos + shared building blocks)
│   ├── Info.plist
│   └── Base.lproj/LaunchScreen.storyboard
└── README.md
```

by Wardil
