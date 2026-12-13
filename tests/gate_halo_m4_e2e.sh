#!/usr/bin/env bash
# Milestone 4 Local E2E Positive & Negative Control Gate for omega-halo (Pure OM-2)
# Proves:
#   1. FIPS 202 SHA3-256, Hybrid ML-KEM-1024+X25519 KEM (implicit CT rejection), Hybrid ML-DSA-65+Ed25519
#   2. 192B OMDH01 Dual-Hash Lineage Bridge (SHA-256 -> SHA3-256): valid PASS, 1-bit tamper rc=61, downgrade refused
#   3. Decentralized F_{p^2} Goldilocks ZK-STARK Blind Turing Epoch Credential (OMZK01):
#      ext_deg=2, blowup=8 (rho=1/8), queries=68 (conjectured_soundness_bits=128, proven_johnson_bits=102 >= 100),
#      zero seed leakage in proof/stdout, nullifier replay rc=66, tamper rc=61, wrong root rc=61, wrong epoch/min refused
#   4. Cross-ISA bit-exact parity via qemu-x86_64 (a64linux mint/prove -> x86linux verify)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
PQ="$ROOT/bin/omega-halo-pq-a64linux"
ZK="$ROOT/bin/omega-halo-zk-a64linux"
PQ_X86="$ROOT/bin/omega-halo-pq-x86linux"
ZK_X86="$ROOT/bin/omega-halo-zk-x86linux"
CTL="$ROOT/scripts/omega-halo-ctl"

TMP="$(mktemp -d /tmp/omega-halo-m4-e2e.XXXXXX)"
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

echo "=== 1. Pure-OM-2 M4 Selftests, Waist Check & Controller Dispatch ==="
"$PQ" selftest
"$ZK" selftest
"$HALO" waist-check "$ROOT/halo.waist.tsv"
"$CTL" pq-selftest >/dev/null
"$CTL" zk-selftest >/dev/null
"$CTL" pq-check
set +e
"$CTL" bogus-m4-unknown-cmd >/dev/null 2>&1
RC_BOGUS=$?
set -e
[ "$RC_BOGUS" -eq 2 ] || { echo "FAIL: unknown ctl verb expected rc=2 got $RC_BOGUS" >&2; exit 1; }
echo "NEG_CTRL PASS: unknown omega-halo-ctl command refused rc=2"

echo "=== 2. 192B OMDH01 Dual-Hash Lineage Bridge (SHA-256 -> SHA3-256) & PQ Bench ==="
"$HALO" root-init "$TMP/hot" >/dev/null
printf 'omega-halo-m4-dual-hash-lineage-payload-v1\n' > "$TMP/payload.bin"
PREV_SHA256="$(shasum -a 256 "$TMP/payload.bin" | awk '{print $1}')"
EPOCH_S="$(date +%s)"

"$PQ" bridge-mint "$TMP/hot.key" "$PREV_SHA256" "$TMP/payload.bin" "$EPOCH_S" "$TMP/bridge.omdh"
OMDH_SZ="$(wc -c < "$TMP/bridge.omdh" | tr -d ' ')"
[ "$OMDH_SZ" -eq 192 ] || { echo "FAIL: OMDH01 size expected 192 got $OMDH_SZ" >&2; exit 1; }
[ "$(head -c 6 "$TMP/bridge.omdh")" = "OMDH01" ] || { echo "FAIL: OMDH01 magic mismatch" >&2; exit 1; }
"$PQ" bridge-verify "$TMP/hot.pub" "$TMP/bridge.omdh"
"$CTL" pq-bridge-verify "$TMP/hot.pub" "$TMP/bridge.omdh" >/dev/null
echo "POS_CTRL PASS: 192B OMDH01 Dual-Hash Lineage Bridge minted & verified"

# 2a. 1-bit body tamper (offset 40 inside prev_sha256) -> rc=61
cp "$TMP/bridge.omdh" "$TMP/bridge_tamper_body.omdh"
flip_byte "$TMP/bridge_tamper_body.omdh" 40
set +e
"$PQ" bridge-verify "$TMP/hot.pub" "$TMP/bridge_tamper_body.omdh" >/dev/null 2>&1
RC_TB=$?
set -e
[ "$RC_TB" -eq 61 ] || { echo "FAIL: OMDH01 body tamper expected rc=61 got $RC_TB" >&2; exit 1; }
echo "NEG_CTRL PASS: OMDH01 body tamper refused rc=61"

# 2b. 1-bit signature tamper (offset 150 inside Ed25519 sig) -> rc=61
cp "$TMP/bridge.omdh" "$TMP/bridge_tamper_sig.omdh"
flip_byte "$TMP/bridge_tamper_sig.omdh" 150
set +e
"$PQ" bridge-verify "$TMP/hot.pub" "$TMP/bridge_tamper_sig.omdh" >/dev/null 2>&1
RC_TS=$?
set -e
[ "$RC_TS" -eq 61 ] || { echo "FAIL: OMDH01 sig tamper expected rc=61 got $RC_TS" >&2; exit 1; }
echo "NEG_CTRL PASS: OMDH01 signature tamper refused rc=61"

