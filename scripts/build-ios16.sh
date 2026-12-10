#!/bin/zsh
set -eu
cd "${0:A:h:h}"
# SwiftSMB pins this fork's libsmb2 revision through the historical repository URL.
export GIT_CONFIG_COUNT=1
export GIT_CONFIG_KEY_0=url.https://github.com/RuiNelson/libsmb2-SwiftSMB.git.insteadOf
export GIT_CONFIG_VALUE_0=https://github.com/RuiNelson/libsmb2.git
exec xcodebuild -project mankai.xcodeproj -scheme mankai -configuration Release \
  -destination 'generic/platform=iOS' -derivedDataPath build/Derived -scmProvider system \
  -disableAutomaticPackageResolution -skipPackageUpdates -skipPackagePluginValidation -skipMacroValidation \
  DEVELOPMENT_TEAM=62T7VQ783N MANKAI_BUNDLE_ID=app.mankai.iosmini62t7 "$@" build
