# Dopamine for iPhone 11 (iPhone12,1), iOS 27.2.1 (24B156)

> [!WARNING]
> This iPhone 11 support is experimental and is not an official Dopamine
> release. Everyone should wait for official Dopamine support and release.

## Compatibility

| Device | iOS version | Build |
| --- | --- | --- |
| iPhone 11 (`iPhone12,1`, A13) | 27.2.1 | `24B156` |

The iOS 27.2 build `24B119` is not documented as supported for `iPhone12,1`.
The profile and build changes below target `24B156` only.

## Tweak injection

Start the jailbreak with tweak injection **disabled**. Enable tweak injection
only after the jailbreak is active. Starting the jailbreak with injection
enabled is unsupported on this experimental device/build combination and can
panic the device. After enabling injection, the app offers a userspace reboot;
the setting takes effect on the next userspace startup.

### Why the order matters

`DOJailbreaker.runWithError` reads `tweakInjectionEnabled` (defaulting to
enabled). When disabled, it creates `/var/jb/basebin/.safe_mode` before calling
`injectLaunchdHook`. On an already jailbroken device, changing the setting
creates or removes that marker; the settings UI offers a userspace reboot.

With tweaks enabled during the first jailbreak startup, tweak loading is
permitted at this early transition. This path is unsupported for the
experimental iPhone 11 configuration and is associated with the reported
panic. The `launchdhook`/ElleKit runtime components are supplied by the
bootstrap and their panic trigger is not present in this source tree; no panic
log is included here. The code supports the startup-order explanation and
workaround, but does not identify a specific kernel panic or prove a lower-level
ElleKit defect.

## Device profile

The build uses the exact `iphone12,1-24B156` Terminus profile in
`Application/Dopamine/Exploits/Terminus/krw/target_profile.m`. That profile has
its own kernel addresses and H12 carrier templates; it must not use the
iPhone12,3 profile. The app's Terminus device allowlist already includes
iPhone12,1.

Momentarius selects the A13 protected-TTBR alias route for this exact target.
The live `cpuTTEP` comes from the selected jailbreak profile; the implementation
does not copy iPhone12,3's kernel addresses.

The checked-in iPhone12,1 profile is for build `24B156` only. Do not use it on
`24B119`; the special `24B119` profile alias in the code is limited to
iPhone12,3.

## Build

```sh
THEOS=/path/to/theos IDENTITY=<codesign identity> PROFILE=/path/embedded.mobileprovision \
TEAM=<team id> scripts/build-iphone12-1.sh
```

Needs Xcode with the iOS 27 SDK, Theos, `ldid`, `dpkg-deb`, the `trustcache`
tool on `PATH`, and the two Procursus bootstrap archives in
`Application/Dopamine/Resources/` (`bootstrap_1800.tar.zst`,
`bootstrap_1900.tar.zst`). Output is `release/Dopamine.app`.

Install with:

```sh
xcrun devicectl device install app --device <UDID> --timeout 120 release/Dopamine.app
```
