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
sim uninstall "$bundle" 2>/dev/null || true
sim install "$app"
sleep 35
sim io screenshot launch-results/home.png
failed=0
for pass in first restart second-restart; do
  result=$(sim launch "$bundle" -AppleLanguages '(en)' -AppleLocale en_US)
  echo "$pass $result"
  pid=${result##*: }
  for frame in a b c; do
    if [[ $frame == a ]]; then sleep 8; else sleep 22; fi
    sim io screenshot "launch-results/$pass-$frame.png"
    if [[ "$frame" == c && $(stat -f%z "launch-results/$pass-$frame.png") -lt 300000 ]]; then
      echo "Check for blank or stuck splash screen"
      failed=1
    fi
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "Exited during $pass-$frame"
      failed=1
      break
    fi
  done
  if [[ $failed == 1 || $pass == first ]]; then
    sim spawn log show --last 150s --style compact --predicate 'process == "Runner"' 2>/dev/null | grep -Eih 'Welcome art|error:|exception|failed assertion|terminating app|fatal error|UIScene lifecycle|error:flutter|unhandled' | cut -c1-280 | head -20 || true
  fi
  echo "Checked $pass"
  sim terminate "$bundle" || true
  sleep 12
  sim io screenshot "launch-results/$pass-home.png"
done
exit "$failed"
