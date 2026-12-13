#!/usr/bin/env bash
# Build all Pure Seeded Omega (OM-2) binaries for omega-halo:
#   - omega-halo-{a64linux,x86linux,macos}          (Droid Realm OMPR01 + OMHLV1 + OMEN01 + om:// URI + WAIST CLI)
#   - omega-halo-omsd-{a64linux,x86linux,macos}     (Signed Binary OMSD01 Sovereign Seed Directory Tool)
#   - omega-halo-enroll-{a64linux,x86linux}         (OMEN01 Framed TCP :19432 Admission Droid Server)
#   - omega-halo-syncd-{a64linux,x86linux}          (Atomic Monotonic-Quarantine Lease Projector & Sync Daemon)
#   - omega-halo-exit-{a64linux,x86linux}           (OMTN01-MUX Exit + SMTP block + Turing Reserve Gatekeeper)
#   - omega-halo-client-{a64linux,x86linux,macos}   (OMTN01-MUX Encrypted SOCKS5 Client)
#   - omega-halo-pool-{a64linux,x86linux,macos}     (Lean 4-verified Multi-Node Telemetry Pool Router)
#   - omega-halo-stripe-{a64linux,x86linux,macos}   (Systematic K-of-N GF(256) OMST01 Reed-Solomon Cell Codec)
#   - omega-halo-crdt-{a64linux,x86linux,macos}     (Confluent CRDT Lattice + 1-Strike Slash + 256B OMWQ01 Quorum)
#   - omega-halo-wormhole-{a64linux,x86linux,macos} (Personal OMPR01 Blind-Relay OMWH01 Wormhole)
#   - omega-halo-router-{a64linux,x86linux,macos}   (Autonomous Health, RTT & Role-Aware Racing Router)
#   - omega-halo-host-{a64linux,x86linux}           (1-Command Sovereign Community Cell Initializer & Status)
#   - omega-halo-pq-{a64linux,x86linux,macos}       (FIPS 202/203/204 Hybrid ML-KEM-1024+ML-DSA-65 + 192B OMDH01)
#   - omega-halo-zk-{a64linux,x86linux,macos}       (Decentralized F_p2 Goldilocks ZK-STARK Blind Nullifier OMZK01)
#   - omega-halo-ircache-{a64linux,x86linux,macos}  (Content-Addressed Portable OSC1IR OMIR01 Capsule & ISA Cache)
#   - omega-halo-l3-{a64linux,x86linux,macos}       (Zero-Root UDP & Optional TUN Encrypted OML301 Layer-3 Carrier)
#   - omega-halo-p2p-{a64linux,x86linux,macos}      (Mutual-OMPR01 OMP2P1 Direct P2P + K-of-N Fallback + L2 0x88B5)
#   - omega-halo-targets-{a64linux,x86linux}        ($0-Signing-Fee Cross-Substrate Win PE32+/Android/Aienux Emitter)
#   - omega-halo-grid-{a64linux,x86linux,macos}     (Verifiable Compute OMSW01 Dispatch, Conservation Settle & Scheduler)
#   - omega-halo-infer-{a64linux,x86linux,macos}    (Deterministic Inference OMIF01 Checkpoint & 1-Strike Spot-Audit)
#   - omega-halo-repl-{a64linux,x86linux,macos}     (Cortex-Disconnected Blind OMPT01 Mechanism Seal Verifier)
#   - omega-halo-upgrade-{a64linux,x86linux,macos}  (Timelocked Dual-Gate OMUP01 Upgrade, Veto & Pin Sovereignty)
#   - omega-halo-dtn-{a64linux,x86linux,macos}      (Encrypted Store-and-Forward 0600 OMDT01 DTN Sync Carrier)
#   - omega-halo-seed-{a64linux,x86linux,macos}     (Air-Gapped Zero-Lean Immortal Seed Sealer & Verifier)
#   - omega-halo-menubar-macos                      (Native Apple Silicon AppKit Menu Bar App)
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

