#!/usr/bin/env bash
# Build all Pure Seeded Omega (OM-2) binaries for omega-halo:
#   - omega-halo-{a64linux,x86linux,macos}        (Droid Realm OMPR01 + OMHLV1 + OMEN01 Join/Earn/Status + WAIST CLI)
#   - omega-halo-omsd-{a64linux,x86linux,macos}   (Signed Binary OMSD01 Sovereign Seed Directory Tool)
#   - omega-halo-enroll-{a64linux,x86linux}       (OMEN01 Framed TCP :19432 Admission Droid Server)
#   - omega-halo-syncd-{a64linux,x86linux}        (Atomic Monotonic-Quarantine Lease Projector & Sync Daemon)
#   - omega-halo-exit-{a64linux,x86linux}         (OMTN01-MUX Exit + SMTP block + Turing Reserve Gatekeeper)
#   - omega-halo-client-{a64linux,x86linux,macos} (OMTN01-MUX Encrypted SOCKS5 Client)
#   - omega-halo-pool-{a64linux,x86linux,macos}   (Lean 4-verified Multi-Node Telemetry Pool Router)
#   - omega-halo-menubar-macos                    (Native Apple Silicon AppKit Menu Bar App)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OMC="${OMC:-$HOME/workspace/p2126/bin/omc}"
if [ ! -x "$OMC" ]; then
  OMC="${HOME}/omega-mv/seed/out/omc"
fi
NG_BIN="${NG_BIN:-$HOME/workspace/p2126/bin/ng}"
TARGET="${1:-all}"

if [ ! -x "$OMC" ]; then
  echo "error: pinned omc not found at $OMC" >&2
  exit 1
fi

mkdir -p "$ROOT/bin"

CRYPTO=(
  "$ROOT/src/crypto/sha256.om"
  "$ROOT/src/crypto/sha512.om"
  "$ROOT/src/crypto/ed25519.om"
  "$ROOT/src/crypto/ed_sign.om"
  "$ROOT/src/crypto/chacha.om"
  "$ROOT/src/crypto/x25519.om"
)

build_linux_pair() {
  local NAME="$1"
  shift
  for ARCH in a64linux x86linux; do
    local HDR="om2"
    if [ "$ARCH" = "x86linux" ]; then
      HDR="target x86linux\nom2"
    fi
    {
      printf "${HDR}\n"
      cat "$@"
    } | "$OMC" > "$ROOT/bin/${NAME}-${ARCH}.tmp"
    chmod 0755 "$ROOT/bin/${NAME}-${ARCH}.tmp"
    mv -f "$ROOT/bin/${NAME}-${ARCH}.tmp" "$ROOT/bin/${NAME}-${ARCH}"
  done
}

build_macos_bin() {
  local NAME="$1"
  shift
  local OUT="$ROOT/bin/${NAME}"
  if {
    printf 'target a64macos\nom2\n'
    cat "$@"
  } | "$OMC" > "${OUT}.tmp" 2>/dev/null && [ -s "${OUT}.tmp" ]; then
    chmod 0755 "${OUT}.tmp"
    mv -f "${OUT}.tmp" "$OUT"
  else
    rm -f "${OUT}.tmp"
    if [ ! -x "$NG_BIN" ]; then
      echo "error: target a64macos failed and NG_BIN not found at $NG_BIN" >&2
      exit 1
    fi
    local SRC_TMP
    SRC_TMP="$(mktemp "/tmp/${NAME}.XXXXXX.om")"
    {
      printf 'target macos\nom2\n'
      cat "$@"
    } > "$SRC_TMP"
    { printf '@ng front-ir\n'; cat "$SRC_TMP"; } | "$NG_BIN" > "${SRC_TMP}.ir"
    { printf '@ng opt\n'; cat "${SRC_TMP}.ir"; } | "$NG_BIN" > "${SRC_TMP}.opt.ir"
    { printf '@ng a64 macho\n'; cat "${SRC_TMP}.opt.ir"; } | "$NG_BIN" > "${OUT}.tmp"
    rm -f "$SRC_TMP" "${SRC_TMP}.ir" "${SRC_TMP}.opt.ir"
    chmod 0755 "${OUT}.tmp"
    mv -f "${OUT}.tmp" "$OUT"
  fi
  if [ "$(uname -s)" = "Darwin" ] && command -v codesign >/dev/null 2>&1; then
    codesign --force --sign - "$OUT" >/dev/null
  fi
}

