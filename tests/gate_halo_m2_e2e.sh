#!/usr/bin/env bash
# Milestone 2 End-to-End Positive & Negative Control Gate for Omega Halo (Pure OM-2)
# Exercises: OMSD01, OM_WAIST_V1, OMEN01 enroll server, LABS/CA science shards,
# OMHLV1 Express promotion, replay refusal, /24 rate cap, 3-strike OMQT01 quarantine,
# omega-halo-syncd monotonic projection, live omega-halo-exit admission/rejection,
# and STATUS_REQ / status.json zero-PII verification.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
OMSD="$ROOT/bin/omega-halo-omsd-a64linux"
ENROLL="$ROOT/bin/omega-halo-enroll-a64linux"
SYNCD="$ROOT/bin/omega-halo-syncd-a64linux"
EXIT_BIN="$ROOT/bin/omega-halo-exit-a64linux"
CLI_BIN="$ROOT/bin/omega-halo-client-a64linux"

# Ensure ambient HTTP proxy env vars never interfere with direct SOCKS5 tunnel tests
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

TMP="$(mktemp -d /tmp/omega-halo-m2-e2e.XXXXXX)"
PIDS=()
cleanup() {
  for p in "${PIDS[@]:-}"; do
    kill "$p" 2>/dev/null || true
  done
  rm -rf "$TMP"
}
trap cleanup EXIT

echo "=== 1. Pure-OM-2 Selftests & OM_WAIST_V1 Conformance ==="
"$HALO" selftest
"$OMSD" selftest
"$ENROLL" selftest
"$SYNCD" selftest
"$EXIT_BIN" selftest
"$CLI_BIN" selftest
"$HALO" waist-check "$ROOT/halo.waist.tsv"

echo "=== 2. OMSD01 Signed Seed Directory: Mint, Verify (Zero-IP), Tamper rc=61, Expired rc=62, Bad Agile rc=64 ==="
"$HALO" root-init "$TMP/hot"
"$HALO" root-init "$TMP/owner"
"$EXIT_BIN" keygen "$TMP/srv"
"$HALO" root-init "$TMP/seed1_id"

OWNER_PUB="$(cat "$TMP/owner.pub")"
SRV_PUB="$(cat "$TMP/srv.pub")"
SEED1_PUB="$(cat "$TMP/seed1_id.pub")"
NOW_S="$(date +%s)"
EXP_S="$((NOW_S + 86400))"

cat > "$TMP/seeds_spec.tsv" <<EOF
# seed_pub region roles_mask turing_stake_ub rep_q32 ipv4 exit_port enroll_port droid_port forge_port exit_server_pub
$SEED1_PUB us-c 15 1000000 4294967296 127.0.0.1 19930 19932 19931 8080 $SRV_PUB
EOF

"$OMSD" mint "$TMP/hot.key" "$TMP/seeds_spec.tsv" "$NOW_S" "$EXP_S" "$TMP/seeds.omsd"
OMSD_SZ="$(wc -c < "$TMP/seeds.omsd" | tr -d ' ')"
[ "$OMSD_SZ" -eq 256 ] || { echo "FAIL: OMSD01 1-seed size expected 256 got $OMSD_SZ"; exit 1; }

OMSD_OUT="$("$OMSD" verify "$TMP/hot.pub" "$TMP/seeds.omsd" "$NOW_S")"
echo "$OMSD_OUT"
! printf '%s\n' "$OMSD_OUT" | grep -q '127\.0\.0\.1' || { echo "FAIL: omega-halo-omsd verify leaked raw IP"; exit 1; }

CLI_OMSD_OUT="$("$HALO" omsd-verify "$TMP/hot.pub" "$TMP/seeds.omsd" "$NOW_S")"
echo "$CLI_OMSD_OUT"
! printf '%s\n' "$CLI_OMSD_OUT" | grep -q '127\.0\.0\.1' || { echo "FAIL: omega-halo omsd-verify leaked raw IP"; exit 1; }

