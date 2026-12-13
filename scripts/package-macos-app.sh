#!/usr/bin/env bash
# Package native Pure-OM-2 Apple Silicon Omega Halo.app bundle (zero signing fees, ad-hoc codesigned).
# Bundles menu bar binary + controller script + all 4 macOS companion binaries inside Contents/Resources/.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-$HOME/Applications/Omega Halo.app}"
BIN="$ROOT/bin/omega-halo-menubar-macos"
CTL="$ROOT/scripts/omega-halo-ctl"
COMPANIONS=(
  omega-halo-macos
  omega-halo-omsd-macos
  omega-halo-client-macos
  omega-halo-pool-macos
)

[ -x "$BIN" ] || { echo "Missing $BIN (run scripts/build.sh macos first)" >&2; exit 1; }
[ -x "$CTL" ] || { echo "Missing executable $CTL" >&2; exit 1; }
for c in "${COMPANIONS[@]}"; do
  [ -x "$ROOT/bin/$c" ] || { echo "Missing $ROOT/bin/$c (run scripts/build.sh macos first)" >&2; exit 1; }
done

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/bin"
cp -f "$BIN" "$APP/Contents/MacOS/omega-halo-menubar-macos"
chmod 0755 "$APP/Contents/MacOS/omega-halo-menubar-macos"

cp -f "$CTL" "$APP/Contents/Resources/omega-halo-ctl"
chmod 0755 "$APP/Contents/Resources/omega-halo-ctl"

for c in "${COMPANIONS[@]}"; do
  cp -f "$ROOT/bin/$c" "$APP/Contents/Resources/bin/$c"
  chmod 0755 "$APP/Contents/Resources/bin/$c"
done
if [ -f "$ROOT/bin/SHA256SUMS.txt" ]; then
  cp -f "$ROOT/bin/SHA256SUMS.txt" "$APP/Contents/Resources/bin/SHA256SUMS.txt"
fi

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
  codesign --verify --deep --strict "$APP"
fi
echo "Packaged native Pure-OM-2 bundle (menubar + controller + 4 macOS binaries): $APP"
