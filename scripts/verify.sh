#!/usr/bin/env bash
# Unconditional fail-closed verification gate for omega-halo:
#   1. Required toolchain gate (shasum/sha256sum, omc, ngcheck, omega-inspector, lean)
#   2. Canonical Apache-2.0 WITH LLVM-exception LICENSE SHA-256 + NOTICE check
#   3. bin/SHA256SUMS.txt + docs/evidence/SHA256SUMS.txt integrity
#   4. Pure-OM-2 static hazard scan (omega-inspector on 100% of src/ & tests/ .om files)
#   5. Standalone Lean 4.36.0 proof check (-DwarningAsError=true, 0 sorry, 0 native_decide) + ngcheck on all .oir
#   6. Host native selftests, waist-check, macOS bundle packaging + BUNDLE_SHA256SUMS.txt, optional cross-host qemu-x86_64
#   7. Controller fail-closed negative control (unknown command MUST exit 2)
#   8. Zero raw private keys / personal IP / secret hygiene check
#   9. Explicit Verification Target Matrix (REQUIRED vs OPTIONAL, binary -> source -> SHA-256 -> result)
#
# Flags:
#   --strict-all   Fail closed if any optional cross-host check (e.g. qemu-x86_64 on aarch64 Linux) is unavailable.
set -euo pipefail

STRICT_ALL=0
for arg in "$@"; do
  case "$arg" in
    --strict-all) STRICT_ALL=1 ;;
    -h|--help)
      echo "Usage: scripts/verify.sh [--strict-all]"
      exit 0
      ;;
    *)
      echo "FAIL: unknown option '$arg' (supported: --strict-all)" >&2
      exit 2
      ;;
  esac
done

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

OS="$(uname -s)"
ARCH="$(uname -m)"
OPTIONAL_UNMET=0
MATRIX_ROWS=()

add_matrix_row() {
  MATRIX_ROWS+=("$1|$2|$3|$4|$5")
}

echo "=== 0. Required Toolchain Gate (fail-closed) ==="
if command -v shasum >/dev/null 2>&1; then
  SHA_CMD=(shasum -a 256)
elif command -v sha256sum >/dev/null 2>&1; then
  SHA_CMD=(sha256sum)
else
  echo "FAIL: required SHA-256 tool (shasum or sha256sum) not found" >&2
  exit 1
fi

sha256_of() {
  "${SHA_CMD[@]}" "$1" | awk '{print $1}'
}

if [ -n "${OMC+x}" ]; then
  OMC_BIN="${OMC}"
elif [ -x "$HOME/workspace/p2126/bin/omc" ]; then
  OMC_BIN="$HOME/workspace/p2126/bin/omc"
else
  OMC_BIN="$HOME/omega-mv/seed/out/omc"
fi
[ -x "$OMC_BIN" ] || { echo "FAIL: required omc binary missing at $OMC_BIN" >&2; exit 1; }

INSPECTOR="${OMEGA_INSPECTOR:-$HOME/.local/bin/omega-inspector}"
[ -x "$INSPECTOR" ] || { echo "FAIL: required omega-inspector binary missing at $INSPECTOR" >&2; exit 1; }

NGCHECK_BIN="${NGCHECK_BIN:-$HOME/workspace/p2126/bin/ngcheck}"
[ -x "$NGCHECK_BIN" ] || { echo "FAIL: required ngcheck binary missing at $NGCHECK_BIN" >&2; exit 1; }

if [ -n "${LEAN_BIN+x}" ]; then
  LEAN_EXEC="${LEAN_BIN}"
else
  LEAN_EXEC="$(command -v lean 2>/dev/null || true)"
  if [ -z "$LEAN_EXEC" ] && [ -x "$HOME/.elan/bin/lean" ]; then
    LEAN_EXEC="$HOME/.elan/bin/lean"
  fi
fi
[ -n "$LEAN_EXEC" ] && [ -x "$LEAN_EXEC" ] || { echo "FAIL: required lean binary not found (${LEAN_EXEC:-unset})" >&2; exit 1; }

add_matrix_row "tool:sha256" "REQUIRED" "${SHA_CMD[*]}" "-" "PASS"
add_matrix_row "tool:omc" "REQUIRED" "$OMC_BIN" "$(sha256_of "$OMC_BIN")" "PASS"
add_matrix_row "tool:omega-inspector" "REQUIRED" "$INSPECTOR" "$(sha256_of "$INSPECTOR")" "PASS"
add_matrix_row "tool:ngcheck" "REQUIRED" "$NGCHECK_BIN" "$(sha256_of "$NGCHECK_BIN")" "PASS"
add_matrix_row "tool:lean" "REQUIRED" "$LEAN_EXEC" "$(sha256_of "$LEAN_EXEC")" "PASS"
echo "TOOLCHAIN PASS (sha256, omc, omega-inspector, ngcheck, lean)"

