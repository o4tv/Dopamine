#!/bin/sh
# Build and sign Dopamine for the iPhone 11 (iPhone12,1) on iOS 27.2.1.
#
# Needs: Xcode with the iOS 27 SDK, Theos, ldid, dpkg-deb, and the trustcache
# tool on PATH. Signing needs a development identity and a provisioning
# profile that covers the bundle id.
#
#   THEOS=/path/to/theos IDENTITY=<sha1 or name> PROFILE=/path/embedded.mobileprovision \
#   TEAM=<team id> scripts/build-iphone12-1.sh
#
# Output: release/Dopamine.app
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
: "${THEOS:?set THEOS to your Theos checkout}"
: "${IDENTITY:?set IDENTITY to a codesign identity}"
: "${PROFILE:?set PROFILE to a provisioning profile}"
: "${TEAM:?set TEAM to your Apple team id}"
BUNDLE_ID=${BUNDLE_ID:-com.sijan.lab.dopamine24b156}
export THEOS BUILD_STANDALONE=0 NIGHTLY=0

command -v trustcache >/dev/null || { echo "trustcache is not on PATH" >&2; exit 1; }
for f in bootstrap_1800.tar.zst bootstrap_1900.tar.zst; do
	[ -f "$ROOT/Application/Dopamine/Resources/$f" ] || {
		echo "missing Application/Dopamine/Resources/$f (Procursus bootstrap)" >&2; exit 1; }
done

cd "$ROOT"
make -C BaseBin
make -C Packages
xcodebuild -project Application/Dopamine.xcodeproj -scheme Dopamine \
	-configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' \
	-derivedDataPath build/dd CODE_SIGNING_ALLOWED=NO build

APP="$ROOT/release/Dopamine.app"
rm -rf "$ROOT/release"
mkdir -p "$ROOT/release"
cp -R build/dd/Build/Products/Debug-iphoneos/Dopamine.app "$APP"
cmp -s BaseBin/basebin.tar "$APP/basebin.tar" || { echo "app does not carry the BaseBin just built" >&2; exit 1; }
cp "$PROFILE" "$APP/embedded.mobileprovision"
/usr/libexec/PlistBuddy -c "Set :CFBundleIdentifier $BUNDLE_ID" "$APP/Info.plist"

ENTS="$ROOT/build/entitlements.plist"
cat > "$ENTS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>application-identifier</key>
	<string>$TEAM.$BUNDLE_ID</string>
	<key>com.apple.developer.team-identifier</key>
	<string>$TEAM</string>
	<key>get-task-allow</key>
	<true/>
</dict>
</plist>
PLIST

# Inside out: loose dylibs, then frameworks deepest first, then the app.
find "$APP" -type f -name '*.dylib' -print | while IFS= read -r f; do
	codesign --force --sign "$IDENTITY" --timestamp=none "$f"
done
find "$APP" -type d -name '*.framework' -print | sort -r | while IFS= read -r f; do
	codesign --force --sign "$IDENTITY" --timestamp=none "$f"
done
codesign --force --sign "$IDENTITY" --timestamp=none --entitlements "$ENTS" "$APP"
codesign --verify --deep --strict "$APP"
echo "signed: $APP"
