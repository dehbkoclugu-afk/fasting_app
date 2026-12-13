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
sim install "$app"
sleep 35
sim io screenshot launch-results/home.png
failed=0
for pass in first restart second-restart; do
  result=$(sim launch --stdout="$RUNNER_TEMP/$pass.out" --stderr="$RUNNER_TEMP/$pass.err" "$bundle" -AppleLanguages '(en)' -AppleLocale en_US)
  echo "$pass $result"
  pid=${result##*: }
  for frame in a b c; do
    sleep 22
    sim io screenshot "launch-results/$pass-$frame.png"
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "Exited during $pass-$frame"
      failed=1
      break
    fi
  done
  grep -Eih 'exception|failed assertion|terminating app|fatal error|UIScene lifecycle|error:flutter|unhandled' "$RUNNER_TEMP/$pass.out" "$RUNNER_TEMP/$pass.err" | cut -c1-280 | head -10 || true
  sim terminate "$bundle" || true
  sleep 12
  sim io screenshot "launch-results/$pass-home.png"
done
exit "$failed"
