#!/usr/bin/env bash
# Package native Pure-OM-2 Apple Silicon Omega Halo.app bundle (zero signing fees, ad-hoc codesigned).
# Bundles menu bar binary + controller script + halo.waist.tsv + all 19 macOS companion binaries
# inside Contents/Resources/ with verified Resources/BUNDLE_SHA256SUMS.txt.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${1:-$HOME/Applications/Omega Halo.app}"
BIN="$ROOT/bin/omega-halo-menubar-macos"
CTL="$ROOT/scripts/omega-halo-ctl"
WAIST="$ROOT/halo.waist.tsv"
COMPANIONS=(
  omega-halo-macos
  omega-halo-omsd-macos
  omega-halo-client-macos
  omega-halo-pool-macos
  omega-halo-stripe-macos
  omega-halo-crdt-macos
  omega-halo-wormhole-macos
  omega-halo-router-macos
  omega-halo-pq-macos
  omega-halo-zk-macos
  omega-halo-ircache-macos
  omega-halo-l3-macos
  omega-halo-p2p-macos
  omega-halo-grid-macos
  omega-halo-infer-macos
  omega-halo-repl-macos
  omega-halo-upgrade-macos
  omega-halo-dtn-macos
  omega-halo-seed-macos
)

if command -v shasum >/dev/null 2>&1; then
  SHA_CMD=(shasum -a 256)
elif command -v sha256sum >/dev/null 2>&1; then
  SHA_CMD=(sha256sum)
else
  echo "Missing required SHA-256 tool (shasum or sha256sum)" >&2
  exit 1
fi

[ -x "$BIN" ] || { echo "Missing $BIN (run scripts/build.sh macos first)" >&2; exit 1; }
[ -x "$CTL" ] || { echo "Missing executable $CTL" >&2; exit 1; }
[ -f "$WAIST" ] || { echo "Missing required manifest $WAIST" >&2; exit 1; }
for c in "${COMPANIONS[@]}"; do
  [ -x "$ROOT/bin/$c" ] || { echo "Missing $ROOT/bin/$c (run scripts/build.sh macos first)" >&2; exit 1; }
done

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/bin"
cp -f "$BIN" "$APP/Contents/MacOS/omega-halo-menubar-macos"
chmod 0755 "$APP/Contents/MacOS/omega-halo-menubar-macos"

cp -f "$CTL" "$APP/Contents/Resources/omega-halo-ctl"
chmod 0755 "$APP/Contents/Resources/omega-halo-ctl"

cp -f "$WAIST" "$APP/Contents/Resources/halo.waist.tsv"
chmod 0644 "$APP/Contents/Resources/halo.waist.tsv"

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

# On Darwin, ad-hoc sign inner companion binaries BEFORE computing BUNDLE_SHA256SUMS.txt,
# then sign the outer bundle without --deep so BUNDLE_SHA256SUMS.txt stays valid AND sealed.
if [ "$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
  for c in "${COMPANIONS[@]}"; do
    codesign --force --sign - "$APP/Contents/Resources/bin/$c" >/dev/null
  done
fi

(
  cd "$APP/Contents/Resources"
  "${SHA_CMD[@]}" \
    omega-halo-ctl \
    halo.waist.tsv \
    bin/omega-halo-macos \
    bin/omega-halo-omsd-macos \
    bin/omega-halo-client-macos \
    bin/omega-halo-pool-macos \
    bin/omega-halo-stripe-macos \
    bin/omega-halo-crdt-macos \
    bin/omega-halo-wormhole-macos \
    bin/omega-halo-router-macos \
    bin/omega-halo-pq-macos \
    bin/omega-halo-zk-macos \
    bin/omega-halo-ircache-macos \
    bin/omega-halo-l3-macos \
    bin/omega-halo-p2p-macos \
    bin/omega-halo-grid-macos \
    bin/omega-halo-infer-macos \
    bin/omega-halo-repl-macos \
    bin/omega-halo-upgrade-macos \
    bin/omega-halo-dtn-macos \
    bin/omega-halo-seed-macos | sort -k2 > BUNDLE_SHA256SUMS.txt
  "${SHA_CMD[@]}" -c BUNDLE_SHA256SUMS.txt
)

if [ "$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - "$APP" >/dev/null
  codesign --verify --deep --strict "$APP"
  (
    cd "$APP/Contents/Resources"
    "${SHA_CMD[@]}" -c BUNDLE_SHA256SUMS.txt >/dev/null
  )
fi
echo "Packaged native Pure-OM-2 bundle (menubar + controller + halo.waist.tsv + 19 macOS binaries + BUNDLE_SHA256SUMS.txt): $APP"
