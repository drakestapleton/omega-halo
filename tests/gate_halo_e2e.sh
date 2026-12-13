#!/usr/bin/env bash
# Live End-to-End Positive & Negative Control Gate for Omega Halo (Pure OM-2)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
EXIT_BIN="$ROOT/bin/omega-halo-exit-a64linux"
CLI_BIN="$ROOT/bin/omega-halo-client-a64linux"
TMP="$(mktemp -d /tmp/omega-halo-e2e.XXXXXX)"
PIDS=()
cleanup() {
  for p in "${PIDS[@]:-}"; do
    kill "$p" 2>/dev/null || true
  done
  rm -rf "$TMP"
}
trap cleanup EXIT

# Deterministically invert 1 byte at offset so tamper is guaranteed 256/256 times
# even when the original random byte happens to equal a fixed constant (e.g. 0xff).
flip_byte() {
  local file="$1" off="$2" old_hex new_dec
  old_hex="$(od -An -tx1 -j "$off" -N 1 "$file" | tr -d ' \n')"
  [ -n "$old_hex" ] || { echo "FAIL: flip_byte could not read offset $off of $file" >&2; exit 1; }
  new_dec=$(( 0x$old_hex ^ 0xff ))
  printf "\\$(printf '%03o' "$new_dec")" | dd of="$file" bs=1 seek="$off" count=1 conv=notrunc 2>/dev/null
}

echo "=== 1. Native Selftests ==="
"$HALO" selftest
"$EXIT_BIN" selftest
"$CLI_BIN" selftest

echo "=== 2. Two-Zone Personal Realm (192B OMPR01) Positive + Foreign + Strand + Reserved Tamper ==="
STRAND_HEX="0102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f20"
"$HALO" root-init "$TMP/alice_root"
"$HALO" root-init "$TMP/bob_root"
"$HALO" droid-create "$TMP/alice_root.key" "$TMP/alice_droid" "$STRAND_HEX"
CERT_SZ="$(wc -c < "$TMP/alice_droid.ompr" | tr -d ' ')"
[ "$CERT_SZ" -eq 192 ] || { echo "FAIL: OMPR01 cert size expected 192 got $CERT_SZ"; exit 1; }
GOT_STRAND="$(od -An -tx1 -j 72 -N 32 "$TMP/alice_droid.ompr" | tr -d ' \n')"
[ "$GOT_STRAND" = "$STRAND_HEX" ] || { echo "FAIL: OMPR01 strand_h[72..103] mismatch: $GOT_STRAND != $STRAND_HEX"; exit 1; }
echo "POS_CTRL PASS: 192B OMPR01 preserves full 32B strand_h[72..103]"
"$HALO" droid-verify "$TMP/alice_root.pub" "$TMP/alice_droid.ompr"

set +e
"$HALO" droid-verify "$TMP/bob_root.pub" "$TMP/alice_droid.ompr"
RC_FOREIGN=$?
set -e
[ "$RC_FOREIGN" -eq 61 ] || { echo "FAIL: foreign root did not return 61 (got $RC_FOREIGN)"; exit 1; }
echo "NEG_CTRL PASS: foreign root refused rc=$RC_FOREIGN"

cp "$TMP/alice_droid.ompr" "$TMP/alice_droid_tamper.ompr"
flip_byte "$TMP/alice_droid_tamper.ompr" 12
set +e
"$HALO" droid-verify "$TMP/alice_root.pub" "$TMP/alice_droid_tamper.ompr"
RC_TAMP=$?
set -e
[ "$RC_TAMP" -eq 61 ] || { echo "FAIL: tampered OMPR01 did not return 61 (got $RC_TAMP)"; exit 1; }
echo "NEG_CTRL PASS: 1-bit OMPR01 tamper refused rc=$RC_TAMP"

cp "$TMP/alice_droid.ompr" "$TMP/alice_droid_strand_tamper.ompr"
flip_byte "$TMP/alice_droid_strand_tamper.ompr" 103
set +e
"$HALO" droid-verify "$TMP/alice_root.pub" "$TMP/alice_droid_strand_tamper.ompr"
RC_STAMP=$?
set -e
[ "$RC_STAMP" -eq 61 ] || { echo "FAIL: OMPR01 byte-103 strand_h tamper did not return 61 (got $RC_STAMP)"; exit 1; }
echo "NEG_CTRL PASS: OMPR01 strand_h[31] (byte 103) tamper refused rc=$RC_STAMP"

cp "$TMP/alice_droid.ompr" "$TMP/alice_droid_res_tamper.ompr"
flip_byte "$TMP/alice_droid_res_tamper.ompr" 110
set +e
"$HALO" droid-verify "$TMP/alice_root.pub" "$TMP/alice_droid_res_tamper.ompr"
RC_RTAMP=$?
set -e
[ "$RC_RTAMP" -eq 61 ] || { echo "FAIL: OMPR01 byte-110 reserved tamper did not return 61 (got $RC_RTAMP)"; exit 1; }
echo "NEG_CTRL PASS: OMPR01 reserved byte 110 tamper refused rc=$RC_RTAMP"

