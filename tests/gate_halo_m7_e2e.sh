#!/usr/bin/env bash
# Milestone 7 Air-Gapped Zero-Lean Closed-Loop E2E Gate for omega-halo (Pure OM-2)
# Proves under strict env -i PATH=/usr/bin:/bin (Lean ABSENT, zero GCP/GitHub/DNS):
#   1. Air-gapped Zero-Lean Seed Bootstrap (omega-halo-seed seal/verify, 1-bit tamper rc=61,
#      URL/traversal net_deps>0 rc=64, fresh recompile of omega-halo-upgrade from staged .om via
#      omc alone, Pure-OM-2 evidentia_kernel verification of ALL 5 halo_m3..m7.espec zero-axiom
#      OMEV01 bundles with ZERO Lean, and read-only patterns.ompt01 verification)
#   2. Rogue-Quorum Backdoor Halted + Verified Atomic Hot-Swap (omega-halo-upgrade: 384B OMUP01,
#      counter-proof veto rc=63, COLD_GUARDIAN veto rc=63, local OMPR01 pin rc=65, immature
#      timelock rc=62, 1-bit tamper rc=61, mature unvetoed atomic hot-swap rc=0 + live exec)
#   3. Air-Gapped Encrypted OMDT01 DTN + CRDT Convergence (0600 encrypted bundle with zero
#      plaintext marker on disk, offline copy -> drain bit-exact -> CRDT merge identical root,
#      1-bit tamper rc=61, expired TTL rc=62, hop overflow rc=64)
#   4. Cross-ISA qemu-x86_64 parity across omega-halo-{upgrade,dtn,seed}-x86linux
#   5. omega-halo-ctl M7 dispatch (upgrade/dtn/seed/immortal-check) and unknown verb rc=2
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
CRDT="$ROOT/bin/omega-halo-crdt-a64linux"
REPL="$ROOT/bin/omega-halo-repl-a64linux"
UPGRADE="$ROOT/bin/omega-halo-upgrade-a64linux"
UPGRADE_X86="$ROOT/bin/omega-halo-upgrade-x86linux"
DTN="$ROOT/bin/omega-halo-dtn-a64linux"
DTN_X86="$ROOT/bin/omega-halo-dtn-x86linux"
SEED="$ROOT/bin/omega-halo-seed-a64linux"
SEED_X86="$ROOT/bin/omega-halo-seed-x86linux"
CTL="$ROOT/scripts/omega-halo-ctl"

OMC_BIN="${OMC:-$HOME/workspace/p2126/bin/omc}"
[ -x "$OMC_BIN" ] || OMC_BIN="$HOME/omega-mv/seed/out/omc"
EV_FRONT="$HOME/workspace/omega-evidentia/build/evidentia_frontend"
EV_KERN="$HOME/workspace/omega-evidentia/build/evidentia_kernel"
OMPT_REAL="$HOME/workspace/omega-immortal/docs/evidence/patterns.ompt01"

unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

TMP="$(mktemp -d /tmp/omega-halo-m7-e2e.XXXXXX)"
cleanup() {
  rm -rf "$TMP"
}
trap cleanup EXIT

# Deterministic 256/256 byte flip (XOR 0xff) eliminating any 1/256 constant-overwrite flake
flip_byte() {
  local file="$1" off="$2" old_hex new_dec
  old_hex="$(od -An -tx1 -j "$off" -N 1 "$file" | tr -d ' \n')"
  [ -n "$old_hex" ] || { echo "FAIL: flip_byte could not read offset $off of $file" >&2; exit 1; }
  new_dec=$(( 0x$old_hex ^ 0xff ))
  printf "\\$(printf '%03o' "$new_dec")" | dd of="$file" bs=1 seek="$off" count=1 conv=notrunc 2>/dev/null
}

command -v qemu-x86_64 >/dev/null 2>&1 || { echo "FAIL: qemu-x86_64 required for M7 cross-ISA parity" >&2; exit 1; }
[ -x "$OMC_BIN" ] || { echo "FAIL: pinned omc missing" >&2; exit 1; }
[ -x "$EV_FRONT" ] && [ -x "$EV_KERN" ] || { echo "FAIL: omega-evidentia binaries missing" >&2; exit 1; }
[ -f "$OMPT_REAL" ] || { echo "FAIL: read-only patterns.ompt01 missing" >&2; exit 1; }

