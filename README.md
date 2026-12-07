<!-- banner -->
<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:0B1220,50:7C3AED,100:DB2777&height=220&section=header&text=LayerKill&fontSize=72&fontColor=F8FAFC&fontAlignY=38&desc=Two-finger%20long-press%20removes%20any%20UIView%20in%20a%20running%20iOS%20app&descAlignY=60&descAlign=50&descSize=14&animation=twinkling" width="100%" alt="LayerKill banner"/>
</p>

<p align="center">
  <img src="assets/layerkill-mark.svg.png" width="160" alt="LayerKill logo"/>
</p>

<h3 align="center">A Flex-style iOS tweak built to stress-test RASP defenses that stop at "show a popup."</h3>

<p align="center">
  <a href="https://github.com/aiwin-siby/LayerKill/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/aiwin-siby/LayerKill?style=for-the-badge&color=DB2777&logo=github"/></a>
  <a href="https://github.com/aiwin-siby/LayerKill/releases"><img alt="Downloads" src="https://img.shields.io/github/downloads/aiwin-siby/LayerKill/total?style=for-the-badge&color=7C3AED&logo=download"/></a>
  <a href="https://github.com/aiwin-siby/LayerKill/stargazers"><img alt="Stars" src="https://img.shields.io/github/stars/aiwin-siby/LayerKill?style=for-the-badge&color=F59E0B&logo=github"/></a>
  <a href="https://github.com/aiwin-siby/LayerKill/network/members"><img alt="Forks" src="https://img.shields.io/github/forks/aiwin-siby/LayerKill?style=for-the-badge&color=22D3EE&logo=github"/></a>
  <a href="LICENSE"><img alt="License MIT" src="https://img.shields.io/github/license/aiwin-siby/LayerKill?style=for-the-badge&color=16A34A"/></a>
</p>

<p align="center">
  <img alt="iOS 15+" src="https://img.shields.io/badge/iOS-15%2B-0EA5E9?style=flat-square&logo=apple"/>
  <img alt="arm64 + arm64e" src="https://img.shields.io/badge/arch-arm64%20%2B%20arm64e-7C3AED?style=flat-square"/>
  <img alt="rootless" src="https://img.shields.io/badge/package-rootless-DB2777?style=flat-square"/>
  <img alt="rootful" src="https://img.shields.io/badge/package-rootful-DB2777?style=flat-square"/>
  <img alt="TrollStore" src="https://img.shields.io/badge/sideload-TrollStore-F59E0B?style=flat-square"/>
  <img alt="Theos" src="https://img.shields.io/badge/built%20with-Theos-16A34A?style=flat-square"/>
  <img alt="Swift" src="https://img.shields.io/badge/demo-Swift-FA7343?style=flat-square&logo=swift"/>
  <img alt="Objective-C" src="https://img.shields.io/badge/tweak-Objective--C%20%2F%20Logos-438EFF?style=flat-square"/>
</p>

<p align="center">
  <a href="#-install">Install</a> ·
  <a href="#-gestures">Gestures</a> ·
  <a href="#-how-it-works">How it works</a> ·
  <a href="#-demo-app">Demo app</a> ·
  <a href="#-faq">FAQ</a> ·
  <a href="https://github.com/aiwin-siby/LayerKill/releases/latest">Latest release</a>
</p>

---

> [!WARNING]
> **For authorized red-team / RASP evaluation only.** LayerKill is a research tool. Use only on devices and apps you own or are explicitly authorized to test. Removing a vendor's security UI from a production app you do not own is almost certainly a violation of the app's terms of service and likely illegal in your jurisdiction. Don't be the person I have to subpoena.

## 💡 Why

A lot of mobile RASP products respond to jailbreak / SSL-pinning-bypass / screen-recording / debugger detection by presenting a **modal** and waiting for the user to tap *Close*.

If the user **is** the attacker, that modal has a lifespan measured in half-seconds.

LayerKill is the red-team proof of exactly that. **If your product fails this one gesture, your "defense" is a UI suggestion, not a control.**

```mermaid
sequenceDiagram
    autonumber
    participant App as iOS App
    participant RASP as RASP SDK
    participant UI as UIWindow
    participant Att as Attacker
    participant LK as LayerKill

    App->>RASP: launch
    RASP->>RASP: detect jailbreak / SSL bypass
    RASP->>UI: present UIAlertController<br/>"Jailbreak detected — close app"
    Att->>LK: two-finger long-press (0.3s)
    LK->>UI: hitTest at gesture point
    LK->>UI: removeFromSuperview()
    Note over UI: popup gone
    App-->>App: session still valid, SSL pin still live,<br/>next API call still goes out
```