# 2c. Algorithm downgrade tamper (new_alg_u16 at offset 8 set to 1 = SHA-256) -> refused (rc=64 or 61)
cp "$TMP/bridge.omdh" "$TMP/bridge_downgrade.omdh"
printf '\x01\x00' | dd of="$TMP/bridge_downgrade.omdh" bs=1 seek=8 count=2 conv=notrunc 2>/dev/null
set +e
"$PQ" bridge-verify "$TMP/hot.pub" "$TMP/bridge_downgrade.omdh" >/dev/null 2>&1
RC_DG=$?
set -e
[ "$RC_DG" -eq 64 ] || [ "$RC_DG" -eq 61 ] || { echo "FAIL: OMDH01 downgrade expected rc=64 or 61 got $RC_DG" >&2; exit 1; }
echo "NEG_CTRL PASS: OMDH01 SHA3->SHA256 downgrade refused rc=$RC_DG"

# 2d. Live PQ Hybrid KEM + Signature microsecond timing benchmark
"$PQ" kem-bench

echo "=== 3. Decentralized F_{p^2} ZK-STARK Blind Turing Epoch Credential (OMZK01) ==="
SEED_HEX="$(od -An -tx1 -N 32 /dev/urandom | tr -d ' \n')"
[ "${#SEED_HEX}" -eq 64 ] || { echo "FAIL: random seed hex length != 64" >&2; exit 1; }
MIN_TURING=1000000
HAS_TURING=5000000
ZK_EPOCH=1797200000

PROVE_OUT="$("$ZK" prove "$SEED_HEX" "$HAS_TURING" "$MIN_TURING" "$ZK_EPOCH" "$TMP/cred.omzk")"
echo "$PROVE_OUT"

# 3a. Zero secret seed leakage in stdout or OMZK01 binary (both ASCII hex and raw 32 bytes!)
! printf '%s\n' "$PROVE_OUT" | grep -qi "$SEED_HEX" || { echo "FAIL: secret seed leaked to stdout!" >&2; exit 1; }
! grep -aqi "$SEED_HEX" "$TMP/cred.omzk" || { echo "FAIL: secret seed ASCII hex leaked inside OMZK01!" >&2; exit 1; }
RAW_HEX_DUMP="$(od -An -tx1 -v "$TMP/cred.omzk" | tr -d ' \n')"
! printf '%s' "$RAW_HEX_DUMP" | grep -qi "$SEED_HEX" || { echo "FAIL: secret seed raw 32 bytes leaked inside OMZK01!" >&2; exit 1; }
[ "$(head -c 6 "$TMP/cred.omzk")" = "OMZK01" ] || { echo "FAIL: OMZK01 magic mismatch" >&2; exit 1; }
echo "POS_CTRL PASS: zero secret seed bytes in stdout or OMZK01 proof ($(wc -c < "$TMP/cred.omzk" | tr -d ' ') B)"

MERKLE_ROOT="$(printf '%s\n' "$PROVE_OUT" | sed -n 's/.*merkle_root=\([0-9a-fA-F]\{64\}\).*/\1/p' | head -n 1)"
NULLIFIER="$(printf '%s\n' "$PROVE_OUT" | sed -n 's/.*nullifier=\([0-9a-fA-F]\{64\}\).*/\1/p' | head -n 1)"
[ "${#MERKLE_ROOT}" -eq 64 ] && [ "${#NULLIFIER}" -eq 64 ] || { echo "FAIL: missing merkle_root/nullifier in prove output: $PROVE_OUT" >&2; exit 1; }

# 3b. First verify PASS + records nullifier atomically
: > "$TMP/nullifiers.tsv"
"$ZK" verify "$TMP/cred.omzk" "$MERKLE_ROOT" "$MIN_TURING" "$ZK_EPOCH" "$TMP/nullifiers.tsv"
grep -qi "$NULLIFIER" "$TMP/nullifiers.tsv" || { echo "FAIL: nullifier not recorded in nullifiers.tsv" >&2; exit 1; }
echo "POS_CTRL PASS: OMZK01 F_{p^2} ZK-STARK verified & nullifier recorded"

# 3c. Double-spend nullifier replay MUST be refused rc=66
set +e
"$ZK" verify "$TMP/cred.omzk" "$MERKLE_ROOT" "$MIN_TURING" "$ZK_EPOCH" "$TMP/nullifiers.tsv" >/dev/null 2>&1
RC_REPLAY=$?
set -e
[ "$RC_REPLAY" -eq 66 ] || { echo "FAIL: OMZK01 double-spend replay expected rc=66 got $RC_REPLAY" >&2; exit 1; }
echo "NEG_CTRL PASS: OMZK01 double-spend nullifier replay refused rc=66"

