# Security Policy

LayerKill is itself a security-research tool. If **LayerKill** has a vulnerability (crash, memory corruption, prefs tampering by another process, anything that could be weaponized *against* someone who installed LayerKill), please report it privately.

## Reporting a vulnerability

Please use **[GitHub Security Advisories](https://github.com/aiwin-siby/LayerKill/security/advisories/new)** to open a private report. I will acknowledge within **72 hours** and aim to ship a fix in the next release.

Do **not** file a public issue or discuss the vulnerability in public before the fix ships.

If GitHub Security Advisories is not accessible to you, email **aiwinsiby02@gmail.com** with `[LayerKill security]` in the subject line and a PGP-encrypted body if possible.

## Scope

**In scope:**
- Memory safety bugs in `Tweak.x` or the Preferences bundle
- Prefs file tampering that could escalate privileges on the host device
- Gesture handling that unexpectedly crashes host apps
- Build artifacts that behave differently from the source

**Out of scope:**
- Reports that *LayerKill works as designed* — i.e., that it can remove a UI layer from a running app. That is literally the entire point of the project. Please see the README's "Why" section and `SECURITY.md` in the RASP product you're evaluating.
- Reports about third-party RASP products LayerKill was used to test. Those belong with the RASP vendor, not here.
- Reports about using LayerKill on an app you do not own or are not authorized to test. Those are reports about *you*.

## Responsible use

LayerKill is for **authorized** red-team / RASP evaluation only. Using it against a production app or service you do not own or have explicit written permission to test is almost certainly a violation of that service's terms, and in most jurisdictions is illegal.

The MIT License grants you the right to use the software. It does not grant you the right to use it to break the law.

## Supported versions

| Version | Supported |
| :-- | :--: |
| 0.0.4 | ✅ |
| < 0.0.4 | ❌ |

Only the latest tagged release is supported.