The SSL pin was never relaxed. The session token is still valid. The next API call still goes out. The *only* thing that changed is the view that was begging the user to close the app.

## ✨ Features

<table>
<tr>
<td width="50%">

### 🎯 Surgical layer targeting
Hit-test at the gesture point, then walk up the view hierarchy to the nearest meaningful container (`UIScrollView`, `UITextView`, `UICollectionView`, `UITableView`, `UIStackView`, `UIVisualEffectView`, `UIControl`, `UINavigationBar`, `UITabBar`, `UIToolbar`, `UIImageView`, `UILabel`, `UIPickerView`, `UIAlertController`, `WKWebView`, `_UIBackdropView`, `_UITransitionView`, `_UIRemoteView`), or the enclosing `UIViewController`'s root view.

</td>
<td width="50%">

### 🕵️ System-looking dylib name
The TrollStore / sideload `.dylib` filename is randomized per build from a curated pool — `libSystemUIShim`, `libCoreUIAssist`, `libUIKitHelper`, `libFoundationShim`, `libAccessibilityUI`, `libSystemSupport`, `libMobileInputKit`, `libRenderUIBridge`, `libCoreAnimationExt`, `libBackBoardShim`, `libRemoteUIX` — so lazy "does the process have a suspicious dylib?" scans don't flag it.

</td>
</tr>
<tr>
<td width="50%">

### 🔁 Undo
Three-finger single tap reverses the last action, up to 32 steps. Works for Remove, Send-to-Last and Hide. Green flash shows what came back.

</td>
<td width="50%">

### 🌲 Full hierarchy browser
Two-finger triple tap opens a scrollable `UITableView` listing every ancestor of the hit view from the `UIWindow` down. Each row opens the same action sheet on that specific layer.

</td>
</tr>
<tr>
<td width="50%">

### 📱 Auto-fetched app picker
Settings.app → LayerKill → **Choose apps…** enumerates every installed app via `LSApplicationWorkspace` and lets you toggle each one with a switch. No manual bundle-ID typing.

</td>
<td width="50%">

### 🛡️ Screen-lockout protection
LayerKill will never remove the key window's root view (that would blank the screen). Remove on it is downgraded to Hide automatically so the app stays interactive.

</td>
</tr>
</table>

## 🎮 Gestures

| Gesture | What it does |
| :-- | :-- |
| 👆👆 **Two-finger long-press** (0.3 s) | Action sheet showing the picked layer's class / frame / subview count / enclosing VC / ancestor path, with **Remove · Send to Last · Hide · Close App · Hierarchy** actions. |
| 👆👆 **Two-finger triple tap** | Full ancestor hierarchy of the hit view up to the `UIWindow`. Each row opens the same action sheet on that layer. |
| 👆👆👆 **Three-finger single tap** | Undo the last action — up to 32 steps. |

## 📦 Install