echo "=== 1. Pure-OM-2 M7 Selftests, Waist Check & Controller Dispatch ==="
"$UPGRADE" selftest
"$DTN" selftest
"$SEED" selftest
"$HALO" waist-check "$ROOT/halo.waist.tsv"
"$CTL" upgrade-selftest >/dev/null
"$CTL" dtn-selftest >/dev/null
"$CTL" seed-selftest >/dev/null
"$CTL" immortal-check
set +e
"$CTL" bogus-m7-unknown-cmd >/dev/null 2>&1
RC_BOGUS=$?
set -e
[ "$RC_BOGUS" -eq 2 ] || { echo "FAIL: unknown ctl verb expected rc=2 got $RC_BOGUS" >&2; exit 1; }
echo "NEG_CTRL PASS: unknown omega-halo-ctl command refused rc=2"

echo "=== 2. Air-Gapped Zero-Lean Seed Bootstrap (env -i PATH=/usr/bin:/bin, ZERO Lean/Cloud/DNS) ==="
env -i PATH=/usr/bin:/bin sh -c '! command -v lean >/dev/null 2>&1' || { echo "FAIL: lean unexpectedly present in No-Lean PATH" >&2; exit 1; }
echo "NO_LEAN_ENV PASS: lean is strictly absent in PATH=/usr/bin:/bin"

AIRGAP="$TMP/airgap"
mkdir -p "$AIRGAP/tools" "$AIRGAP/data" "$AIRGAP/proofs" "$AIRGAP/src/crypto"
cp "$OMC_BIN" "$AIRGAP/tools/omc"
cp "$EV_FRONT" "$AIRGAP/tools/evidentia_frontend"
cp "$EV_KERN" "$AIRGAP/tools/evidentia_kernel"
chmod +x "$AIRGAP/tools/omc" "$AIRGAP/tools/evidentia_frontend" "$AIRGAP/tools/evidentia_kernel"
cp "$OMPT_REAL" "$AIRGAP/data/patterns.ompt01"
for m in m3 m4 m5 m6 m7; do
  cp "$ROOT/proofs/halo_${m}.espec" "$AIRGAP/proofs/halo_${m}.espec"
done
for f in src/crypto/sha256.om src/crypto/sha512.om src/crypto/ed25519.om src/crypto/ed_sign.om \
         src/plat_linux.om src/util.om src/halo_immortal_policy.om src/halo_upgrade.om; do
  cp "$ROOT/$f" "$AIRGAP/$f"
done

# Build deterministic manifest (role\tsha256\trel_path) with zero URLs / zero traversal
MANIFEST="$TMP/immortal_seed.tsv"
add_seed_entry() {
  local role="$1" rel="$2" h
  h="$(shasum -a 256 "$AIRGAP/$rel" | awk '{print $1}')"
  printf '%s\t%s\t%s\n' "$role" "$h" "$rel" >> "$MANIFEST"
}
: > "$MANIFEST"
add_seed_entry "omc" "tools/omc"
add_seed_entry "omev_kernel" "tools/evidentia_kernel"
add_seed_entry "source" "tools/evidentia_frontend"
add_seed_entry "ompt01" "data/patterns.ompt01"
for m in m3 m4 m5 m6 m7; do
  add_seed_entry "espec" "proofs/halo_${m}.espec"
done
for f in src/crypto/sha256.om src/crypto/sha512.om src/crypto/ed25519.om src/crypto/ed_sign.om \
         src/plat_linux.om src/util.om src/halo_immortal_policy.om src/halo_upgrade.om; do
  add_seed_entry "source" "$f"
done

"$HALO" root-init "$TMP/seed_owner" >/dev/null
env -i PATH=/usr/bin:/bin "$SEED" seal "$TMP/seed_owner.key" "$AIRGAP" "$MANIFEST" "$TMP/immortal_seed.sig"
SEED_VER="$(env -i PATH=/usr/bin:/bin "$SEED" verify "$TMP/seed_owner.pub" "$AIRGAP" "$MANIFEST" "$TMP/immortal_seed.sig")"
echo "$SEED_VER"
printf '%s\n' "$SEED_VER" | grep -q 'IMMORTAL SEED VERIFY PASS' || { echo "FAIL: seed verify failed" >&2; exit 1; }
printf '%s\n' "$SEED_VER" | grep -q 'net_deps=0' || { echo "FAIL: seed verify missing net_deps=0" >&2; exit 1; }
echo "POS_CTRL PASS: Air-gapped seed manifest sealed & verified under env -i (net_deps=0)"

