# Contributing

Thanks for considering a contribution! LayerKill is a small, focused tool — the bar for new features is "does this make a real-world red-team or RASP-evaluation workflow faster?" If the answer is yes, PRs are very welcome.

## Quick start

```bash
git clone https://github.com/aiwin-siby/LayerKill.git
cd LayerKill
./build.sh        # produces rootless + rootful .deb, raw .dylib, filter plist
```

You'll need:
- macOS with Xcode installed (any recent version)
- [Theos](https://theos.dev/docs/installation) in `~/theos` with an iPhoneOS SDK under `$THEOS/sdks/`
- `dpkg-deb` and `ldid` (both come with Theos's install script, or install via Homebrew)
- A jailbroken test device **or** TrollStore + an IPA you own, for actually running the output

## Repository layout

```
.
├── Tweak.x                      # the hook — gesture setup + action sheet + hierarchy + undo
├── Makefile                     # Theos tweak target
├── control                      # dpkg control (Package: com.wardil.layerkill)
├── LayerKill.plist              # MobileSubstrate filter — loads into every UIKit process
├── build.sh                     # produces rootless + rootful .deb, raw dylib, filter plist
├── layerkillprefs/              # Preferences bundle (PSListController + LKAppsListController)
├── assets/                      # Logo master SVG + exported PNGs
└── demo/                        # LayerKillDemo Xcode project — 34 popup types to practice against
```

## Pull requests

1. Fork and branch from `main`.
2. Keep each PR focused — one feature or one fix per PR.
3. Follow the existing style:
   - Objective-C in `Tweak.x` and the Preferences bundle (ARC on).
   - `kPrefsX` for pref-key constants, `LK` prefix for every public class, `LKActionMode` for action enums.
   - Logos `%hook` for anything touching UIKit, not `method_exchangeImplementations`.
   - Swift 5 + UIKit for the demo app, no SwiftUI.
4. Rebuild with `./build.sh` and confirm the rootless `.deb` installs clean on a device.
5. Add a `CHANGELOG.md` entry under *Unreleased*.
6. Fill out the PR template and open against `main`.

## What I'd love help with

- 📱 iOS 26 / Liquid Glass UI compatibility pass
- 🎯 A kill-by-class rule engine (auto-remove on sight, driven by the existing class filter)
- 🔁 Rule-set import/export between devices
- 🪟 Multi-scene / multi-window polish for iPad
- 🎨 Settings-page redesign with a visible logo header
- 📝 Better documentation and examples of real RASP UI patterns in [`demo/`](demo)

## What I probably won't merge

- Features whose primary purpose is attacking **a specific named production app or service**. LayerKill is a generic view-hierarchy editor; please keep it that way.
- Changes that make the tweak harder to detect in a way that goes beyond "don't advertise yourself to lazy scans" (i.e., don't try to turn this into a stealth rootkit).
- Dependencies on non-open-source blobs.

## Security issues

Please see [SECURITY.md](SECURITY.md) — report privately via GitHub Security Advisories, not in a public issue.

## Code of conduct

Be excellent to each other. Attacks on individuals or companies in issues, PRs or discussions will be closed. Technical criticism of specific RASP *products* (not the people who shipped them) is welcome and encouraged.

---

By **[Wardil](https://github.com/aiwin-siby)** (Aiwin Siby). MIT License.