echo "=== 1. Canonical LICENSE & NOTICE ==="
EXPECTED_LIC="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
[ -f LICENSE ] || { echo "FAIL: LICENSE missing" >&2; exit 1; }
ACTUAL_LIC="$(sha256_of LICENSE)"
[ "$ACTUAL_LIC" = "$EXPECTED_LIC" ] || { echo "FAIL: LICENSE sha256 mismatch ($ACTUAL_LIC)" >&2; exit 1; }
[ -s NOTICE ] || { echo "FAIL: NOTICE missing" >&2; exit 1; }
add_matrix_row "LICENSE+NOTICE" "REQUIRED" "LICENSE" "$ACTUAL_LIC" "PASS"
echo "LICENSE PASS ($ACTUAL_LIC)"

echo "=== 2. Binary & Evidence SHA256SUMS.txt ==="
[ -f bin/SHA256SUMS.txt ] || { echo "FAIL: bin/SHA256SUMS.txt missing" >&2; exit 1; }
[ -f docs/evidence/SHA256SUMS.txt ] || { echo "FAIL: docs/evidence/SHA256SUMS.txt missing" >&2; exit 1; }
(cd bin && "${SHA_CMD[@]}" -c SHA256SUMS.txt)
"${SHA_CMD[@]}" -c docs/evidence/SHA256SUMS.txt

echo "=== 3. Pure-OM-2 Static Hazard Scan (ALL .om files, fail-closed) ==="
STRICT_FILES=(
  src/halo_policy_core.om
  src/halo_enroll_policy.om
  src/halo_crdt_policy.om
  src/halo_crypto_policy.om
  src/halo_carrier_policy.om
  src/halo_compute_policy.om
  src/halo_immortal_policy.om
  src/halo_science_shard.om
  src/halo_omsd.om
  src/halo_enroll_server.om
  src/halo_syncd.om
  src/halo_client_join.om
  src/halo_om_uri.om
  src/halo_ctl.om
  src/halo_gatekeeper.om
  src/halo_menubar_macos.om
  src/halo_rs_stripe.om
  src/halo_crdt_lattice.om
  src/halo_wormhole.om
  src/halo_host.om
  src/halo_router.om
  src/halo_pq_crypto.om
  src/halo_zk_blind.om
  src/halo_ir_cache.om
  src/halo_l3_tun.om
  src/halo_p2p_carrier.om
  src/halo_targets_pack.om
  src/halo_compute_grid.om
  src/halo_infer_audit.om
  src/halo_cortex_repl.om
  src/halo_upgrade.om
  src/halo_dtn_sync.om
  src/halo_seed_boot.om
  src/dns_linux.om
  src/exit_pool_core.om
  src/exit_pool_linux.om
  src/plat_linux.om
  src/plat_macos_ng.om
  src/plat_macos_cli_ext.om
  src/proto_client.om
  src/util.om
  src/crypto/sha256.om
  src/crypto/sha3.om
  src/crypto/mlkem1024.om
  src/crypto/mldsa65.om
  src/crypto/ed25519.om
  src/crypto/ed_sign.om
  src/crypto/chacha.om
  tests/halo_policy_oracle.om
  tests/halo_enroll_oracle.om
  tests/halo_crdt_oracle.om
  tests/halo_crypto_oracle.om
  tests/halo_carrier_oracle.om
  tests/halo_compute_oracle.om
  tests/halo_immortal_oracle.om
)
# Legacy transport/crypto modules validated with standard CLEAN gate (0 hard errors)
LEGACY_FILES=(
  src/halo_exit_server.om
  src/proto.om
  src/exit_client_linux.om
  src/exit_client_macos.om
  src/exit_pool_macos.om
  src/crypto/sha512.om
  src/crypto/x25519.om
)

for f in "${STRICT_FILES[@]}"; do
  [ -f "$f" ] || { echo "FAIL: expected .om file missing: $f" >&2; exit 1; }
  "$INSPECTOR" scan "$f" --strict --json
done
for f in "${LEGACY_FILES[@]}"; do
  [ -f "$f" ] || { echo "FAIL: expected legacy .om file missing: $f" >&2; exit 1; }
  OUT="$("$INSPECTOR" scan "$f" --json)"
  printf '%s\n' "$OUT"
  printf '%s\n' "$OUT" | grep -q '"verdict":"CLEAN"' || { echo "FAIL: legacy scan not CLEAN: $f" >&2; exit 1; }
done

# Guarantee zero uncovered .om files under src/ or tests/
OM_COUNT=0
while IFS= read -r omf; do
  omf="${omf#./}"
  OM_COUNT=$((OM_COUNT + 1))
  FOUND=0
  for s in "${STRICT_FILES[@]}" "${LEGACY_FILES[@]}"; do
    if [ "$omf" = "$s" ]; then FOUND=1; break; fi
  done
  [ "$FOUND" -eq 1 ] || { echo "FAIL: uncovered .om file not in verify.sh scan list: $omf" >&2; exit 1; }