echo "=== 3. OMHLV1 Turing Lease Positive + Expired + Quarantined + Legacy OMHL01 + 1-Bit Tamper ==="
"$HALO" root-init "$TMP/issuer"
"$HALO" lease-mint "$TMP/issuer.key" "$TMP/alice_droid.pub" 3000000 0 1000 2000 "$TMP/good.omhl"
LEASE_MAG="$(head -c 6 "$TMP/good.omhl")"
[ "$LEASE_MAG" = "OMHLV1" ] || { echo "FAIL: expected OMHLV1 lease header got $LEASE_MAG"; exit 1; }
"$HALO" lease-verify "$TMP/issuer.pub" "$TMP/good.omhl" 1500

set +e
"$HALO" lease-verify "$TMP/issuer.pub" "$TMP/good.omhl" 2500
RC_EXP=$?
set -e
[ "$RC_EXP" -eq 62 ] || { echo "FAIL: expired OMHLV1 did not return 62 (got $RC_EXP)"; exit 1; }
echo "NEG_CTRL PASS: expired OMHLV1 refused rc=$RC_EXP"

"$HALO" lease-mint "$TMP/issuer.key" "$TMP/alice_droid.pub" 0 3 1000 2000 "$TMP/waste.omhl"
set +e
"$HALO" lease-verify "$TMP/issuer.pub" "$TMP/waste.omhl" 1500
RC_QT=$?
set -e
[ "$RC_QT" -eq 63 ] || { echo "FAIL: quarantined OMHLV1 did not return 63 (got $RC_QT)"; exit 1; }
echo "NEG_CTRL PASS: waste-quarantined OMHLV1 refused rc=$RC_QT"

cp "$TMP/good.omhl" "$TMP/good_tamper.omhl"
flip_byte "$TMP/good_tamper.omhl" 90
set +e
"$HALO" lease-verify "$TMP/issuer.pub" "$TMP/good_tamper.omhl" 1500
RC_LTAMP=$?
set -e
[ "$RC_LTAMP" -eq 61 ] || { echo "FAIL: tampered OMHLV1 did not return 61 (got $RC_LTAMP)"; exit 1; }
echo "NEG_CTRL PASS: 1-bit OMHLV1 tamper refused rc=$RC_LTAMP"

cp "$TMP/good.omhl" "$TMP/good_legacy_omhl01.omhl"
printf 'OMHL01' | dd of="$TMP/good_legacy_omhl01.omhl" bs=1 seek=0 count=6 conv=notrunc 2>/dev/null
set +e
"$HALO" lease-verify "$TMP/issuer.pub" "$TMP/good_legacy_omhl01.omhl" 1500
RC_LEG=$?
set -e
[ "$RC_LEG" -eq 61 ] || { echo "FAIL: colliding OMHL01 header did not return 61 (got $RC_LEG)"; exit 1; }
echo "NEG_CTRL PASS: colliding legacy OMHL01 header refused rc=$RC_LEG"

echo "=== 4. Wildcard 0.0.0.0 Bind Refusal ==="
"$EXIT_BIN" keygen "$TMP/srv"
set +e
"$EXIT_BIN" serve 0.0.0.0:19881 --key "$TMP/srv.key" --allow-peer "$TMP/alice_droid.pub"
RC_WILD=$?
set -e
[ "$RC_WILD" -eq 12 ] || { echo "FAIL: 0.0.0.0 bind did not return 12 (got $RC_WILD)"; exit 1; }
echo "NEG_CTRL PASS: 0.0.0.0 wildcard bind refused rc=$RC_WILD"

echo "=== 5. Live Encrypted OMTN01-MUX Tunnel: Owner + Turing Reserve Isolation + SMTP/SSRF/Quarantine/Hot-Reload ==="
"$HALO" root-init "$TMP/owner"
"$HALO" root-init "$TMP/contrib"
"$HALO" root-init "$TMP/base_droid"
"$HALO" root-init "$TMP/bad_droid"
OWNER_PUB="$(cat "$TMP/owner.pub")"
CONTRIB_PUB="$(cat "$TMP/contrib.pub")"
BASE_PUB="$(cat "$TMP/base_droid.pub")"
BAD_PUB="$(cat "$TMP/bad_droid.pub")"
SRV_PUB="$(cat "$TMP/srv.pub")"

cat > "$TMP/allow_peers.pub" <<EOF
$OWNER_PUB
$CONTRIB_PUB
$BASE_PUB
$BAD_PUB
EOF

# Base breaker set to 0 MiB (simulating 100 GiB/mo GCP base saturation) while Contributor Reserve has 10 MiB!
cat > "$TMP/leases.tsv" <<EOF
$CONTRIB_PUB 2000000 0 0
$BASE_PUB 0 0 0
$BAD_PUB 0 3 0
EOF