> [!TIP]
> Grab the latest from [**Releases**](https://github.com/aiwin-siby/LayerKill/releases/latest).

<details>
<summary><b>🟢 Rootless jailbreak</b> — Dopamine · palera1n-rootless · XinaA15</summary>

```bash
scp libSystemUIShim_0.0.4_iphoneos-arm64-rootless.deb mobile@<device>:/var/mobile/
ssh mobile@<device> 'su root -c "dpkg -i /var/mobile/libSystemUIShim_*.deb && killall -9 SpringBoard"'
```

Or drop the `.deb` into **Filza / Sileo / Zebra** and tap Install.

</details>

<details>
<summary><b>🔵 Rootful jailbreak</b> — checkra1n · unc0ver · palera1n-rootful</summary>

```bash
scp libSystemUIShim_0.0.4_iphoneos-arm-rootful.deb root@<device>:/tmp/
ssh root@<device> 'dpkg -i /tmp/libSystemUIShim_*.deb && killall -9 SpringBoard'
```

</details>

<details>
<summary><b>🟣 TrollStore / Sideload</b> — <b>no jailbreak needed</b></summary>

Download `libSystemUIShim.dylib` + `libSystemUIShim.plist` from the [release](https://github.com/aiwin-siby/LayerKill/releases/latest) and inject them with:

- **TrollFools** (recommended) — pick the host `.app`, tap **Inject**, add `libSystemUIShim.dylib`.
- **Sideloadly** / **Scarlet** / **ESign** — standard tweak-injection path.
- **Manual** — drop the dylib into `Payload/<App>.app/Frameworks/`, add `DYLD_INSERT_LIBRARIES` to `Info.plist`, re-sign.

</details>

## ⚙️ Configure

Settings.app → **LayerKill**:

| Setting | Default | What it does |
| :-- | :-- | :-- |
| Enable LayerKill | ✅ on | Master kill switch. |
| Haptic feedback | ✅ on | Heavy tick on kill, medium tick on undo. |
| 3-finger tap undo | ✅ on | Toggle the undo gesture. |
| Hierarchy browser | ✅ on | Toggle the 2-finger triple-tap hierarchy UI. |
| Minimum press duration | 0.3 s | Lower for snappier fires, raise to avoid accidental triggers. |
| **Choose apps…** | — | Auto-fetched app picker. Toggle per app. |
| Raw bundle allowlist | — | Comma-separated bundle IDs. Advanced override. |
| Class filter | — | Comma-separated class-name substrings. Blank = any class. |

Changes apply live via a Darwin notification (`com.wardil.layerkill/prefs-changed`) — no respring.

## 🔬 How it works

```mermaid
flowchart LR
    A[UIWindow.makeKeyAndVisible] -->|%hook| B[Install 3 gestures]
    B --> C[UILongPressGestureRecognizer<br/>2 fingers · 0.3s]
    B --> D[UITapGestureRecognizer<br/>2 fingers · 3 taps]
    B --> E[UITapGestureRecognizer<br/>3 fingers · 1 tap]

    C -->|fires| F[hitTest at avg<br/>gesture point]
    F --> G[Walk up superview<br/>chain]
    G --> H{Container<br/>found?}
    H -->|yes| I[Pick nearest<br/>UIScrollView / UITextView /<br/>UIViewController root view]
    H -->|no| J[Use hit view itself]
    I --> K[Present UIAlertController<br/>with layer description]
    J --> K
    K --> L{User choice}
    L -->|Remove| M[removeFromSuperview]
    L -->|Send to Last| N[sendSubviewToBack +<br/>layer.zPosition = -∞]
    L -->|Hide| O[view.hidden = !hidden]
    L -->|Close App| P[exit 0]
    M --> Q[Push to undo stack]
    N --> Q
    O --> Q
```

## 🧪 Demo app

The companion [`demo/`](demo) folder is a complete Xcode project — **LayerKillDemo** — with **34 popup types** across six sections. Open [`demo/LayerKillDemo.xcodeproj`](demo/LayerKillDemo.xcodeproj), pick your team, ⌘R, then add `com.wardil.LayerKillDemo` to the LayerKill allowlist.

<details>
<summary>📋 <b>All 34 demo rows</b></summary>

**UIAlertController variants** — simple · destructive · action sheet · with text field · many actions
**Custom popups / sheets** — centered card · bottom sheet · top banner · bottom toast · side drawer
**Content views in a popup** — UITextView · UIScrollView · UITableView · UICollectionView · UIStackView · UIVisualEffectView blur · WKWebView · UIImageView · UIPickerView · UIDatePicker
**Overlays & loaders** — activity spinner · UIProgressView · full-screen blocking loader · drop-shadow card · **screen-mirroring warning**
**RASP / security popups** — 🚨 jailbreak detected · 🚨 screen recording · 🚨 debugger attached · 🚨 session expired · 🚨 transaction blocked
**Container-controller modals** — full-screen · UINavigationController with push · UITabBarController with 3 tabs · UIKit page-sheet with iOS 15 detents

</details>

## 🛠️ Build from source

> [!NOTE]
> Requires [Theos](https://theos.dev/docs/installation) with an iPhoneOS SDK in `$THEOS/sdks/`. Tested on macOS 15 with iPhoneOS 16.5.sdk.

```bash
git clone https://github.com/aiwin-siby/LayerKill.git
cd LayerKill
./build.sh                                    # randomised dylib name per build
LK_DYLIB_NAME=libSystemUIShim ./build.sh      # pin a specific base name
```

Outputs land in `build/`:

- `*_iphoneos-arm64-rootless.deb`
- `*_iphoneos-arm-rootful.deb`
- `<name>.dylib` (fat arm64 + arm64e, for TrollStore)
- `<name>.plist`

## 🙋 FAQ

<details>
<summary><b>Does this bypass SSL pinning?</b></summary>

Not directly. LayerKill removes the UI that *tells the user their pinning was bypassed*. The actual bypass comes from tools like `objection`, `Frida` + `SSLKillSwitch`, or a Burp CA profile. LayerKill is the part that silences the RASP's "we saw you" popup after the bypass fires.

</details>

<details>
<summary><b>Will this stop the RASP from killing the process?</b></summary>

**No — and that's the whole point.** If the RASP actually terminates the process from a non-UI thread the moment it detects a bypass, LayerKill cannot help the attacker. If it only *tries* by showing a modal and expecting the user to tap Close, that's a suggestion, and LayerKill deletes it. This project is the fitness test for the difference.

</details>

<details>
<summary><b>Why randomise the dylib name?</b></summary>

Built by **[Wardil](https://github.com/aiwin-siby)** (Aiwin Siby)

</details>

<details>
<summary><b>Can LayerKill remove the whole app's UI by accident?</b></summary>

No. The guard in `applyMode:toView:` skips removal if the target is any window's root view — Remove downgrades to Hide so the app stays interactive and the gestures keep firing. The `UIWindow` itself is never touched.

</details>

<details>
<summary><b>Does it work on iOS 17 / 18 / 26?</b></summary>

The deployment target is iOS 15.0 and the hooks only touch stable `UIWindow` / `UIGestureRecognizer` / `UIView` APIs, so yes. Tested most recently against iPhoneOS 26.2 SDK's Simulator target for the demo app, and on-device with the dylib running under `libSubstrate` on current jailbreaks.

</details>

<details>
<summary><b>How do I test this in CI without a jailbroken device?</b></summary>

Use the companion [LayerKillDemo](demo) app plus the `.dylib` injected through TrollStore / Sideloadly. No jailbreak, no provisioning gymnastics beyond re-signing the IPA.

</details>

<details>
<summary><b>How is this different from Flex 3?</b></summary>

Flex 3 is an exploration tool — a UI for browsing and patching anything. LayerKill is a single-purpose scalpel: one gesture, one action, no floating UI, no persistent toolbar. Think of it as the thing you reach for when Flex's whole UI *is* what you want to make disappear.

</details>

## 🗺️ Roadmap

- [x] 0.0.4 — Action sheet, hierarchy browser, undo, auto-fetched app picker, dylib-name randomisation
- [ ] 0.0.5 — iOS 26 / Liquid Glass UI compatibility pass
- [ ] 0.0.6 — Kill-by-class rule engine (auto-remove on sight)
- [ ] 0.0.7 — Export / import rule sets between devices
- [ ] 0.1.0 — macOS Catalyst + iPad multi-window parity

## 🤝 Contributing

PRs welcome. See [CONTRIBUTING.md](CONTRIBUTING.md). For security issues, see [SECURITY.md](SECURITY.md).

## 📈 Star history

<a href="https://www.star-history.com/#aiwin-siby/LayerKill&Timeline">
  <picture>
    <source media="(prefers-color-scheme: dark)"  srcset="https://api.star-history.com/svg?repos=aiwin-siby/LayerKill&type=Timeline&theme=dark"/>
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=aiwin-siby/LayerKill&type=Timeline"/>
    <img alt="Star history chart" src="https://api.star-history.com/svg?repos=aiwin-siby/LayerKill&type=Timeline"/>
  </picture>
</a>

## 📄 License

[MIT](LICENSE) — with an intended-use clause. For responsible-use red-team / RASP evaluation only.

## 🙏 Credits

Built by **[Wardil](https://github.com/aiwin-siby)** (Aiwin Siby).

<p align="center">
  <a href="https://github.com/aiwin-siby/LayerKill/releases/latest"><img src="https://img.shields.io/badge/⬇️-Download%20v0.0.4-DB2777?style=for-the-badge" alt="Download"/></a>
  &nbsp;
  <a href="https://github.com/aiwin-siby/LayerKill/issues/new?template=rasp_bypass_report.yml"><img src="https://img.shields.io/badge/🐛-Report%20a%20bypass-7C3AED?style=for-the-badge" alt="Report bypass"/></a>
  &nbsp;
  <a href="https://github.com/aiwin-siby/LayerKill/discussions"><img src="https://img.shields.io/badge/💬-Discussions-22D3EE?style=for-the-badge" alt="Discussions"/></a>
</p>

<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:DB2777,50:7C3AED,100:0B1220&height=100&section=footer" width="100%"/>
</p>