ED_CRYPTO=(
  "$ROOT/src/crypto/sha256.om"
  "$ROOT/src/crypto/sha512.om"
  "$ROOT/src/crypto/ed25519.om"
  "$ROOT/src/crypto/ed_sign.om"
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
    "$ROOT/src/halo_crypto_policy.om" \
    "$ROOT/src/halo_science_shard.om" "$ROOT/src/halo_client_join.om" \
    "$ROOT/src/halo_om_uri.om" "$ROOT/src/halo_ctl.om"

  echo "Building omega-halo-omsd directory tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-omsd "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" "$ROOT/src/halo_omsd.om"

  echo "Building omega-halo-stripe K-of-N codec (a64linux + x86linux)..."
  build_linux_pair omega-halo-stripe \
    "$ROOT/src/crypto/sha256.om" "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_rs_stripe.om"

  echo "Building omega-halo-crdt confluent lattice (a64linux + x86linux)..."
  build_linux_pair omega-halo-crdt "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_crdt_lattice.om"

  echo "Building omega-halo-router racing router (a64linux + x86linux)..."
  build_linux_pair omega-halo-router "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_enroll_policy.om" "$ROOT/src/halo_router.om"

  echo "Building omega-halo-pq hybrid PQ & OMDH01 tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-pq "${CRYPTO[@]}" \
    "$ROOT/src/crypto/sha3.om" "$ROOT/src/crypto/mlkem1024.om" "$ROOT/src/crypto/mldsa65.om" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_crypto_policy.om" "$ROOT/src/halo_pq_crypto.om"

  echo "Building omega-halo-zk F_p2 ZK-STARK blind credential tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-zk \
    "$ROOT/src/crypto/sha3.om" "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_crypto_policy.om" "$ROOT/src/halo_zk_blind.om"

  echo "Building omega-halo-ircache portable OSC1IR OMIR01 tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-ircache "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_ir_cache.om"

  echo "Building omega-halo-l3 OML301 encrypted UDP/TUN carrier (a64linux + x86linux)..."
  build_linux_pair omega-halo-l3 \
    "$ROOT/src/crypto/chacha.om" "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_l3_tun.om"

  echo "Building omega-halo-p2p OMP2P1 Direct P2P + L2 0x88B5 carrier (a64linux + x86linux)..."
  build_linux_pair omega-halo-p2p "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_p2p_carrier.om"

  echo "Building omega-halo-targets \$0-fee cross-substrate emitter (a64linux + x86linux)..."
  build_linux_pair omega-halo-targets \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_targets_pack.om"

  echo "Building omega-halo-grid OMSW01 compute & scheduler tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-grid "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_compute_policy.om" "$ROOT/src/halo_compute_grid.om"

  echo "Building omega-halo-infer OMIF01 deterministic spot-audit tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-infer "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_compute_policy.om" "$ROOT/src/halo_infer_audit.om"

  echo "Building omega-halo-repl blind OMPT01 verifier (a64linux + x86linux)..."
  build_linux_pair omega-halo-repl \
    "$ROOT/src/crypto/sha256.om" "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_compute_policy.om" "$ROOT/src/halo_cortex_repl.om"

  echo "Building omega-halo-upgrade OMUP01 timelocked upgrade & veto tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-upgrade "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_immortal_policy.om" "$ROOT/src/halo_upgrade.om"

  echo "Building omega-halo-dtn OMDT01 encrypted DTN sync tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-dtn \
    "$ROOT/src/crypto/sha256.om" "$ROOT/src/crypto/chacha.om" "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_immortal_policy.om" "$ROOT/src/halo_dtn_sync.om"

  echo "Building omega-halo-seed zero-Lean immortal seed verifier (a64linux + x86linux)..."
  build_linux_pair omega-halo-seed "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_immortal_policy.om" "$ROOT/src/halo_seed_boot.om"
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

  echo "Building omega-halo-wormhole blind relay & client (a64linux + x86linux)..."
  build_linux_pair omega-halo-wormhole "${CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_wormhole.om"

  echo "Building omega-halo-host community cell tool (a64linux + x86linux)..."
  build_linux_pair omega-halo-host "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_linux.om" "$ROOT/src/util.om" \
    "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_host.om"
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
    "$ROOT/src/halo_crypto_policy.om" \
    "$ROOT/src/halo_science_shard.om" "$ROOT/src/halo_client_join.om" \
    "$ROOT/src/halo_om_uri.om" "$ROOT/src/halo_ctl.om"

  echo "Building omega-halo-omsd-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-omsd-macos "${CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_omsd.om"

  echo "Building omega-halo-stripe-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-stripe-macos \
    "$ROOT/src/crypto/sha256.om" "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" \
    "$ROOT/src/plat_macos_cli_ext.om" "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_rs_stripe.om"

  echo "Building omega-halo-crdt-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-crdt-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_crdt_lattice.om"

  echo "Building omega-halo-wormhole-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-wormhole-macos "${CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_crdt_policy.om" "$ROOT/src/halo_wormhole.om"

  echo "Building omega-halo-router-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-router-macos "${CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_enroll_policy.om" "$ROOT/src/halo_router.om"

  echo "Building omega-halo-pq-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-pq-macos "${CRYPTO[@]}" \
    "$ROOT/src/crypto/sha3.om" "$ROOT/src/crypto/mlkem1024.om" "$ROOT/src/crypto/mldsa65.om" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_crypto_policy.om" "$ROOT/src/halo_pq_crypto.om"

  echo "Building omega-halo-zk-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-zk-macos \
    "$ROOT/src/crypto/sha3.om" "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" \
    "$ROOT/src/plat_macos_cli_ext.om" "$ROOT/src/halo_crypto_policy.om" "$ROOT/src/halo_zk_blind.om"

  echo "Building omega-halo-ircache-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-ircache-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_ir_cache.om"

  echo "Building omega-halo-l3-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-l3-macos \
    "$ROOT/src/crypto/chacha.om" "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" \
    "$ROOT/src/plat_macos_cli_ext.om" "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_l3_tun.om"

  echo "Building omega-halo-p2p-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-p2p-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_carrier_policy.om" "$ROOT/src/halo_p2p_carrier.om"

  echo "Building omega-halo-grid-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-grid-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_compute_policy.om" "$ROOT/src/halo_compute_grid.om"

  echo "Building omega-halo-infer-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-infer-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_compute_policy.om" "$ROOT/src/halo_infer_audit.om"

  echo "Building omega-halo-repl-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-repl-macos \
    "$ROOT/src/crypto/sha256.om" "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" \
    "$ROOT/src/plat_macos_cli_ext.om" "$ROOT/src/halo_compute_policy.om" "$ROOT/src/halo_cortex_repl.om"

  echo "Building omega-halo-upgrade-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-upgrade-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_immortal_policy.om" "$ROOT/src/halo_upgrade.om"

  echo "Building omega-halo-dtn-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-dtn-macos \
    "$ROOT/src/crypto/sha256.om" "$ROOT/src/crypto/chacha.om" "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" \
    "$ROOT/src/plat_macos_cli_ext.om" "$ROOT/src/halo_immortal_policy.om" "$ROOT/src/halo_dtn_sync.om"

  echo "Building omega-halo-seed-macos (a64macos Mach-O)..."
  build_macos_bin omega-halo-seed-macos "${ED_CRYPTO[@]}" \
    "$ROOT/src/plat_macos_ng.om" "$ROOT/src/util.om" "$ROOT/src/plat_macos_cli_ext.om" \
    "$ROOT/src/halo_immortal_policy.om" "$ROOT/src/halo_seed_boot.om"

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