SRV_PORT=19891
"$EXIT_BIN" serve "127.0.0.1:${SRV_PORT}" \
  --key "$TMP/srv.key" \
  --allow-peer "$TMP/allow_peers.pub" \
  --owner-peer "$TMP/owner.pub" \
  --leases "$TMP/leases.tsv" \
  --base-cap-mib 0 \
  --contrib-cap-mib 10 > "$TMP/srv.log" 2>&1 &
PIDS+=($!)
sleep 0.5

# Helper: start client mux on a port and test URL
start_cli() {
  local PORT="$1" KEY="$2"
  "$CLI_BIN" connect "127.0.0.1:${PORT}" --server "127.0.0.1:${SRV_PORT}" --key "$KEY" --peer "$SRV_PUB" > "$TMP/cli_${PORT}.log" 2>&1 &
  PIDS+=($!)
  sleep 0.4
}

# 5a. Owner key (100% uncapped, immune to base-cap=0): MUST PASS HTTPS 200
start_cli 19901 "$TMP/owner.key"
CODE_OWN="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 --socks5-hostname 127.0.0.1:19901 https://1.1.1.1/cdn-cgi/trace)"
[ "$CODE_OWN" = "200" ] || { echo "FAIL: owner HTTPS expected 200 got $CODE_OWN"; exit 1; }
echo "POS_CTRL PASS: Owner key HTTPS 200 despite base_cap=0"

# 5b. Positive-Turing Contributor (T=2, isolated Contributor Reserve=10 MiB): MUST PASS HTTPS 200 despite base_cap=0!
start_cli 19902 "$TMP/contrib.key"
CODE_CON="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 --socks5-hostname 127.0.0.1:19902 https://1.1.1.1/cdn-cgi/trace)"
[ "$CODE_CON" = "200" ] || { echo "FAIL: Turing contributor HTTPS expected 200 got $CODE_CON"; exit 1; }
echo "POS_CTRL PASS: Positive-Turing contributor (T=2) HTTPS 200 immune to base saturation"

# 5c. Base-tier (T=0) droid when base_cap=0: MUST BE REFUSED fail-closed!
start_cli 19903 "$TMP/base_droid.key"
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19903 https://1.1.1.1/cdn-cgi/trace 2>/dev/null
RC_BASE=$?
set -e
[ "$RC_BASE" -ne 0 ] || { echo "FAIL: T=0 base droid passed when base_cap=0"; exit 1; }
echo "NEG_CTRL PASS: T=0 base droid refused when base breaker saturated (curl rc=$RC_BASE)"

# 5d. Waste-quarantined droid (waste_streak=3): MUST BE REFUSED fail-closed!
start_cli 19904 "$TMP/bad_droid.key"
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19904 https://1.1.1.1/cdn-cgi/trace 2>/dev/null
RC_BAD=$?
set -e
[ "$RC_BAD" -ne 0 ] || { echo "FAIL: quarantined droid passed"; exit 1; }
echo "NEG_CTRL PASS: waste-quarantined droid refused (curl rc=$RC_BAD)"

# 5e. SMTP port 25 spam block (even for owner key!): MUST BE REFUSED fail-closed!
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19901 http://1.1.1.1:25/ 2>/dev/null
RC_SMTP=$?
set -e
[ "$RC_SMTP" -ne 0 ] || { echo "FAIL: SMTP port 25 allowed!"; exit 1; }
echo "NEG_CTRL PASS: SMTP port 25 blocked fail-closed (curl rc=$RC_SMTP)"

# 5f. SSRF loopback & cloud metadata 169.254.169.254 block: MUST BE REFUSED fail-closed!
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19901 http://127.0.0.1:22/ 2>/dev/null
RC_LO=$?
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19901 http://169.254.169.254/latest/meta-data/ 2>/dev/null
RC_META=$?
set -e
[ "$RC_LO" -ne 0 ] && [ "$RC_META" -ne 0 ] || { echo "FAIL: SSRF guard failed (lo=$RC_LO meta=$RC_META)"; exit 1; }
echo "NEG_CTRL PASS: SSRF loopback (rc=$RC_LO) and metadata 169.254.169.254 (rc=$RC_META) blocked"

# 5g. Hot-reload quarantine WITHOUT restarting omega-halo-exit!
cat > "$TMP/leases.tsv" <<EOF
$CONTRIB_PUB 2000000 3 1
$BASE_PUB 0 0 0
$BAD_PUB 0 3 0
EOF
start_cli 19905 "$TMP/contrib.key"
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19905 https://1.1.1.1/cdn-cgi/trace 2>/dev/null
RC_HOT=$?
set -e
[ "$RC_HOT" -ne 0 ] || { echo "FAIL: hot-reloaded quarantine did not block new session"; exit 1; }
echo "NEG_CTRL PASS: Live hot-reload quarantine blocked new session with ZERO server restart (curl rc=$RC_HOT)"

echo "=== OMEGA-HALO LIVE E2E GATE: ALL PASS ==="
