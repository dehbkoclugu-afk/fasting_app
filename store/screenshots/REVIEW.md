# Reproduction and review

From the repository root on Windows with PowerShell 7, run the following to rebuild the approved artwork and four contact sheets in build/lumi-store.

~~~powershell
pwsh -NoProfile -File store/screenshots/compose.ps1
~~~

The script uses the archived Flutter captures under sources, the six illustrations in art, Outfit ExtraBold and headlines.json. A vertical bar separates title lines. The third screen uses dark mode. The fourth preserves recipe order and the sixth uses the water tracker. All 24 PNGs and four sheets matched the approved files byte for byte on regeneration.

To capture the current Flutter UI independently with Flutter 3.38.10 and Windows fonts, run the following. This writes light and dark shots and basic preview frames to a separate directory. Review changes to the seed, date, fonts and layout before replacing any archived sources.

~~~powershell
$env:LUMI_STORE_SCREENSHOTS_DIR = Join-Path $PWD 'build/lumi-capture'
$env:LUMI_SCREENSHOT_LOCALES = 'en,tr'
try {
  flutter test --no-pub test/store_screenshots_test.dart
} finally {
  Remove-Item Env:LUMI_STORE_SCREENSHOTS_DIR, Env:LUMI_SCREENSHOT_LOCALES -ErrorAction SilentlyContinue
}
~~~

The Turkish titles on shots 2 and 5 use two lines. Check them when changing fonts. The approved scope covers EN and TR only. No other localized production sets were made. The store fallback is a separate listing setting.