done < <(find src tests -name '*.om' | sort)
add_matrix_row "inspector:all_om(${OM_COUNT})" "REQUIRED" "src/+tests/" "-" "PASS"
echo "INSPECTOR PASS (100% of ${OM_COUNT} src/ and tests/ .om files verified)"

echo "=== 4. Lean 4.36.0 Formal Proof Gate, OMEV01 Dual Receipt & OSC1IR Check (fail-closed) ==="
for lf in proofs/HaloPolicyLaw.lean proofs/HaloEnrollmentLaw.lean proofs/HaloSovereignM3Law.lean proofs/HaloCryptoM4Law.lean proofs/HaloCarrierM5Law.lean proofs/HaloComputeM6Law.lean proofs/HaloImmortalM7Law.lean; do
  [ -f "$lf" ] || { echo "FAIL: missing Lean proof file $lf" >&2; exit 1; }
  AX_OUT="$(timeout --kill-after=10s 120s "$LEAN_EXEC" -DwarningAsError=true "$lf" 2>&1)"
  printf '%s\n' "$AX_OUT" | grep -Eq 'sorryAx|ofReduceBool|trustCompiler|native_decide' && { echo "FAIL: forbidden axiom in Lean output ($lf)" >&2; exit 1; }
  add_matrix_row "lean4:$(basename "$lf")" "REQUIRED" "$lf" "$(sha256_of "$lf")" "PASS"
  echo "LEAN4 PASS ($lf: 0 warnings, 0 sorry, 0 native_decide, core axioms only)"
done

for omev_pair in \
  "proofs/halo_m3.espec:artifacts/evidentia_m3_receipt.txt" \
  "proofs/halo_m4.espec:artifacts/evidentia_m4_receipt.txt" \
  "proofs/halo_m5.espec:artifacts/evidentia_m5_receipt.txt" \
  "proofs/halo_m6.espec:artifacts/evidentia_m6_receipt.txt" \
  "proofs/halo_m7.espec:artifacts/evidentia_m7_receipt.txt"; do
  espec="${omev_pair%%:*}"
  rcpt="${omev_pair#*:}"
  [ -f "$espec" ] || { echo "FAIL: missing OMEV01 spec $espec" >&2; exit 1; }
  [ -f "$rcpt" ] || { echo "FAIL: missing OMEV01 receipt $rcpt" >&2; exit 1; }
  ESPEC_SHA="$(sha256_of "$espec")"
  grep -Fq "espec_sha256=${ESPEC_SHA}" "$rcpt" || { echo "FAIL: OMEV01 receipt espec_sha256 mismatch ($rcpt)" >&2; exit 1; }
  grep -Fq "axioms_mask=0x0000000000000000" "$rcpt" || { echo "FAIL: OMEV01 receipt non-zero axioms_mask ($rcpt)" >&2; exit 1; }
  grep -Fq "used_axioms=NONE" "$rcpt" || { echo "FAIL: OMEV01 receipt used_axioms not NONE ($rcpt)" >&2; exit 1; }
  grep -Fq "status=DUAL_VERIFIED_AND_NO_LEAN_PASS" "$rcpt" || { echo "FAIL: OMEV01 receipt status not DUAL_VERIFIED_AND_NO_LEAN_PASS ($rcpt)" >&2; exit 1; }
  add_matrix_row "omev01:$(basename "$espec")" "REQUIRED" "$rcpt" "$ESPEC_SHA" "PASS(zero_axiom+no_lean+dual)"
  echo "OMEV01 PASS ($espec sha256=${ESPEC_SHA:0:12}, zero_axioms=NONE, dual+no_lean verified)"
done

for oir in \
  artifacts/halo_policy_core.oir \
  artifacts/halo_enroll_policy.oir \
  artifacts/halo_crdt_policy.oir \
  artifacts/halo_crypto_policy.oir \
  artifacts/halo_carrier_policy.oir \
  artifacts/halo_compute_policy.oir \
  artifacts/halo_immortal_policy.oir \
  artifacts/halo_policy_oracle.oir \
  artifacts/halo_enroll_oracle.oir \
  artifacts/halo_crdt_oracle.oir \
  artifacts/halo_crypto_oracle.oir \
  artifacts/halo_carrier_oracle.oir \
  artifacts/halo_compute_oracle.oir \
  artifacts/halo_immortal_oracle.oir; do
  [ -f "$oir" ] || { echo "FAIL: missing OSC1IR artifact $oir" >&2; exit 1; }
  timeout --kill-after=10s 60s "$NGCHECK_BIN" < "$oir"
  add_matrix_row "ngcheck:$(basename "$oir")" "REQUIRED" "$oir" "$(sha256_of "$oir")" "PASS"
done

