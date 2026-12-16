#!/usr/bin/env bash
set -euo pipefail

xcframework="${1:?Pass the XCFramework directory}"
name="$(basename "$xcframework" .xcframework)"
for slice in ios-arm64 ios-arm64_x86_64-simulator; do
  plist="$xcframework/$slice/$name.framework/Info.plist"
  test -f "$plist"
  if [[ "$slice" == *simulator ]]; then
    platform=iPhoneSimulator
  else
    platform=iPhoneOS
  fi
  if ! /usr/libexec/PlistBuddy -c 'Print :MinimumOSVersion' "$plist" >/dev/null 2>&1; then
    /usr/bin/plutil -insert MinimumOSVersion -string 15.0 "$plist"
  fi
  if ! /usr/libexec/PlistBuddy -c 'Print :CFBundleSupportedPlatforms' "$plist" >/dev/null 2>&1; then
    /usr/bin/plutil -insert CFBundleSupportedPlatforms -json "[\"$platform\"]" "$plist"
  fi
done
