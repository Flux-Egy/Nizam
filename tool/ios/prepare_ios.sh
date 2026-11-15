#!/usr/bin/env bash
# Prepares the iOS project on a Mac (GitHub's macOS runner, or yours):
#   1. creates ios/ with `flutter create` if it is not there yet (existing
#      files are never overwritten),
#   2. sets the app name, languages and the permission texts iOS shows,
#   3. fills the app icon set from tool/ios/app_icon_1024.png.
# Run from the repository root: bash tool/ios/prepare_ios.sh
set -euo pipefail

if [ ! -f ios/Runner/Info.plist ]; then
  flutter create --platforms=ios --org com.fluxegy --project-name nizam .
fi

plist=ios/Runner/Info.plist
set_key() { # key type value
  /usr/libexec/PlistBuddy -c "Set :$1 $3" "$plist" 2>/dev/null ||
    /usr/libexec/PlistBuddy -c "Add :$1 $2 $3" "$plist"
}
set_key CFBundleDisplayName string "Nizam"
set_key CFBundleDevelopmentRegion string "ar"
/usr/libexec/PlistBuddy -c "Delete :CFBundleLocalizations" "$plist" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :CFBundleLocalizations array" "$plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleLocalizations:0 string ar" "$plist"
/usr/libexec/PlistBuddy -c "Add :CFBundleLocalizations:1 string en" "$plist"
set_key NSLocationWhenInUseUsageDescription string \
  "Nizam uses your location once to calculate prayer times and the Qibla direction. It stays on your phone."

# App icon: resize the master to every size the icon set lists.
icons=ios/Runner/Assets.xcassets/AppIcon.appiconset
for png in "$icons"/*.png; do
  size=$(sips -g pixelWidth "$png" | awk '/pixelWidth/ {print $2}')
  sips -z "$size" "$size" tool/ios/app_icon_1024.png --out "$png" >/dev/null
done
echo "iOS project ready."