echo "=== 5. Built Binary Verification Matrix, Host Selftests & Bundle Check ==="
[ -f halo.waist.tsv ] || { echo "FAIL: required manifest halo.waist.tsv missing" >&2; exit 1; }

EXPECTED_BINS=(
  "omega-halo-a64linux:src/halo_ctl.om"
  "omega-halo-x86linux:src/halo_ctl.om"
  "omega-halo-macos:src/halo_ctl.om"
  "omega-halo-omsd-a64linux:src/halo_omsd.om"
  "omega-halo-omsd-x86linux:src/halo_omsd.om"
  "omega-halo-omsd-macos:src/halo_omsd.om"
  "omega-halo-enroll-a64linux:src/halo_enroll_server.om"
  "omega-halo-enroll-x86linux:src/halo_enroll_server.om"
  "omega-halo-syncd-a64linux:src/halo_syncd.om"
  "omega-halo-syncd-x86linux:src/halo_syncd.om"
  "omega-halo-exit-a64linux:src/halo_exit_server.om"
  "omega-halo-exit-x86linux:src/halo_exit_server.om"
  "omega-halo-client-a64linux:src/exit_client_linux.om"
  "omega-halo-client-x86linux:src/exit_client_linux.om"
  "omega-halo-client-macos:src/exit_client_macos.om"
  "omega-halo-pool-a64linux:src/exit_pool_linux.om"
  "omega-halo-pool-x86linux:src/exit_pool_linux.om"
  "omega-halo-pool-macos:src/exit_pool_macos.om"
  "omega-halo-stripe-a64linux:src/halo_rs_stripe.om"
  "omega-halo-stripe-x86linux:src/halo_rs_stripe.om"
  "omega-halo-stripe-macos:src/halo_rs_stripe.om"
  "omega-halo-crdt-a64linux:src/halo_crdt_lattice.om"
  "omega-halo-crdt-x86linux:src/halo_crdt_lattice.om"
  "omega-halo-crdt-macos:src/halo_crdt_lattice.om"
  "omega-halo-wormhole-a64linux:src/halo_wormhole.om"
  "omega-halo-wormhole-x86linux:src/halo_wormhole.om"
  "omega-halo-wormhole-macos:src/halo_wormhole.om"
  "omega-halo-router-a64linux:src/halo_router.om"
  "omega-halo-router-x86linux:src/halo_router.om"
  "omega-halo-router-macos:src/halo_router.om"
  "omega-halo-host-a64linux:src/halo_host.om"
  "omega-halo-host-x86linux:src/halo_host.om"
  "omega-halo-pq-a64linux:src/halo_pq_crypto.om"
  "omega-halo-pq-x86linux:src/halo_pq_crypto.om"
  "omega-halo-pq-macos:src/halo_pq_crypto.om"
  "omega-halo-zk-a64linux:src/halo_zk_blind.om"
  "omega-halo-zk-x86linux:src/halo_zk_blind.om"
  "omega-halo-zk-macos:src/halo_zk_blind.om"
  "omega-halo-ircache-a64linux:src/halo_ir_cache.om"
  "omega-halo-ircache-x86linux:src/halo_ir_cache.om"
  "omega-halo-ircache-macos:src/halo_ir_cache.om"
  "omega-halo-l3-a64linux:src/halo_l3_tun.om"
  "omega-halo-l3-x86linux:src/halo_l3_tun.om"
  "omega-halo-l3-macos:src/halo_l3_tun.om"
  "omega-halo-p2p-a64linux:src/halo_p2p_carrier.om"
  "omega-halo-p2p-x86linux:src/halo_p2p_carrier.om"
  "omega-halo-p2p-macos:src/halo_p2p_carrier.om"
  "omega-halo-targets-a64linux:src/halo_targets_pack.om"
  "omega-halo-targets-x86linux:src/halo_targets_pack.om"
  "omega-halo-grid-a64linux:src/halo_compute_grid.om"
  "omega-halo-grid-x86linux:src/halo_compute_grid.om"
  "omega-halo-grid-macos:src/halo_compute_grid.om"
  "omega-halo-infer-a64linux:src/halo_infer_audit.om"
  "omega-halo-infer-x86linux:src/halo_infer_audit.om"
  "omega-halo-infer-macos:src/halo_infer_audit.om"
  "omega-halo-repl-a64linux:src/halo_cortex_repl.om"
  "omega-halo-repl-x86linux:src/halo_cortex_repl.om"
  "omega-halo-repl-macos:src/halo_cortex_repl.om"
  "omega-halo-upgrade-a64linux:src/halo_upgrade.om"
  "omega-halo-upgrade-x86linux:src/halo_upgrade.om"
  "omega-halo-upgrade-macos:src/halo_upgrade.om"
  "omega-halo-dtn-a64linux:src/halo_dtn_sync.om"
  "omega-halo-dtn-x86linux:src/halo_dtn_sync.om"
  "omega-halo-dtn-macos:src/halo_dtn_sync.om"
  "omega-halo-seed-a64linux:src/halo_seed_boot.om"
  "omega-halo-seed-x86linux:src/halo_seed_boot.om"
  "omega-halo-seed-macos:src/halo_seed_boot.om"
  "omega-halo-menubar-macos:src/halo_menubar_macos.om"
)