# 2a. Tamper 1 bit -> rc=61
cp "$TMP/seeds.omsd" "$TMP/seeds_tamper.omsd"
printf '\xff' | dd of="$TMP/seeds_tamper.omsd" bs=1 seek=80 count=1 conv=notrunc 2>/dev/null
set +e
"$OMSD" verify "$TMP/hot.pub" "$TMP/seeds_tamper.omsd" "$NOW_S" >/dev/null 2>&1
RC_OTAMP=$?
"$HALO" omsd-verify "$TMP/hot.pub" "$TMP/seeds_tamper.omsd" "$NOW_S" >/dev/null 2>&1
RC_CTAMP=$?
set -e
[ "$RC_OTAMP" -eq 61 ] && [ "$RC_CTAMP" -eq 61 ] || { echo "FAIL: OMSD01 tamper expected 61/61 got $RC_OTAMP/$RC_CTAMP"; exit 1; }
echo "NEG_CTRL PASS: OMSD01 1-bit tamper refused rc=61 (omsd + halo cli)"

# 2b. Expired -> rc=62
set +e
"$OMSD" verify "$TMP/hot.pub" "$TMP/seeds.omsd" "$((EXP_S + 10))" >/dev/null 2>&1
RC_OEXP=$?
"$HALO" omsd-verify "$TMP/hot.pub" "$TMP/seeds.omsd" "$((EXP_S + 10))" >/dev/null 2>&1
RC_CEXP=$?
set -e
[ "$RC_OEXP" -eq 62 ] && [ "$RC_CEXP" -eq 62 ] || { echo "FAIL: OMSD01 expired expected 62/62 got $RC_OEXP/$RC_CEXP"; exit 1; }
echo "NEG_CTRL PASS: OMSD01 expired refused rc=62 (omsd + halo cli)"

# 2c. Bad agile envelope tag (hash_alg=2) -> rc=64
cp "$TMP/seeds.omsd" "$TMP/seeds_agile.omsd"
printf '\x02\x00' | dd of="$TMP/seeds_agile.omsd" bs=1 seek=6 count=2 conv=notrunc 2>/dev/null
set +e
"$OMSD" verify "$TMP/hot.pub" "$TMP/seeds_agile.omsd" "$NOW_S" >/dev/null 2>&1
RC_OAG=$?
"$HALO" omsd-verify "$TMP/hot.pub" "$TMP/seeds_agile.omsd" "$NOW_S" >/dev/null 2>&1
RC_CAG=$?
set -e
[ "$RC_OAG" -eq 64 ] && [ "$RC_CAG" -eq 64 ] || { echo "FAIL: OMSD01 bad agile expected 64/64 got $RC_OAG/$RC_CAG"; exit 1; }
echo "NEG_CTRL PASS: OMSD01 unknown agile envelope refused rc=64 (omsd + halo cli)"

echo "=== 3. Start Local omega-halo-enroll + omega-halo-syncd Hook + Dual omega-halo-exit ==="
# Initialize empty state and initial Owner-only projection via syncd
: > "$TMP/state.tsv"
"$SYNCD" project "$TMP/state.tsv" "$TMP/owner.pub" "$NOW_S" "$TMP/allow_peers.pub" "$TMP/leases.tsv"

# On-admit hook uses pure-OM-2 omega-halo-syncd sync-once to atomically re-project allow_peers.pub + leases.tsv
cat > "$TMP/on_admit.sh" <<EOF
#!/usr/bin/env bash
exec "$SYNCD" sync-once --state "$TMP/state.tsv" --owner "$TMP/owner.pub" --allow "$TMP/allow_peers.pub" --leases "$TMP/leases.tsv"
EOF
chmod +x "$TMP/on_admit.sh"

ENROLL_PORT=19932
EXIT_BASE_PORT=19930
EXIT_RES_PORT=19931

