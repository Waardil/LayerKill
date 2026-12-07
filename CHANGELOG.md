# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

Nothing yet.

## [0.0.4] — 2026-12-05

### Added
- **Action sheet on the kill gesture** — the two-finger long-press now presents a UIAlertController showing the targeted layer's class, frame, subview count, enclosing view controller and ancestor path, with per-fire choice of **Remove / Send to Last / Hide / Close App / Hierarchy**.
- **Two-finger triple-tap hierarchy browser** — scrollable `UITableView` listing every ancestor of the hit view from the `UIWindow` down. Each row opens the same action sheet.
- **Auto-fetched app picker in Settings** — `LKAppsListController` enumerates installed apps via `LSApplicationWorkspace` with a per-app switch and a System/All filter toggle.
- **Close App action** — `exit(0)` from the kill sheet or hierarchy browser's nav bar.
- **Expanded container set** — added `UIStackView`, `UIVisualEffectView`, `UIControl`, `UINavigationBar`, `UITabBar`, `UIToolbar`, `UIImageView`, `UILabel`, `UIPickerView`, `UIAlertController`, `WKWebView`, `_UIBackdropView`, `_UITransitionView`, `_UIRemoteView`, plus any view with a visible drop shadow.
- **Dylib name randomisation** — `build.sh` picks a system-looking name per build from a curated pool of 11 candidates so lazy filename scans don't flag it. `LK_DYLIB_NAME=<name>` pins a specific base name.
- **Logo mark + wordmark** — new SVG + PNG assets, 29/58/87 pt icons baked into the Preferences bundle.
- **Companion demo app** — `demo/LayerKillDemo` Xcode project with 34 popup types across six sections including RASP-style lookalike alerts.

### Changed
- Default minimum press duration dropped from 0.5 s to **0.3 s**.
- Package rebranded to `com.wardil.layerkill` with author "Wardil".
- Preferences NSUserDefaults suite and Darwin notification key moved to `com.wardil.layerkill`.

### Fixed
- **Screen-lockout guard** — the key window's root view can no longer be removed; Remove on it is silently downgraded to Hide so the app stays interactive and the gestures keep firing.

## [0.0.3] — 2026-12-01

### Added
- Three-finger single-tap undo (up to 32 steps) covering Remove / Send-to-Last / Hide.
- Haptic feedback on fire and on undo.

### Changed
- Rebranded all IDs under `com.wardil.layerkill`.

## [0.0.2] — 2026-12-01

### Added
- Preference Bundle (PSListController) with master enable, haptics, press duration, raw bundle allowlist, class filter.
- Darwin notification live-reload — no respring needed on prefs changes.

## [0.0.1] — 2026-12-01

### Added
- Initial two-finger long-press layer-kill on `UIWindow`.
- Rootless and rootful `.deb` packaging.
- Fat arm64 + arm64e dylib for TrollStore / Sideloadly injection.

[Unreleased]: https://github.com/aiwin-siby/LayerKill/compare/v0.0.4...HEAD
[0.0.4]: https://github.com/aiwin-siby/LayerKill/releases/tag/v0.0.4
[0.0.3]: https://github.com/aiwin-siby/LayerKill/releases/tag/v0.0.3
[0.0.2]: https://github.com/aiwin-siby/LayerKill/releases/tag/v0.0.2
[0.0.1]: https://github.com/aiwin-siby/LayerKill/releases/tag/v0.0.1
