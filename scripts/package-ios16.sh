#!/bin/zsh
set -eu
cd "${0:A:h:h}"
app=build/Derived/Build/Products/Release-iphoneos/mankai.app
codesign --verify --deep --strict "$app"
for component in "$app" "$app/PlugIns/mankaiThumbnail.appex"; do
  test "$(plutil -extract MinimumOSVersion raw -o - "$component/Info.plist")" = 16.0
done
version=$(plutil -extract CFBundleShortVersionString raw -o - "$app/Info.plist")
output="build/Mankai-${version}-iOS16.ipa"
stage=$(mktemp -d "$PWD/build/package.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/Payload"
ditto "$app" "$stage/Payload/mankai.app"
(cd "$stage" && /usr/bin/zip -qry package.ipa Payload)
unzip -tq "$stage/package.ipa"
mv "$stage/package.ipa" "$output"
print -r -- "$output"
