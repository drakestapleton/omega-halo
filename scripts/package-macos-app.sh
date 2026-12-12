#!/usr/bin/env bash
# Package native Pure-OM-2 Apple Silicon Omega Halo.app bundle (zero signing fees, ad-hoc codesigned).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-$HOME/Applications/Omega Halo.app}"
BIN="$ROOT/bin/omega-halo-menubar-macos"
[ -x "$BIN" ] || { echo "Missing $BIN (run scripts/build.sh macos first)" >&2; exit 1; }

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp -f "$BIN" "$APP/Contents/MacOS/omega-halo-menubar-macos"
chmod 0755 "$APP/Contents/MacOS/omega-halo-menubar-macos"

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key>
  <string>Omega Halo</string>
  <key>CFBundleDisplayName</key>
  <string>Omega Halo</string>
  <key>CFBundleIdentifier</key>
  <string>io.interplane.omega-halo</string>
  <key>CFBundleVersion</key>
  <string>1.0.0</string>
  <key>CFBundleShortVersionString</key>
  <string>1.0.0</string>
  <key>CFBundleExecutable</key>
  <string>omega-halo-menubar-macos</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>LSUIElement</key>
  <true/>
</dict>
</plist>
EOF

if [ "$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$APP" >/dev/null
fi
echo "Packaged native Pure-OM-2 bundle: $APP"