# 2a. 1-bit tamper of a staged file -> rc=61
cp -a "$AIRGAP" "$TMP/airgap_tamper"
flip_byte "$TMP/airgap_tamper/data/patterns.ompt01" 40
set +e
env -i PATH=/usr/bin:/bin "$SEED" verify "$TMP/seed_owner.pub" "$TMP/airgap_tamper" "$MANIFEST" "$TMP/immortal_seed.sig" >/dev/null 2>&1
RC_STAMP=$?
set -e
[ "$RC_STAMP" -eq 61 ] || { echo "FAIL: seed 1-bit file tamper expected rc=61 got $RC_STAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: Air-gapped seed 1-bit file tamper refused rc=61"

# 2b. Network URL in manifest -> rc=64 (net_deps > 0)
cp "$MANIFEST" "$TMP/bad_url_manifest.tsv"
printf 'source\t0000000000000000000000000000000000000000000000000000000000000000\thttps://example.invalid/cloud.om\n' >> "$TMP/bad_url_manifest.tsv"
set +e
env -i PATH=/usr/bin:/bin "$SEED" seal "$TMP/seed_owner.key" "$AIRGAP" "$TMP/bad_url_manifest.tsv" "$TMP/bad_url.sig" >/dev/null 2>&1
RC_URL=$?
set -e
[ "$RC_URL" -eq 64 ] || { echo "FAIL: cloud URL in seed manifest expected rc=64 got $RC_URL" >&2; exit 1; }
echo "NEG_CTRL PASS: Network URL in seed manifest refused rc=64 (zero cloud deps)"

# 2c. Fresh self-reproducing recompile of omega-halo-upgrade using ONLY staged omc under env -i PATH=/usr/bin:/bin
env -i PATH=/usr/bin:/bin sh -c '
  {
    printf "om2\n"
    cat "$1/src/crypto/sha256.om" "$1/src/crypto/sha512.om" "$1/src/crypto/ed25519.om" "$1/src/crypto/ed_sign.om" \
        "$1/src/plat_linux.om" "$1/src/util.om" "$1/src/halo_immortal_policy.om" "$1/src/halo_upgrade.om"
  } | "$1/tools/omc" > "$2"
' _ "$AIRGAP" "$TMP/rebuilt_upgrade"
chmod 0755 "$TMP/rebuilt_upgrade"
env -i PATH=/usr/bin:/bin "$TMP/rebuilt_upgrade" selftest
echo "POS_CTRL PASS: Fresh Pure-OM-2 recompile of omega-halo-upgrade succeeded under No-Lean air-gap"

# 2d. Verify ALL 5 OMEV01 proof bundles (m3..m7) via Pure-OM-2 evidentia_kernel under env -i (ZERO Lean!)
for m in m3 m4 m5 m6 m7; do
  env -i PATH=/usr/bin:/bin "$AIRGAP/tools/evidentia_frontend" emit \
    "$AIRGAP/proofs/halo_${m}.espec" "$TMP/omev_${m}.omev" "$TMP/omev_${m}.lean" >/dev/null
  KOUT="$(env -i PATH=/usr/bin:/bin "$AIRGAP/tools/evidentia_kernel" --verify "$TMP/omev_${m}.omev")"
  echo "NO_LEAN_OMEV01_${m}: $KOUT"
  printf '%s\n' "$KOUT" | grep -Fq 'axioms_mask=0x0000000000000000' || { echo "FAIL: ${m} non-zero axioms_mask" >&2; exit 1; }
  printf '%s\n' "$KOUT" | grep -Fq 'used_axioms=NONE' || { echo "FAIL: ${m} used_axioms not NONE" >&2; exit 1; }
done
echo "POS_CTRL PASS: ALL 5 OMEV01 proof suites (m3..m7) verified zero-axiom under strict No-Lean env -i"

# 2e. Verify read-only patterns.ompt01 under env -i
env -i PATH=/usr/bin:/bin "$REPL" verify-ompt01 "$AIRGAP/data/patterns.ompt01"

echo "=== 3. Rogue-Quorum Backdoor Halted (Veto + Pin + Timelock) & Verified Atomic Hot-Swap (OMUP01) ==="
"$HALO" root-init "$TMP/w1" >/dev/null
"$HALO" root-init "$TMP/w2" >/dev/null
"$HALO" root-init "$TMP/w3" >/dev/null
"$HALO" root-init "$TMP/cold" >/dev/null
"$HALO" root-init "$TMP/watchdog" >/dev/null
W2_PUB="$(cat "$TMP/w2.pub")"
W3_PUB="$(cat "$TMP/w3.pub")"
COLD_PUB="$(cat "$TMP/cold.pub")"

cp "$ROOT/bin/omega-halo-targets-a64linux" "$TMP/target_bin"
V1_SHA="$(shasum -a 256 "$TMP/target_bin" | awk '{print $1}')"
CAND_SHA="$(shasum -a 256 "$TMP/rebuilt_upgrade" | awk '{print $1}')"
[ "$V1_SHA" != "$CAND_SHA" ] || { echo "FAIL: baseline and candidate binary hashes unexpectedly identical" >&2; exit 1; }

OMSC_HEX="$(shasum -a 256 "$MANIFEST" | awk '{print $1}')"
OMEV_HEX="$(shasum -a 256 "$TMP/omev_m7.omev" | awk '{print $1}')"
IR_HEX="$(shasum -a 256 "$ROOT/artifacts/halo_immortal_policy.oir" | awk '{print $1}')"

PROP_S=1797000000
TLOCK_S=86400
NOW_IMMATURE=1797010000
NOW_MATURE=1797100000
STAKE_UB=20000000

"$UPGRADE" mint "$TMP/w1.key" "$W2_PUB" "$W3_PUB" "$COLD_PUB" \
  "$PROP_S" "$TLOCK_S" "$STAKE_UB" "$TMP/rebuilt_upgrade" "$OMSC_HEX" "$OMEV_HEX" "$IR_HEX" "$TMP/cand.omup"
UP_SZ="$(wc -c < "$TMP/cand.omup" | tr -d ' ')"
[ "$UP_SZ" -eq 384 ] || { echo "FAIL: OMUP01 size expected 384 got $UP_SZ" >&2; exit 1; }
[ "$(head -c 6 "$TMP/cand.omup")" = "OMUP01" ] || { echo "FAIL: OMUP01 magic mismatch" >&2; exit 1; }

# Mint counter-proof veto (is_cold=0) & COLD_GUARDIAN veto (is_cold=1)
"$UPGRADE" veto-mint "$TMP/watchdog.key" 0 "$CAND_SHA" 1 "$TMP/cproof.veto"
"$UPGRADE" veto-mint "$TMP/cold.key" 1 "$CAND_SHA" 2 "$TMP/cold.veto"

assert_target_untouched() {
  local cur
  cur="$(shasum -a 256 "$TMP/target_bin" | awk '{print $1}')"
  [ "$cur" = "$V1_SHA" ] || { echo "FAIL: target_bin was modified during refused upgrade!" >&2; exit 1; }
}

# 3a. Counter-proof veto halts rogue quorum -> rc=63
set +e
OUT_CP="$("$UPGRADE" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin" "$NOW_MATURE" 0 1 "$TMP/cproof.veto" 2>&1)"
RC_CP=$?
set -e
[ "$RC_CP" -eq 63 ] || { echo "FAIL: counter-proof veto expected rc=63 got $RC_CP ($OUT_CP)" >&2; exit 1; }
assert_target_untouched
echo "NEG_CTRL PASS: Rogue quorum halted by counter-proof veto rc=63 (target untouched)"

