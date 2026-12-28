# Dopamine for iPhone 11 (iPhone12,1), iOS 27.2.1 (24B156)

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