: > "$TMP/credits.tsv"
"$ENROLL" serve "127.0.0.1:${ENROLL_PORT}" \
  --key "$TMP/hot.key" \
  --state "$TMP/state.tsv" \
  --owner "$TMP/owner.pub" \
  --on-admit "$TMP/on_admit.sh" \
  --status-json "$TMP/status.json" \
  --verified-credits "$TMP/credits.tsv" \
  --max-prefix 2 \
  --max-base 100 > "$TMP/enroll.log" 2>&1 &
PIDS+=($!)

"$EXIT_BIN" serve "127.0.0.1:${EXIT_BASE_PORT}" \
  --key "$TMP/srv.key" \
  --allow-peer "$TMP/allow_peers.pub" \
  --owner-peer "$TMP/owner.pub" \
  --leases "$TMP/leases.tsv" \
  --base-cap-mib 10 \
  --contrib-cap-mib 10 > "$TMP/exit_base.log" 2>&1 &
PIDS+=($!)

"$EXIT_BIN" serve "127.0.0.1:${EXIT_RES_PORT}" \
  --key "$TMP/srv.key" \
  --allow-peer "$TMP/allow_peers.pub" \
  --owner-peer "$TMP/owner.pub" \
  --leases "$TMP/leases.tsv" \
  --base-cap-mib 0 \
  --contrib-cap-mib 10 > "$TMP/exit_res.log" 2>&1 &
PIDS+=($!)
sleep 0.6

start_cli() {
  local PORT="$1" KEY="$2" SRV_P="$3"
  "$CLI_BIN" connect "127.0.0.1:${PORT}" --server "127.0.0.1:${SRV_P}" --key "$KEY" --peer "$SRV_PUB" > "$TMP/cli_${PORT}.log" 2>&1 &
  PIDS+=($!)
  sleep 0.4
}

echo "=== 4. Brand-New Stranger Join -> Real LABS Shard -> Signed OMHLV1 -> syncd Projection -> Live Exit ==="
mkdir -p "$TMP/stranger1" "$TMP/abuser" "$TMP/stranger3"
JOIN1_OUT="$("$HALO" join "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/stranger1" --override-enroll "127.0.0.1:${ENROLL_PORT}")"
echo "$JOIN1_OUT"
printf '%s\n' "$JOIN1_OUT" | grep -q 'OMEGA-HALO JOIN OK' || { echo "FAIL: stranger1 join output missing OK"; exit 1; }
printf '%s\n' "$JOIN1_OUT" | grep -q 'lane=1 quota_mib=5120 turing_ub=0' || { echo "FAIL: stranger1 expected Base lane=1 quota=5120"; exit 1; }
! printf '%s\n' "$JOIN1_OUT" | grep -q '127\.0\.0\.1' || { echo "FAIL: join stdout leaked raw IP"; exit 1; }

# Verify 192B OMPR01 + 192B OMHLV1 offline
"$HALO" droid-verify "$TMP/stranger1/personal_root.pub" "$TMP/stranger1/droid.ompr"
"$HALO" lease-verify "$TMP/hot.pub" "$TMP/stranger1/lease.omhl" "$(date +%s)"

# Wait briefly (<2s) for async --on-admit syncd projection
sleep 0.5
STRANGER1_PUB="$(cat "$TMP/stranger1/droid.pub")"
grep -q "^${OWNER_PUB}$" "$TMP/allow_peers.pub" || { echo "FAIL: owner missing from allow_peers.pub"; exit 1; }
grep -q "^${STRANGER1_PUB}$" "$TMP/allow_peers.pub" || { echo "FAIL: stranger1 missing from allow_peers.pub after syncd hook"; exit 1; }

# Stranger1 (Base lane=1) connects through normal exit (base_cap=10): MUST PASS HTTP 200
start_cli 19941 "$TMP/stranger1/droid.key" "$EXIT_BASE_PORT"
CODE_S1_BASE="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 --socks5-hostname 127.0.0.1:19941 https://1.1.1.1/cdn-cgi/trace)"
[ "$CODE_S1_BASE" = "200" ] || { echo "FAIL: stranger1 Base exit expected 200 got $CODE_S1_BASE"; exit 1; }
echo "POS_CTRL PASS: Brand-new stranger1 Base join -> syncd -> live omega-halo-exit HTTPS 200"

