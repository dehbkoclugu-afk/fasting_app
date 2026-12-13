#!/bin/bash
set -euo pipefail
app=build/ios/iphonesimulator/Runner.app
bundle=com.ceystudios.fasttrack
sim() { xcrun simctl "$1" "$DEVICE" "${@:2}"; }
mkdir -p launch-results
plutil -extract UIApplicationSceneManifest xml1 -o - "$app/Info.plist"
plutil -extract DTSDKName raw "$app/Info.plist"
echo "Using booted $DEVICE"
trap 'sim shutdown || true' EXIT
# Keep the code identical and remove only the scene on a disposable copy.
legacy="$RUNNER_TEMP/Legacy.app"
ditto "$app" "$legacy"
plutil -remove UIApplicationSceneManifest "$legacy/Info.plist"
codesign --force --sign - "$legacy"
sim install "$legacy"
sim launch "$bundle" || true
sleep 25
sim io screenshot launch-results/control.png
if sim terminate "$bundle"; then
  echo "Control still running"
else
  echo "Control already stopped"
fi
grep -ih 'UIScene' "$HOME"/Library/Logs/DiagnosticReports/Runner*.ips | cut -c1-350 | head -3 || true

sim uninstall "$bundle"
sim install "$app"

for pass in first restart second-restart; do
  result=$(sim launch "$bundle" -AppleLanguages '(en)' -AppleLocale en_US)
  echo "$pass $result"
  pid=${result##*: }
  sleep 40
  container=$(sim get_app_container "$bundle" data)
  if test -f "$container/tmp/frame.txt"; then
    cat "$container/tmp/frame.txt"
    echo
    mv "$container/tmp/frame.txt" "$RUNNER_TEMP/$pass.txt"
  fi
  if test -f "$container/tmp/frame.png"; then
    mv "$container/tmp/frame.png" "launch-results/$pass-flutter.png"
  fi
  sim io screenshot "launch-results/$pass.png"
  if ! kill -0 "$pid" 2>/dev/null; then
    sim spawn log show --last 25s --style compact --predicate 'process == "Runner"' 2>/dev/null | grep -Ei 'UIScene|exception|assertion|terminating|fatal' | tail -15 || true
    exit 1
  fi
  echo "Verified running: $pass"
  sim terminate "$bundle"
  sleep 12
  sim io screenshot "launch-results/$pass-home.png"
done
