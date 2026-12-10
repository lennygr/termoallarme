#!/bin/bash
# Screenshot dal simulatore (usato dal workflow, gira su macOS).
# Uso: tools/screenshots.sh <UDID simulatore> <percorso TermoAllarme.app (Debug, simulatore)>
set -euo pipefail
UDID=$1
APP=$2
BID=com.leonardo.termoallarme
OUT=docs/screenshots

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charging --batteryLevel 80 \
  --cellularMode active --cellularBars 4 --wifiBars 3
xcrun simctl install "$UDID" "$APP"
mkdir -p "$OUT/it" "$OUT/en"

shot() {
  local name=$1; shift
  for lang in it en; do
    local locale=it_IT; [ "$lang" = en ] && locale=en_US
    xcrun simctl terminate "$UDID" "$BID" 2>/dev/null || true
    xcrun simctl launch "$UDID" "$BID" -AppleLanguages "($lang)" -AppleLocale "$locale" "$@" >/dev/null
    sleep 5
    xcrun simctl io "$UDID" screenshot "$OUT/$lang/$name.png" >/dev/null
    echo "$OUT/$lang/$name.png"
  done
}

shot 1-normale       -ScreenshotLevel normal   -ScreenshotSilent -ScreenshotCharging
shot 2-caldo         -ScreenshotLevel warm     -ScreenshotSilent -ScreenshotCharging
shot 3-molto-caldo   -ScreenshotLevel hot      -ScreenshotSilent -ScreenshotCharging
shot 4-critico       -ScreenshotLevel critical -ScreenshotSilent -ScreenshotCharging
shot 5-allarme       -ScreenshotLevel hot      -ScreenshotCharging
shot 6-impostazioni  -ScreenshotLevel normal   -ScreenshotSilent -ScreenshotSettings
xcrun simctl terminate "$UDID" "$BID" 2>/dev/null || true

# Icona dell'app come compilata nel bundle (stessa per entrambe le lingue).
sips -Z 256 App/Assets.xcassets/AppIcon.appiconset/icon.png --out "$OUT/icona.png" >/dev/null