# Stranger1 (still T=0 Base) against saturated base-cap=0 exit: MUST BE REFUSED
start_cli 19942 "$TMP/stranger1/droid.key" "$EXIT_RES_PORT"
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19942 https://1.1.1.1/cdn-cgi/trace 2>/dev/null
RC_S1_SAT=$?
set -e
[ "$RC_S1_SAT" -ne 0 ] || { echo "FAIL: Base-tier stranger1 passed when base_cap=0"; exit 1; }
echo "NEG_CTRL PASS: Base-tier stranger1 refused on base_cap=0 exit (curl rc=$RC_S1_SAT)"

echo "=== 5. Stranger1 Unverified Self-Escalation Blocked -> Server-Verified Credit -> Express Promotion (lane=2, T=1) ==="
NOESC_OUT="$("$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/stranger1" --override-enroll "127.0.0.1:${ENROLL_PORT}")"
echo "$NOESC_OUT"
printf '%s\n' "$NOESC_OUT" | grep -q 'lane=1 quota_mib=5120 turing_ub=0' || { echo "FAIL: unverified client earn escalated above Base!"; exit 1; }
echo "NEG_CTRL PASS: Unverified client earn stayed Base (lane=1, turing_ub=0)"

printf '%s\t1000000\n' "$STRANGER1_PUB" > "$TMP/credits.tsv"
EARN1_OUT="$("$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/stranger1" --override-enroll "127.0.0.1:${ENROLL_PORT}")"
echo "$EARN1_OUT"
printf '%s\n' "$EARN1_OUT" | grep -q 'OMEGA-HALO EARN OK' || { echo "FAIL: stranger1 earn missing OK"; exit 1; }
printf '%s\n' "$EARN1_OUT" | grep -q 'lane=2 quota_mib=5376 turing_ub=1000000' || { echo "FAIL: stranger1 expected Express lane=2 quota=5376 turing_ub=1000000"; exit 1; }
"$HALO" lease-verify "$TMP/hot.pub" "$TMP/stranger1/lease.omhl" "$(date +%s)"
sleep 0.5

# Now Stranger1 (Express lane=2, T=1) connects through base_cap=0 / contrib_cap=10 exit: MUST PASS HTTP 200!
start_cli 19943 "$TMP/stranger1/droid.key" "$EXIT_RES_PORT"
CODE_S1_EXP="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 --socks5-hostname 127.0.0.1:19943 https://1.1.1.1/cdn-cgi/trace)"
[ "$CODE_S1_EXP" = "200" ] || { echo "FAIL: stranger1 Express exit expected 200 got $CODE_S1_EXP"; exit 1; }
echo "POS_CTRL PASS: Stranger1 Express promotion (lane=2, T=1) passed base_cap=0 exit HTTPS 200"

echo "=== 6. Nonce Replay Refusal & /24 Anti-Sybil Rate Cap ==="
set +e
REPLAY_OUT="$("$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/stranger1" --override-enroll "127.0.0.1:${ENROLL_PORT}" --replay 2>&1)"
RC_REPLAY=$?
set -e
echo "$REPLAY_OUT"
[ "$RC_REPLAY" -eq 66 ] || { echo "FAIL: replay expected rc=66 got $RC_REPLAY"; exit 1; }
printf '%s\n' "$REPLAY_OUT" | grep -q 'REPLAY_REFUSED' || { echo "FAIL: replay output missing REPLAY_REFUSED"; exit 1; }
echo "NEG_CTRL PASS: Nonce replay refused fail-closed rc=$RC_REPLAY"