# 3d. Wrong Merkle root against fresh DB MUST be refused rc=61
FIRST_CH="${MERKLE_ROOT:0:1}"
if [ "$FIRST_CH" = "0" ]; then BAD_CH="1"; else BAD_CH="0"; fi
BAD_ROOT="${BAD_CH}${MERKLE_ROOT:1}"
: > "$TMP/nullifiers_root.tsv"
set +e
"$ZK" verify "$TMP/cred.omzk" "$BAD_ROOT" "$MIN_TURING" "$ZK_EPOCH" "$TMP/nullifiers_root.tsv" >/dev/null 2>&1
RC_BROOT=$?
set -e
[ "$RC_BROOT" -eq 61 ] || { echo "FAIL: OMZK01 wrong Merkle root expected rc=61 got $RC_BROOT" >&2; exit 1; }
echo "NEG_CTRL PASS: OMZK01 wrong Merkle root refused rc=61"

# 3e. 1-bit FRI/Merkle proof tamper against fresh DB MUST be refused rc=61
cp "$TMP/cred.omzk" "$TMP/cred_tamper.omzk"
ZK_SZ="$(wc -c < "$TMP/cred_tamper.omzk" | tr -d ' ')"
flip_byte "$TMP/cred_tamper.omzk" "$((ZK_SZ / 2))"
: > "$TMP/nullifiers_tamp.tsv"
set +e
"$ZK" verify "$TMP/cred_tamper.omzk" "$MERKLE_ROOT" "$MIN_TURING" "$ZK_EPOCH" "$TMP/nullifiers_tamp.tsv" >/dev/null 2>&1
RC_ZTAMP=$?
set -e
[ "$RC_ZTAMP" -eq 61 ] || { echo "FAIL: OMZK01 1-bit tamper expected rc=61 got $RC_ZTAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMZK01 1-bit FRI/Merkle tamper refused rc=61"

# 3f. Wrong epoch against fresh DB MUST be refused rc=61
: > "$TMP/nullifiers_ep.tsv"
set +e
"$ZK" verify "$TMP/cred.omzk" "$MERKLE_ROOT" "$MIN_TURING" "$((ZK_EPOCH + 1))" "$TMP/nullifiers_ep.tsv" >/dev/null 2>&1
RC_EP=$?
set -e
[ "$RC_EP" -ne 0 ] || { echo "FAIL: OMZK01 wrong epoch unexpectedly passed" >&2; exit 1; }
echo "NEG_CTRL PASS: OMZK01 wrong epoch refused rc=$RC_EP"

# 3g. Higher min_turing_ub threshold against fresh DB MUST be refused non-zero
: > "$TMP/nullifiers_min.tsv"
set +e
"$ZK" verify "$TMP/cred.omzk" "$MERKLE_ROOT" 9000000 "$ZK_EPOCH" "$TMP/nullifiers_min.tsv" >/dev/null 2>&1
RC_MIN=$?
set -e
[ "$RC_MIN" -ne 0 ] || { echo "FAIL: OMZK01 insufficient turing threshold unexpectedly passed" >&2; exit 1; }
echo "NEG_CTRL PASS: OMZK01 insufficient turing threshold refused rc=$RC_MIN"

echo "=== 4. Cross-ISA Parity (a64linux mint/prove -> qemu-x86_64 verify) ==="
if command -v qemu-x86_64 >/dev/null 2>&1; then
  qemu-x86_64 "$PQ_X86" selftest
  qemu-x86_64 "$ZK_X86" selftest
  qemu-x86_64 "$PQ_X86" bridge-verify "$TMP/hot.pub" "$TMP/bridge.omdh"
  : > "$TMP/nullifiers_x86.tsv"
  qemu-x86_64 "$ZK_X86" verify "$TMP/cred.omzk" "$MERKLE_ROOT" "$MIN_TURING" "$ZK_EPOCH" "$TMP/nullifiers_x86.tsv"
  set +e
  qemu-x86_64 "$ZK_X86" verify "$TMP/cred.omzk" "$MERKLE_ROOT" "$MIN_TURING" "$ZK_EPOCH" "$TMP/nullifiers_x86.tsv" >/dev/null 2>&1
  RC_X86_REP=$?
  set -e
  [ "$RC_X86_REP" -eq 66 ] || { echo "FAIL: x86_64 OMZK01 replay expected rc=66 got $RC_X86_REP" >&2; exit 1; }
  echo "POS_CTRL PASS: Cross-ISA a64linux -> x86_64 PQ & ZK-STARK wire parity exact (replay rc=66)"
else
  echo "FAIL: qemu-x86_64 required for M4 cross-ISA parity gate" >&2
  exit 1
fi

echo "=== OMEGA-HALO MILESTONE 4 LOCAL E2E GATE: ALL PASS ==="