if [ "$TARGET" = "all" ] || [ "$TARGET" = "linux" ] || [ "$TARGET" = "ctl" ]; then
  echo "Building omega-halo CLI (a64linux + x86linux)..."
  build_linux_pair omega-halo "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_policy_core.om" "$ROOT/src/halo_enroll_policy.om" \
    "$ROOT/src/halo_science_shard.om" "$ROOT/src/halo_client_join.om" "$ROOT/src/halo_ctl.om"

  echo "Building omega-halo-omsd directory tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-omsd "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" "$ROOT/src/halo_omsd.om"
fi

if [ "$TARGET" = "all" ] || [ "$TARGET" = "linux" ] || [ "$TARGET" = "server" ]; then
  echo "Building omega-halo-exit server (a64linux + x86linux)..."
  build_linux_pair omega-halo-exit "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" "$ROOT/src/proto.om" "$ROOT/src/dns_linux.om" \
    "$ROOT/src/halo_policy_core.om" "$ROOT/src/halo_gatekeeper.om" "$ROOT/src/halo_exit_server.om"

  echo "Building omega-halo-enroll server (a64linux + x86linux)..."
  build_linux_pair omega-halo-enroll "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_policy_core.om" "$ROOT/src/halo_enroll_policy.om" \
    "$ROOT/src/halo_science_shard.om" "$ROOT/src/halo_enroll_server.om"

  echo "Building omega-halo-syncd projector (a64linux + x86linux)..."
  build_linux_pair omega-halo-syncd \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_enroll_policy.om" "$ROOT/src/halo_syncd.om"
fi

if [ "$TARGET" = "all" ] || [ "$TARGET" = "linux" ] || [ "$TARGET" = "client" ]; then
  echo "Building omega-halo-client (a64linux + x86linux)..."
  build_linux_pair omega-halo-client "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" "$ROOT/src/proto_client.om" "$ROOT/src/exit_client_linux.om"

  echo "Building omega-halo-pool (a64linux + x86linux)..."
  build_linux_pair omega-halo-pool \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" "$ROOT/src/exit_pool_core.om" "$ROOT/src/exit_pool_linux.om"
fi

if [ "$TARGET" = "all" ] || [ "$TARGET" = "macos" ]; then
  echo "Building omega-halo-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-macos "${CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_policy_core.om" "$ROOT/src/halo_enroll_policy.om" \
    "$ROOT/src/halo_science_shard.om" "$ROOT/src/halo_client_join.om" "$ROOT/src/halo_ctl.om"

  echo "Building omega-halo-omsd-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-omsd-macos "${CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_omsd.om"

  echo "Building omega-halo-client-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-client-macos "${CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/proto_client.om" "$ROOT/src/exit_client_macos.om"

  echo "Building omega-halo-pool-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-pool-macos \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/exit_pool_macos.om"

  if [ -f "$ROOT/src/halo_menubar_macos.om" ]; then
    echo "Building omega-halo-menubar-macos (a64macos Mach-O AppKit)..."
    build_macos_bin omega-halo-menubar-macos "$ROOT/src/halo_menubar_macos.om"
  fi
fi

(
  cd "$ROOT/bin"
  shasum -a 256 omega-halo* | sort -k2 > SHA256SUMS.txt
)
ls -lh "$ROOT/bin/"
cat "$ROOT/bin/SHA256SUMS.txt"