# Stranger2 joins (2nd base join from 127.0.0.0/24; fills --max-prefix 2)
JOIN2_OUT="$("$HALO" join "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll "127.0.0.1:${ENROLL_PORT}")"
echo "$JOIN2_OUT"
printf '%s\n' "$JOIN2_OUT" | grep -q 'OMEGA-HALO JOIN OK' || { echo "FAIL: abuser initial join failed"; exit 1; }
sleep 0.5
ABUSER_PUB="$(cat "$TMP/abuser/droid.pub")"
grep -q "^${ABUSER_PUB}$" "$TMP/allow_peers.pub" || { echo "FAIL: abuser not admitted initially"; exit 1; }

# Confirm abuser works BEFORE quarantine
start_cli 19944 "$TMP/abuser/droid.key" "$EXIT_BASE_PORT"
CODE_AB_PRE="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 --socks5-hostname 127.0.0.1:19944 https://1.1.1.1/cdn-cgi/trace)"
[ "$CODE_AB_PRE" = "200" ] || { echo "FAIL: abuser pre-quarantine expected 200 got $CODE_AB_PRE"; exit 1; }

# Stranger3 attempts 3rd base join from same /24 -> MUST BE REFUSED by rate cap rc=67!
set +e
RATE_OUT="$("$HALO" join "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/stranger3" --override-enroll "127.0.0.1:${ENROLL_PORT}" 2>&1)"
RC_RATE=$?
set -e
echo "$RATE_OUT"
[ "$RC_RATE" -eq 67 ] || { echo "FAIL: /24 rate cap expected rc=67 got $RC_RATE"; exit 1; }
echo "NEG_CTRL PASS: /24 prefix rate cap (--max-prefix 2) refused 3rd stranger rc=$RC_RATE"

echo "=== 7. 3-Strike Abuser -> OMQT01 Quarantine -> syncd Removal -> Exit Refuses Abuser while Owner Passes ==="
for strike in 1 2; do
  set +e
  ST_OUT="$("$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll "127.0.0.1:${ENROLL_PORT}" --bad-witness 2>&1)"
  RC_ST=$?
  set -e
  echo "strike=$strike rc=$RC_ST $ST_OUT"
  [ "$RC_ST" -eq 65 ] || { echo "FAIL: strike $strike expected rc=65 got $RC_ST"; exit 1; }
done

set +e
QT_OUT="$("$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll "127.0.0.1:${ENROLL_PORT}" --bad-witness 2>&1)"
RC_QT=$?
set -e
echo "strike=3 rc=$RC_QT $QT_OUT"
[ "$RC_QT" -eq 63 ] || { echo "FAIL: 3rd strike expected OMQT01 quarantine rc=63 got $RC_QT"; exit 1; }
[ -f "$TMP/abuser/quarantine.omqt" ] || { echo "FAIL: quarantine.omqt missing"; exit 1; }
QT_SZ="$(wc -c < "$TMP/abuser/quarantine.omqt" | tr -d ' ')"
QT_MAG="$(head -c 6 "$TMP/abuser/quarantine.omqt")"
[ "$QT_SZ" -eq 176 ] && [ "$QT_MAG" = "OMQT01" ] || { echo "FAIL: bad quarantine.omqt size=$QT_SZ magic=$QT_MAG"; exit 1; }

# Monotonic quarantine: even a valid shard retry by quarantined abuser MUST stay refused fail-closed (rc=63 quarantine or rc=67 rate-cap, never admitted)!
set +e
RETRY_OUT="$("$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll "127.0.0.1:${ENROLL_PORT}" 2>&1)"
RC_RETRY=$?
set -e
echo "post-quarantine retry rc=$RC_RETRY $RETRY_OUT"
{ [ "$RC_RETRY" -eq 63 ] || [ "$RC_RETRY" -eq 67 ]; } || { echo "FAIL: post-quarantine retry expected rc=63 or 67 got $RC_RETRY"; exit 1; }
printf '%s\n' "$RETRY_OUT" | grep -q 'strikes=3 lane=0 quota_mib=0' || { echo "FAIL: post-quarantine retry did not keep strikes=3 lane=0 quota_mib=0"; exit 1; }
echo "NEG_CTRL PASS: Post-quarantine valid-shard retry refused fail-closed (rc=$RC_RETRY, strikes=3, lane=0)"

