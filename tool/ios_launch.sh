#!/bin/bash
set -euo pipefail
app=build/ios/iphonesimulator/Runner.app
bundle=com.ceystudios.fasttrack
sim() { xcrun simctl "$1" "$DEVICE" "${@:2}"; }
mkdir -p launch-results
plutil -extract UIApplicationSceneManifest xml1 -o - "$app/Info.plist"
plutil -extract DTSDKName raw "$app/Info.plist"
sim boot
sim bootstatus -b
trap 'sim shutdown || true' EXIT
# Keep the code identical and remove only the scene on a disposable copy.
legacy="$RUNNER_TEMP/Legacy.app"
ditto "$app" "$legacy"
plutil -remove UIApplicationSceneManifest "$legacy/Info.plist"
codesign --force --sign - "$legacy"
sim install "$legacy"
sim launch "$bundle" || true
sleep 10
sim io screenshot launch-results/control.png
sim spawn log show --last 30s --style compact --predicate 'process == "Runner"' 2>/dev/null | grep -Ei 'UIScene|uncaught exception|assertion failure|terminating app' | tail -10 || true
sim terminate "$bundle" || true
sim uninstall "$bundle"
sim install "$app"
for pass in first restart second-restart; do
  result=$(sim launch "$bundle" -AppleLanguages '(en)' -AppleLocale en_US)
  echo "$pass $result"
  pid=${result##*: }
  sleep 18
  sim io screenshot "launch-results/$pass.png"
  if ! kill -0 "$pid" 2>/dev/null; then
    sim spawn log show --last 30s --style compact --predicate 'process == "Runner"' 2>/dev/null | grep -Ei 'UIScene|exception|assertion|terminating|fatal' | tail -15 || true
    exit 1
  fi
  sim terminate "$bundle"
  sleep 2
done