# 3b. COLD_GUARDIAN veto halts rogue quorum -> rc=63
set +e
OUT_CG="$("$UPGRADE" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin" "$NOW_MATURE" 0 1 "$TMP/cold.veto" 2>&1)"
RC_CG=$?
set -e
[ "$RC_CG" -eq 63 ] || { echo "FAIL: COLD_GUARDIAN veto expected rc=63 got $RC_CG ($OUT_CG)" >&2; exit 1; }
assert_target_untouched
echo "NEG_CTRL PASS: Rogue quorum halted by COLD_GUARDIAN veto rc=63 (target untouched)"

# 3c. Local OMPR01 pin sovereignty (pin=1, owner_ok=0) -> rc=65
set +e
OUT_PIN="$("$UPGRADE" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin" "$NOW_MATURE" 1 0 none 2>&1)"
RC_PIN=$?
set -e
[ "$RC_PIN" -eq 65 ] || { echo "FAIL: local OMPR01 pin expected rc=65 got $RC_PIN ($OUT_PIN)" >&2; exit 1; }
assert_target_untouched
echo "NEG_CTRL PASS: Local OMPR01 pin sovereignty halted unconsented upgrade rc=65 (target untouched)"

# 3d. Immature timelock -> rc=62
set +e
OUT_TL="$("$UPGRADE" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin" "$NOW_IMMATURE" 0 1 none 2>&1)"
RC_TL=$?
set -e
[ "$RC_TL" -eq 62 ] || { echo "FAIL: immature timelock expected rc=62 got $RC_TL ($OUT_TL)" >&2; exit 1; }
assert_target_untouched
echo "NEG_CTRL PASS: Immature timelock refused rc=62 (target untouched)"