# Wait for async syncd hook to purge abuser from allow_peers.pub & leases.tsv
sleep 0.5
! grep -q "^${ABUSER_PUB}$" "$TMP/allow_peers.pub" || { echo "FAIL: quarantined abuser still in allow_peers.pub"; exit 1; }
! grep -q "^${ABUSER_PUB}" "$TMP/leases.tsv" || { echo "FAIL: quarantined abuser still in leases.tsv"; exit 1; }
grep -q "^${OWNER_PUB}$" "$TMP/allow_peers.pub" || { echo "FAIL: owner lost from allow_peers.pub"; exit 1; }

# New session from quarantined abuser to omega-halo-exit MUST BE REFUSED!
start_cli 19945 "$TMP/abuser/droid.key" "$EXIT_BASE_PORT"
set +e
curl -sS -o /dev/null --max-time 5 --socks5-hostname 127.0.0.1:19945 https://1.1.1.1/cdn-cgi/trace 2>/dev/null
RC_AB_POST=$?
set -e
[ "$RC_AB_POST" -ne 0 ] || { echo "FAIL: quarantined abuser still passed omega-halo-exit!"; exit 1; }
echo "NEG_CTRL PASS: Quarantined abuser removed by syncd & refused by live omega-halo-exit (curl rc=$RC_AB_POST)"

# Owner key STILL passes HTTPS 200 uninterrupted!
start_cli 19946 "$TMP/owner.key" "$EXIT_BASE_PORT"
CODE_OWN="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 8 --socks5-hostname 127.0.0.1:19946 https://1.1.1.1/cdn-cgi/trace)"
[ "$CODE_OWN" = "200" ] || { echo "FAIL: Owner key expected 200 got $CODE_OWN"; exit 1; }
echo "POS_CTRL PASS: Owner key uninterrupted HTTPS 200 after abuser quarantine"

echo "=== 8. STATUS_REQ Zero-PII & State Verification ==="
"$SYNCD" verify-state "$TMP/state.tsv"
STAT_OUT="$("$HALO" status "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/stranger1" --override-enroll "127.0.0.1:${ENROLL_PORT}")"
echo "$STAT_OUT"
printf '%s\n' "$STAT_OUT" | grep -q 'active_express=1' || { echo "FAIL: status missing active_express=1"; exit 1; }
printf '%s\n' "$STAT_OUT" | grep -q 'quarantined=1' || { echo "FAIL: status missing quarantined=1"; exit 1; }
printf '%s\n' "$STAT_OUT" | grep -q 'base_cap_max=100' || { echo "FAIL: status missing base_cap_max=100"; exit 1; }
[ -s "$TMP/status.json" ] || { echo "FAIL: status.json missing or empty"; exit 1; }
cat "$TMP/status.json"

# Zero-PII / zero-IP / zero-secret checks across status stdout, status.json, state.tsv, allow_peers.pub, leases.tsv
HOT_KEY_HEX="$(cat "$TMP/hot.key")"
! printf '%s\n' "$STAT_OUT" | grep -Eq '127\.0\.0\.1|'"$HOT_KEY_HEX" || { echo "FAIL: status stdout leaked IP or key"; exit 1; }
! grep -Eq '127\.0\.0\.1|'"$HOT_KEY_HEX" "$TMP/status.json" "$TMP/state.tsv" "$TMP/allow_peers.pub" "$TMP/leases.tsv" || { echo "FAIL: persisted state/status leaked IP or key"; exit 1; }
echo "POS_CTRL PASS: STATUS_REQ & status.json verified zero-PII"

echo "=== OMEGA-HALO MILESTONE 2 LOCAL E2E GATE: ALL PASS ==="