for entry in "${EXPECTED_BINS[@]}"; do
  b="${entry%%:*}"
  src="${entry#*:}"
  [ -x "bin/$b" ] || { echo "FAIL: required built binary missing or non-executable: bin/$b" >&2; exit 1; }
  [ -f "$src" ] || { echo "FAIL: missing primary source $src for bin/$b" >&2; exit 1; }
done

# Guarantee zero uncatalogued omega-halo* binaries in bin/
while IFS= read -r bf; do
  bname="$(basename "$bf")"
  FOUND=0
  for entry in "${EXPECTED_BINS[@]}"; do
    if [ "$bname" = "${entry%%:*}" ]; then FOUND=1; break; fi
  done
  [ "$FOUND" -eq 1 ] || { echo "FAIL: uncatalogued binary in bin/: $bname" >&2; exit 1; }
done < <(find bin -maxdepth 1 -type f -name 'omega-halo*' | sort)

verify_macho_magic() {
  local f="$1"
  local magic
  magic="$(od -An -tx1 -N4 "$f" | tr -d ' \n')"
  [ "$magic" = "cffaedfe" ] || { echo "FAIL: $f is not a 64-bit Mach-O executable (magic=$magic)" >&2; exit 1; }
}

run_linux_bin_suite() {
  local arch_tag="$1"
  local class_lbl="$2"
  local runner="$3"
  local note_sfx="$4"
  local run_cmd=()
  if [ -n "$runner" ]; then
    run_cmd=("$runner")
  fi

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-${arch_tag}" selftest
  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-${arch_tag}" waist-check halo.waist.tsv
  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-${arch_tag}" crypto-check
  add_matrix_row "bin/omega-halo-${arch_tag}" "$class_lbl" "src/halo_ctl.om" "$(sha256_of "bin/omega-halo-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-omsd-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-omsd-${arch_tag}" "$class_lbl" "src/halo_omsd.om" "$(sha256_of "bin/omega-halo-omsd-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-enroll-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-enroll-${arch_tag}" "$class_lbl" "src/halo_enroll_server.om" "$(sha256_of "bin/omega-halo-enroll-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-syncd-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-syncd-${arch_tag}" "$class_lbl" "src/halo_syncd.om" "$(sha256_of "bin/omega-halo-syncd-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-exit-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-exit-${arch_tag}" "$class_lbl" "src/halo_exit_server.om" "$(sha256_of "bin/omega-halo-exit-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-client-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-client-${arch_tag}" "$class_lbl" "src/exit_client_linux.om" "$(sha256_of "bin/omega-halo-client-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-pool-${arch_tag}" --check
  add_matrix_row "bin/omega-halo-pool-${arch_tag}" "$class_lbl" "src/exit_pool_linux.om" "$(sha256_of "bin/omega-halo-pool-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-stripe-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-stripe-${arch_tag}" "$class_lbl" "src/halo_rs_stripe.om" "$(sha256_of "bin/omega-halo-stripe-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-crdt-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-crdt-${arch_tag}" "$class_lbl" "src/halo_crdt_lattice.om" "$(sha256_of "bin/omega-halo-crdt-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-wormhole-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-wormhole-${arch_tag}" "$class_lbl" "src/halo_wormhole.om" "$(sha256_of "bin/omega-halo-wormhole-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-router-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-router-${arch_tag}" "$class_lbl" "src/halo_router.om" "$(sha256_of "bin/omega-halo-router-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-host-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-host-${arch_tag}" "$class_lbl" "src/halo_host.om" "$(sha256_of "bin/omega-halo-host-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-pq-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-pq-${arch_tag}" "$class_lbl" "src/halo_pq_crypto.om" "$(sha256_of "bin/omega-halo-pq-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-zk-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-zk-${arch_tag}" "$class_lbl" "src/halo_zk_blind.om" "$(sha256_of "bin/omega-halo-zk-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-ircache-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-ircache-${arch_tag}" "$class_lbl" "src/halo_ir_cache.om" "$(sha256_of "bin/omega-halo-ircache-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-l3-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-l3-${arch_tag}" "$class_lbl" "src/halo_l3_tun.om" "$(sha256_of "bin/omega-halo-l3-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-p2p-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-p2p-${arch_tag}" "$class_lbl" "src/halo_p2p_carrier.om" "$(sha256_of "bin/omega-halo-p2p-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-targets-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-targets-${arch_tag}" "$class_lbl" "src/halo_targets_pack.om" "$(sha256_of "bin/omega-halo-targets-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-grid-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-grid-${arch_tag}" "$class_lbl" "src/halo_compute_grid.om" "$(sha256_of "bin/omega-halo-grid-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-infer-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-infer-${arch_tag}" "$class_lbl" "src/halo_infer_audit.om" "$(sha256_of "bin/omega-halo-infer-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-repl-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-repl-${arch_tag}" "$class_lbl" "src/halo_cortex_repl.om" "$(sha256_of "bin/omega-halo-repl-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-upgrade-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-upgrade-${arch_tag}" "$class_lbl" "src/halo_upgrade.om" "$(sha256_of "bin/omega-halo-upgrade-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-dtn-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-dtn-${arch_tag}" "$class_lbl" "src/halo_dtn_sync.om" "$(sha256_of "bin/omega-halo-dtn-${arch_tag}")" "PASS${note_sfx}"

  timeout --kill-after=10s 60s "${run_cmd[@]}" "./bin/omega-halo-seed-${arch_tag}" selftest
  add_matrix_row "bin/omega-halo-seed-${arch_tag}" "$class_lbl" "src/halo_seed_boot.om" "$(sha256_of "bin/omega-halo-seed-${arch_tag}")" "PASS${note_sfx}"
}

TMP_APP_DIR="$(mktemp -d /tmp/omega-halo-app-verify.XXXXXX)"
trap 'rm -rf "$TMP_APP_DIR"' EXIT
TMP_APP="$TMP_APP_DIR/Omega Halo.app"

if [ "$OS" = "Linux" ] && [ "$ARCH" = "aarch64" ]; then
  run_linux_bin_suite "a64linux" "REQUIRED" "" "(native)"

  if [ -n "${QEMU_X86_64+x}" ]; then
    QEMU_BIN="${QEMU_X86_64}"
  else
    QEMU_BIN="$(command -v qemu-x86_64 2>/dev/null || true)"
  fi
  if [ -n "$QEMU_BIN" ] && [ -x "$QEMU_BIN" ]; then
    run_linux_bin_suite "x86linux" "OPTIONAL" "$QEMU_BIN" "(qemu-x86_64)"
  else
    OPTIONAL_UNMET=$((OPTIONAL_UNMET + 1))
    for entry in "${EXPECTED_BINS[@]}"; do
      b="${entry%%:*}"
      src="${entry#*:}"
      case "$b" in
        *-x86linux)
          add_matrix_row "bin/$b" "OPTIONAL" "$src" "$(sha256_of "bin/$b")" "SKIP(qemu-x86_64_missing)"
          ;;
      esac
    done
  fi

  # Verify Mach-O headers + self-contained Omega Halo.app bundle packaging & BUNDLE_SHA256SUMS.txt
  for entry in "${EXPECTED_BINS[@]}"; do
    b="${entry%%:*}"
    src="${entry#*:}"
    case "$b" in
      *-macos)
        verify_macho_magic "bin/$b"
        add_matrix_row "bin/$b" "REQUIRED" "$src" "$(sha256_of "bin/$b")" "PASS(macho+sha256;live_exec_darwin_only)"
        ;;
    esac
  done
  ./scripts/package-macos-app.sh "$TMP_APP"
  (cd "$TMP_APP/Contents/Resources" && "${SHA_CMD[@]}" -c BUNDLE_SHA256SUMS.txt >/dev/null)
  add_matrix_row "bundle:Omega Halo.app" "REQUIRED" "scripts/package-macos-app.sh" "$(sha256_of "$TMP_APP/Contents/Resources/BUNDLE_SHA256SUMS.txt")" "PASS(layout+bundle_sha256)"

elif [ "$OS" = "Linux" ] && [ "$ARCH" = "x86_64" ]; then
  run_linux_bin_suite "x86linux" "REQUIRED" "" "(native)"

  if [ -n "${QEMU_AARCH64+x}" ]; then
    QEMU_ARM="${QEMU_AARCH64}"
  else
    QEMU_ARM="$(command -v qemu-aarch64 2>/dev/null || true)"
  fi
  if [ -n "$QEMU_ARM" ] && [ -x "$QEMU_ARM" ]; then
    run_linux_bin_suite "a64linux" "OPTIONAL" "$QEMU_ARM" "(qemu-aarch64)"
  else
    OPTIONAL_UNMET=$((OPTIONAL_UNMET + 1))
    for entry in "${EXPECTED_BINS[@]}"; do
      b="${entry%%:*}"
      src="${entry#*:}"
      case "$b" in
        *-a64linux)
          add_matrix_row "bin/$b" "OPTIONAL" "$src" "$(sha256_of "bin/$b")" "SKIP(qemu-aarch64_missing)"
          ;;
      esac
    done
  fi

  for entry in "${EXPECTED_BINS[@]}"; do
    b="${entry%%:*}"
    src="${entry#*:}"
    case "$b" in
      *-macos)
        verify_macho_magic "bin/$b"
        add_matrix_row "bin/$b" "REQUIRED" "$src" "$(sha256_of "bin/$b")" "PASS(macho+sha256;live_exec_darwin_only)"
        ;;
    esac
  done
  ./scripts/package-macos-app.sh "$TMP_APP"
  (cd "$TMP_APP/Contents/Resources" && "${SHA_CMD[@]}" -c BUNDLE_SHA256SUMS.txt >/dev/null)
  add_matrix_row "bundle:Omega Halo.app" "REQUIRED" "scripts/package-macos-app.sh" "$(sha256_of "$TMP_APP/Contents/Resources/BUNDLE_SHA256SUMS.txt")" "PASS(layout+bundle_sha256)"

elif [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
  ./bin/omega-halo-macos selftest
  ./bin/omega-halo-macos waist-check halo.waist.tsv
  ./bin/omega-halo-macos crypto-check
  add_matrix_row "bin/omega-halo-macos" "REQUIRED" "src/halo_ctl.om" "$(sha256_of bin/omega-halo-macos)" "PASS(native)"

  ./bin/omega-halo-omsd-macos selftest
  add_matrix_row "bin/omega-halo-omsd-macos" "REQUIRED" "src/halo_omsd.om" "$(sha256_of bin/omega-halo-omsd-macos)" "PASS(native)"

  OMEGA_EXIT_CHECK=1 ./bin/omega-halo-client-macos
  add_matrix_row "bin/omega-halo-client-macos" "REQUIRED" "src/exit_client_macos.om" "$(sha256_of bin/omega-halo-client-macos)" "PASS(native)"

  OMEGA_EXIT_CHECK=1 ./bin/omega-halo-pool-macos
  add_matrix_row "bin/omega-halo-pool-macos" "REQUIRED" "src/exit_pool_macos.om" "$(sha256_of bin/omega-halo-pool-macos)" "PASS(native)"

  ./bin/omega-halo-stripe-macos selftest
  add_matrix_row "bin/omega-halo-stripe-macos" "REQUIRED" "src/halo_rs_stripe.om" "$(sha256_of bin/omega-halo-stripe-macos)" "PASS(native)"

  ./bin/omega-halo-crdt-macos selftest
  add_matrix_row "bin/omega-halo-crdt-macos" "REQUIRED" "src/halo_crdt_lattice.om" "$(sha256_of bin/omega-halo-crdt-macos)" "PASS(native)"

  ./bin/omega-halo-wormhole-macos selftest
  add_matrix_row "bin/omega-halo-wormhole-macos" "REQUIRED" "src/halo_wormhole.om" "$(sha256_of bin/omega-halo-wormhole-macos)" "PASS(native)"

  ./bin/omega-halo-router-macos selftest
  add_matrix_row "bin/omega-halo-router-macos" "REQUIRED" "src/halo_router.om" "$(sha256_of bin/omega-halo-router-macos)" "PASS(native)"

  ./bin/omega-halo-pq-macos selftest
  add_matrix_row "bin/omega-halo-pq-macos" "REQUIRED" "src/halo_pq_crypto.om" "$(sha256_of bin/omega-halo-pq-macos)" "PASS(native)"

  ./bin/omega-halo-zk-macos selftest
  add_matrix_row "bin/omega-halo-zk-macos" "REQUIRED" "src/halo_zk_blind.om" "$(sha256_of bin/omega-halo-zk-macos)" "PASS(native)"

  ./bin/omega-halo-ircache-macos selftest
  add_matrix_row "bin/omega-halo-ircache-macos" "REQUIRED" "src/halo_ir_cache.om" "$(sha256_of bin/omega-halo-ircache-macos)" "PASS(native)"

  ./bin/omega-halo-l3-macos selftest
  add_matrix_row "bin/omega-halo-l3-macos" "REQUIRED" "src/halo_l3_tun.om" "$(sha256_of bin/omega-halo-l3-macos)" "PASS(native)"

  ./bin/omega-halo-p2p-macos selftest
  add_matrix_row "bin/omega-halo-p2p-macos" "REQUIRED" "src/halo_p2p_carrier.om" "$(sha256_of bin/omega-halo-p2p-macos)" "PASS(native)"

  ./bin/omega-halo-grid-macos selftest
  add_matrix_row "bin/omega-halo-grid-macos" "REQUIRED" "src/halo_compute_grid.om" "$(sha256_of bin/omega-halo-grid-macos)" "PASS(native)"

  ./bin/omega-halo-infer-macos selftest
  add_matrix_row "bin/omega-halo-infer-macos" "REQUIRED" "src/halo_infer_audit.om" "$(sha256_of bin/omega-halo-infer-macos)" "PASS(native)"

  ./bin/omega-halo-repl-macos selftest
  add_matrix_row "bin/omega-halo-repl-macos" "REQUIRED" "src/halo_cortex_repl.om" "$(sha256_of bin/omega-halo-repl-macos)" "PASS(native)"

  ./bin/omega-halo-upgrade-macos selftest
  add_matrix_row "bin/omega-halo-upgrade-macos" "REQUIRED" "src/halo_upgrade.om" "$(sha256_of bin/omega-halo-upgrade-macos)" "PASS(native)"

  ./bin/omega-halo-dtn-macos selftest
  add_matrix_row "bin/omega-halo-dtn-macos" "REQUIRED" "src/halo_dtn_sync.om" "$(sha256_of bin/omega-halo-dtn-macos)" "PASS(native)"

  ./bin/omega-halo-seed-macos selftest
  add_matrix_row "bin/omega-halo-seed-macos" "REQUIRED" "src/halo_seed_boot.om" "$(sha256_of bin/omega-halo-seed-macos)" "PASS(native)"

  OMEGA_HALO_CHECK=1 ./bin/omega-halo-menubar-macos
  add_matrix_row "bin/omega-halo-menubar-macos" "REQUIRED" "src/halo_menubar_macos.om" "$(sha256_of bin/omega-halo-menubar-macos)" "PASS(native)"

  ./scripts/package-macos-app.sh "$TMP_APP"
  codesign --verify --deep --strict "$TMP_APP"
  (cd "$TMP_APP/Contents/Resources" && "${SHA_CMD[@]}" -c BUNDLE_SHA256SUMS.txt >/dev/null)
  HOME="$TMP_APP_DIR/empty_home" OMEGA_HALO_CHECK=1 "$TMP_APP/Contents/MacOS/omega-halo-menubar-macos" | grep -Fq "CTL_PATH=$TMP_APP/Contents/Resources/omega-halo-ctl" \
    || { echo "FAIL: bundled Omega Halo.app did not resolve bundle-relative omega-halo-ctl" >&2; exit 1; }
  add_matrix_row "bundle:Omega Halo.app" "REQUIRED" "scripts/package-macos-app.sh" "$(sha256_of "$TMP_APP/Contents/Resources/BUNDLE_SHA256SUMS.txt")" "PASS(codesign+bundle_ctl+sha256)"

  for entry in "${EXPECTED_BINS[@]}"; do
    b="${entry%%:*}"
    src="${entry#*:}"
    case "$b" in
      *-a64linux|*-x86linux)
        add_matrix_row "bin/$b" "OPTIONAL" "$src" "$(sha256_of "bin/$b")" "CROSS_OS(sha256_verified;linux_exec_only)"
        ;;
    esac
  done
else
  echo "FAIL: unsupported host platform ${OS}/${ARCH} (refusing silent selftest skip)" >&2
  exit 1
fi

echo "=== 6. Controller Fail-Closed Negative Control ==="
set +e
./scripts/omega-halo-ctl __unsupported_cmd_probe__ >/dev/null 2>&1
CTL_UNK_RC=$?
set -e
[ "$CTL_UNK_RC" -eq 2 ] || { echo "FAIL: unsupported omega-halo-ctl command exited $CTL_UNK_RC (expected 2)" >&2; exit 1; }
add_matrix_row "ctl:unknown_cmd_neg_ctrl" "REQUIRED" "scripts/omega-halo-ctl" "$(sha256_of scripts/omega-halo-ctl)" "PASS(rc=2)"
echo "CTL FAIL-CLOSED PASS (unknown cmd rc=2)"

echo "=== 7. Zero Secret / PII Hygiene ==="
! grep -rnE --exclude=verify.sh 'BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|dhgmonkey94|gen-lang-client-' src/ scripts/ proofs/ docs/ README.md 2>/dev/null || { echo "FAIL: secret/account string found" >&2; exit 1; }
add_matrix_row "hygiene:zero_secrets" "REQUIRED" "src/+scripts/+proofs/+docs/+README" "-" "PASS"
echo "HYGIENE PASS"

echo "=== 8. Verification Target Matrix (${OS}/${ARCH}, strict_all=${STRICT_ALL}) ==="
printf '%-30s %-10s %-30s %-14s %s\n' "TARGET" "CLASS" "SOURCE" "SHA256_12" "RESULT"
for row in "${MATRIX_ROWS[@]}"; do
  IFS='|' read -r t c s h r <<< "$row"
  printf '%-30s %-10s %-30s %-14s %s\n' "$t" "$c" "$s" "${h:0:12}" "$r"
done

if [ "$STRICT_ALL" -eq 1 ] && [ "$OPTIONAL_UNMET" -gt 0 ]; then
  echo "FAIL: --strict-all active and ${OPTIONAL_UNMET} optional cross-host check(s) were unavailable" >&2
  exit 1
fi

echo "=== OMEGA-HALO VERIFY: ALL PASS (optional_unmet=${OPTIONAL_UNMET}) ==="