# 3e. 1-bit OMUP01 signature tamper -> rc=61
cp "$TMP/cand.omup" "$TMP/cand_tamper.omup"
flip_byte "$TMP/cand_tamper.omup" 340
set +e
"$UPGRADE" apply "$TMP/cand_tamper.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin" "$NOW_MATURE" 0 1 none >/dev/null 2>&1
RC_UTAMP=$?
set -e
[ "$RC_UTAMP" -eq 61 ] || { echo "FAIL: OMUP01 1-bit tamper expected rc=61 got $RC_UTAMP" >&2; exit 1; }
assert_target_untouched
echo "NEG_CTRL PASS: OMUP01 1-bit signature tamper refused rc=61 (target untouched)"

# 3f. Valid mature unvetoed OMUP01 -> atomic hot-swap PASS (rc=0) + execute upgraded binary!
OUT_HOT="$("$UPGRADE" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin" "$NOW_MATURE" 1 1 none)"
echo "$OUT_HOT"
printf '%s\n' "$OUT_HOT" | grep -q 'OMUP01 HOTSWAP PASS' || { echo "FAIL: expected OMUP01 HOTSWAP PASS" >&2; exit 1; }
[ "$(shasum -a 256 "$TMP/target_bin" | awk '{print $1}')" = "$CAND_SHA" ] || { echo "FAIL: hot-swapped binary SHA mismatch" >&2; exit 1; }
env -i PATH=/usr/bin:/bin "$TMP/target_bin" selftest
echo "POS_CTRL PASS: Verified mature OMUP01 atomically hot-swapped target_bin & executed cleanly"

echo "=== 4. Air-Gapped Encrypted OMDT01 DTN Sync + Confluent CRDT Convergence ==="
"$HALO" root-init "$TMP/p1" >/dev/null
"$HALO" root-init "$TMP/p2" >/dev/null
P1_PUB="$(cat "$TMP/p1.pub")"
P2_PUB="$(cat "$TMP/p2.pub")"

cat > "$TMP/node_a.tsv" <<EOF
$P1_PUB	4000000	0	20	5000000	1	3
EOF
cat > "$TMP/node_b.tsv" <<EOF
$P2_PUB	6000000	0	21	5000000	1	3
EOF

PSK="$(od -An -tx1 -N 32 /dev/urandom | tr -d ' \n')"
NOW_DTN=1797200000
EXP_DTN=1797286400
mkdir -p "$TMP/dtn_a" "$TMP/dtn_b"

ENQ_OUT="$("$DTN" enqueue "$TMP/dtn_a/delta.omdt" "$PSK" 1 8 "$EXP_DTN" "$TMP/node_a.tsv")"
echo "$ENQ_OUT"
[ "$(head -c 6 "$TMP/dtn_a/delta.omdt")" = "OMDT01" ] || { echo "FAIL: OMDT01 magic mismatch" >&2; exit 1; }
MODE="$(stat -c '%a' "$TMP/dtn_a/delta.omdt")"
[ "$MODE" = "600" ] || { echo "FAIL: OMDT01 file mode expected 600 got $MODE" >&2; exit 1; }
! grep -aq "$P1_PUB" "$TMP/dtn_a/delta.omdt" || { echo "FAIL: plaintext CRDT pubkey leaked into OMDT01 file!" >&2; exit 1; }
echo "POS_CTRL PASS: OMDT01 encrypted bundle written mode=0600 with zero plaintext on disk"

# Air-gapped offline copy to isolated Node B & drain + CRDT convergence check
cp "$TMP/dtn_a/delta.omdt" "$TMP/dtn_b/delta.omdt"
DRN_OUT="$("$DTN" drain "$TMP/dtn_b/delta.omdt" "$PSK" "$NOW_DTN" "$TMP/drained_a.tsv")"
echo "$DRN_OUT"
cmp -s "$TMP/node_a.tsv" "$TMP/drained_a.tsv" || { echo "FAIL: drained OMDT01 payload mismatch" >&2; exit 1; }

"$CRDT" merge "$TMP/node_a.tsv" "$TMP/node_b.tsv" "$TMP/merged_direct.tsv"
"$CRDT" merge "$TMP/node_b.tsv" "$TMP/drained_a.tsv" "$TMP/merged_dtn.tsv"
R_DIR="$("$CRDT" root "$TMP/merged_direct.tsv")"
R_DTN="$("$CRDT" root "$TMP/merged_dtn.tsv")"
[ "$R_DIR" = "$R_DTN" ] || { echo "FAIL: air-gapped DTN CRDT merge diverged ($R_DIR != $R_DTN)" >&2; exit 1; }
echo "POS_CTRL PASS: Air-gapped OMDT01 drain & CRDT merge converged bit-identically ($R_DTN)"

# 4a. 1-bit tamper in OMDT01 ciphertext -> rc=61
cp "$TMP/dtn_b/delta.omdt" "$TMP/dtn_b/tamper.omdt"
flip_byte "$TMP/dtn_b/tamper.omdt" 95
set +e
"$DTN" drain "$TMP/dtn_b/tamper.omdt" "$PSK" "$NOW_DTN" "$TMP/bad_tamp.tsv" >/dev/null 2>&1
RC_DTAMP=$?
set -e
[ "$RC_DTAMP" -eq 61 ] || { echo "FAIL: OMDT01 1-bit tamper expected rc=61 got $RC_DTAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMDT01 1-bit tamper refused rc=61"

# 4b. Expired TTL (now_s > expires_s) -> rc=62
set +e
"$DTN" drain "$TMP/dtn_b/delta.omdt" "$PSK" "$((EXP_DTN + 1))" "$TMP/bad_exp.tsv" >/dev/null 2>&1
RC_DEXP=$?
set -e
[ "$RC_DEXP" -eq 62 ] || { echo "FAIL: OMDT01 expired TTL expected rc=62 got $RC_DEXP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMDT01 expired TTL refused rc=62"

# 4c. Hop overflow (hop > max_hops) -> rc=64
set +e
"$DTN" enqueue "$TMP/dtn_a/bad_hop.omdt" "$PSK" 9 8 "$EXP_DTN" "$TMP/node_a.tsv" >/dev/null 2>&1
RC_DHOP=$?
set -e
[ "$RC_DHOP" -eq 64 ] || { echo "FAIL: OMDT01 hop overflow expected rc=64 got $RC_DHOP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMDT01 hop overflow refused rc=64"

echo "=== 5. Cross-ISA Parity (qemu-x86_64 across upgrade, dtn & seed) ==="
qemu-x86_64 "$UPGRADE_X86" selftest
qemu-x86_64 "$DTN_X86" selftest
qemu-x86_64 "$SEED_X86" selftest
qemu-x86_64 "$SEED_X86" verify "$TMP/seed_owner.pub" "$AIRGAP" "$MANIFEST" "$TMP/immortal_seed.sig"
qemu-x86_64 "$DTN_X86" drain "$TMP/dtn_b/delta.omdt" "$PSK" "$NOW_DTN" "$TMP/drained_x86.tsv"
cmp -s "$TMP/node_a.tsv" "$TMP/drained_x86.tsv"
cp "$ROOT/bin/omega-halo-targets-a64linux" "$TMP/target_bin_x86"
set +e
qemu-x86_64 "$UPGRADE_X86" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin_x86" "$NOW_MATURE" 0 1 "$TMP/cproof.veto" >/dev/null 2>&1
RC_X86_VETO=$?
set -e
[ "$RC_X86_VETO" -eq 63 ] || { echo "FAIL: x86_64 counter-proof veto expected rc=63 got $RC_X86_VETO" >&2; exit 1; }
qemu-x86_64 "$UPGRADE_X86" apply "$TMP/cand.omup" "$TMP/rebuilt_upgrade" "$TMP/target_bin_x86" "$NOW_MATURE" 0 1 none
cmp -s "$TMP/target_bin_x86" "$TMP/rebuilt_upgrade"
echo "POS_CTRL PASS: Cross-ISA qemu-x86_64 parity verified across OMUP01 (veto=63, hotswap=0), OMDT01, and immortal seed"

echo "=== OMEGA-HALO MILESTONE 7 AIR-GAPPED ZERO-LEAN CLOSED-LOOP E2E GATE: ALL PASS ==="
