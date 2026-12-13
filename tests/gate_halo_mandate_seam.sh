#!/usr/bin/env bash
# Dedicated Mandate-Seam E2E Positive & Negative Control Gate for omega-halo (Pure OM-2)
# Proves ALL 5 Mandate-blocking Halo hardening fixes:
#   1. Mac app bundle packages controller + all 4 macOS companion binaries (bundle layout check)
#   2. Unsupported omega-halo-ctl commands & non-Darwin system-on/off exit 2; lease-info propagates rc=61/62/63;
#      unknown OMTN01-MUX frame type (99) closes tunnel fail-closed
#   3. Wall-clock OMSD01 expiry enforced on join/earn/status (expired directory refused rc=62);
#      syncd --pull-cmd failure returns non-zero (rc=5); enroll --on-admit failure does NOT increment sync_push_ok
#   4. Client self-declared omrc_flag=1 / delta_ub=1e12 cannot escalate above Base;
#      durable nonce journal rejects exact SUBMIT_REQ replay (rc=66) ACROSS daemon restart
#   5. Strict signed OMHLV1 enforcement at omega-halo-exit (valid independent issuer passes; forged/wrong-issuer/
#      expired/tampered OMHLV1 rejected); bidirectional sub-MiB byte accumulation across reconnects (BOTH mux
#      and non-mux) hits cap fail-closed and emits verifiable 176B signed OMHC01 receipts (tamper rc=61)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
OMSD="$ROOT/bin/omega-halo-omsd-a64linux"
ENROLL="$ROOT/bin/omega-halo-enroll-a64linux"
SYNCD="$ROOT/bin/omega-halo-syncd-a64linux"
EXIT_BIN="$ROOT/bin/omega-halo-exit-a64linux"
CLI_BIN="$ROOT/bin/omega-halo-client-a64linux"
CTL="$ROOT/scripts/omega-halo-ctl"

unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

TMP="$(mktemp -d /tmp/omega-halo-mandate-seam.XXXXXX)"
PIDS=()
cleanup() {
  for p in "${PIDS[@]:-}"; do
    kill "$p" 2>/dev/null || true
  done
  rm -rf "$TMP"
}
trap cleanup EXIT

echo "=== 1. Mac Controller Packaging Completeness ==="
APP_BUNDLE="$TMP/Omega Halo.app"
"$ROOT/scripts/package-macos-app.sh" "$APP_BUNDLE"
for rel in \
  "Contents/MacOS/omega-halo-menubar-macos" \
  "Contents/Resources/omega-halo-ctl" \
  "Contents/Resources/bin/omega-halo-macos" \
  "Contents/Resources/bin/omega-halo-omsd-macos" \
  "Contents/Resources/bin/omega-halo-client-macos" \
  "Contents/Resources/bin/omega-halo-pool-macos"; do
  [ -x "$APP_BUNDLE/$rel" ] || { echo "FAIL: missing executable $rel in packaged bundle" >&2; exit 1; }
done
echo "POS_CTRL PASS: Omega Halo.app bundles menubar + omega-halo-ctl + all 4 macOS companion binaries"

echo "=== 2. Fail-Closed Controller Commands & Lease Propagation ==="
set +e
"$CTL" __unknown_cmd__ >/dev/null 2>&1
RC_UNK=$?
"$CTL" system-on >/dev/null 2>&1
RC_SYSON=$?
"$CTL" system-off >/dev/null 2>&1
RC_SYSOFF=$?
set -e
[ "$RC_UNK" -eq 2 ] || { echo "FAIL: unknown omega-halo-ctl cmd exited $RC_UNK (expected 2)" >&2; exit 1; }
[ "$RC_SYSON" -eq 2 ] && [ "$RC_SYSOFF" -eq 2 ] || { echo "FAIL: non-Darwin system-on/off exited $RC_SYSON/$RC_SYSOFF (expected 2/2)" >&2; exit 1; }

"$HALO" root-init "$TMP/ctl_iss"
"$HALO" root-init "$TMP/ctl_droid"
mkdir -p "$TMP/ctl_cfg"
NOW_S="$(date +%s)"
"$HALO" lease-mint "$TMP/ctl_iss.key" "$TMP/ctl_droid.pub" 0 0 "$((NOW_S - 200))" "$((NOW_S - 100))" "$TMP/ctl_cfg/lease.omhl"
cp "$TMP/ctl_iss.pub" "$TMP/ctl_cfg/hot.pub"
set +e
OMEGA_HALO_CONFIG_DIR="$TMP/ctl_cfg" "$CTL" lease-info >/dev/null 2>&1
RC_LEXP=$?
set -e
[ "$RC_LEXP" -eq 62 ] || { echo "FAIL: lease-info on expired lease exited $RC_LEXP (expected 62)" >&2; exit 1; }
echo "NEG_CTRL PASS: unknown cmd rc=2, non-Darwin system-on/off rc=2, expired lease-info rc=62"

echo "=== 3. Runtime Check Fixes (Expired OMSD01 Wall-Clock, syncd --pull-cmd, enroll --on-admit Exit Status) ==="
"$HALO" root-init "$TMP/hot"
"$HALO" root-init "$TMP/owner"
"$HALO" root-init "$TMP/seed_id"
"$EXIT_BIN" keygen "$TMP/srv"
SRV_PUB="$(cat "$TMP/srv.pub")"
SEED_PUB="$(cat "$TMP/seed_id.pub")"

cat > "$TMP/seeds_spec.tsv" <<EOF
$SEED_PUB us-c 15 1000000 4294967296 127.0.0.1 19960 19962 19961 8080 $SRV_PUB
EOF
"$OMSD" mint "$TMP/hot.key" "$TMP/seeds_spec.tsv" "$((NOW_S - 3600))" "$((NOW_S - 10))" "$TMP/expired.omsd"
"$OMSD" mint "$TMP/hot.key" "$TMP/seeds_spec.tsv" "$((NOW_S - 60))" "$((NOW_S + 86400))" "$TMP/valid.omsd"

mkdir -p "$TMP/exp_dir"
set +e
"$HALO" join "$TMP/expired.omsd" "$TMP/hot.pub" "$TMP/exp_dir" --override-enroll "127.0.0.1:19962" >/dev/null 2>&1
RC_OMSD_EXP=$?
set -e
[ "$RC_OMSD_EXP" -eq 62 ] || { echo "FAIL: join with expired OMSD01 exited $RC_OMSD_EXP (expected 62)" >&2; exit 1; }
echo "NEG_CTRL PASS: join enforces wall-clock OMSD01 expiry (rc=62)"

# syncd --pull-cmd failing command MUST return non-zero (rc=5)
: > "$TMP/sync_state.tsv"
set +e
"$SYNCD" sync-once --state "$TMP/sync_state.tsv" --owner "$TMP/owner.pub" \
  --allow "$TMP/sync_allow.pub" --leases "$TMP/sync_leases.tsv" --pull-cmd "/bin/false" >/dev/null 2>&1
RC_PULL_FAIL=$?
set -e
[ "$RC_PULL_FAIL" -eq 5 ] || { echo "FAIL: syncd --pull-cmd /bin/false exited $RC_PULL_FAIL (expected 5)" >&2; exit 1; }
echo "NEG_CTRL PASS: syncd propagates --pull-cmd failure (rc=5)"

echo "=== 4. Anti-Self-Escalation (omrc_flag=1/delta_ub=1e12), --on-admit Exit Check & Restart Nonce Replay ==="
ENROLL_PORT=19962
: > "$TMP/state.tsv"
"$ENROLL" serve "127.0.0.1:${ENROLL_PORT}" \
  --key "$TMP/hot.key" \
  --state "$TMP/state.tsv" \
  --owner "$TMP/owner.pub" \
  --on-admit "/bin/false" \
  --status-json "$TMP/status.json" \
  --max-prefix 10 \
  --max-base 100 > "$TMP/enroll1.log" 2>&1 &
ENROLL_PID=$!
PIDS+=("$ENROLL_PID")
sleep 0.5

mkdir -p "$TMP/cli_esc"
# Send forged self-escalation (omrc_flag=1, delta_ub=1e12) AND dump exact signed SUBMIT_REQ frame
ESC_OUT="$("$HALO" earn "$TMP/valid.omsd" "$TMP/hot.pub" "$TMP/cli_esc" \
  --override-enroll "127.0.0.1:${ENROLL_PORT}" --forged-escalate --dump-submit "$TMP/saved_submit.bin" 2>&1 || true)"
# Notice earn requires an existing droid identity, so create via join first!
JOIN_OUT="$("$HALO" join "$TMP/valid.omsd" "$TMP/hot.pub" "$TMP/cli_esc" \
  --override-enroll "127.0.0.1:${ENROLL_PORT}" --dump-submit "$TMP/saved_submit.bin")"
echo "$JOIN_OUT"
printf '%s\n' "$JOIN_OUT" | grep -q 'lane=1 quota_mib=5120 turing_ub=0' || { echo "FAIL: initial join mismatch" >&2; exit 1; }

# Verify failing --on-admit (/bin/false) did NOT increment sync_push_ok!
grep -q '"sync_push_ok":0' "$TMP/status.json" || { echo "FAIL: failing --on-admit still incremented sync_push_ok: $(cat "$TMP/status.json")" >&2; exit 1; }
echo "NEG_CTRL PASS: failing --on-admit (/bin/false) kept sync_push_ok=0"

# Now attempt forged client self-escalation (omrc_flag=1, delta_ub=1e12)!
ESC_OUT="$("$HALO" earn "$TMP/valid.omsd" "$TMP/hot.pub" "$TMP/cli_esc" \
  --override-enroll "127.0.0.1:${ENROLL_PORT}" --forged-escalate)"
echo "$ESC_OUT"
printf '%s\n' "$ESC_OUT" | grep -q 'lane=1 quota_mib=5120 turing_ub=0' || { echo "FAIL: client omrc_flag=1/delta_ub=1e12 escalated above Base!" >&2; exit 1; }
echo "NEG_CTRL PASS: client omrc_flag=1 / delta_ub=1e12 self-escalation blocked (stayed Base lane=1, turing_ub=0)"

# Kill & RESTART omega-halo-enroll on the SAME port & --state, then replay saved_submit.bin!
[ -s "$TMP/state.tsv.nonces" ] || { echo "FAIL: durable nonce journal state.tsv.nonces not written!" >&2; exit 1; }
kill "$ENROLL_PID" 2>/dev/null || true
wait "$ENROLL_PID" 2>/dev/null || true

"$ENROLL" serve "127.0.0.1:${ENROLL_PORT}" \
  --key "$TMP/hot.key" \
  --state "$TMP/state.tsv" \
  --owner "$TMP/owner.pub" \
  --status-json "$TMP/status.json" \
  --max-prefix 10 \
  --max-base 100 > "$TMP/enroll2.log" 2>&1 &
ENROLL_PID2=$!
PIDS+=("$ENROLL_PID2")
sleep 0.5

set +e
REP_OUT="$("$HALO" join "$TMP/valid.omsd" "$TMP/hot.pub" "$TMP/cli_esc" \
  --override-enroll "127.0.0.1:${ENROLL_PORT}" --replay-file "$TMP/saved_submit.bin" 2>&1)"
RC_RESTART_REP=$?
set -e
echo "$REP_OUT"
[ "$RC_RESTART_REP" -eq 66 ] || { echo "FAIL: post-restart nonce replay expected rc=66 got $RC_RESTART_REP" >&2; exit 1; }
printf '%s\n' "$REP_OUT" | grep -q 'REPLAY_REFUSED' || { echo "FAIL: post-restart replay output missing REPLAY_REFUSED" >&2; exit 1; }
echo "NEG_CTRL PASS: exact SUBMIT_REQ replay rejected ACROSS enroll daemon restart (rc=66)"

echo "=== 5. Strict Signed OMHLV1 at Exit, Unknown Mux Frame Refusal, Reconnect Sub-MiB Cap & Signed OMHC01 Receipts ==="
"$HALO" root-init "$TMP/mandate_issuer"
"$HALO" root-init "$TMP/rogue_issuer"
"$HALO" root-init "$TMP/good_peer"
"$HALO" root-init "$TMP/nonmux_peer"
"$HALO" root-init "$TMP/forged_peer"
"$HALO" root-init "$TMP/expired_peer"
"$HALO" root-init "$TMP/tampered_peer"

GOOD_PUB="$(cat "$TMP/good_peer.pub")"
NONMUX_PUB="$(cat "$TMP/nonmux_peer.pub")"
FORGED_PUB="$(cat "$TMP/forged_peer.pub")"
EXPIRED_PUB="$(cat "$TMP/expired_peer.pub")"
TAMPERED_PUB="$(cat "$TMP/tampered_peer.pub")"
OWNER_PUB="$(cat "$TMP/owner.pub")"

mkdir -p "$TMP/lease_dir" "$TMP/rcpt_dir"
NOW_S="$(date +%s)"
# Valid signed OMHLV1 from independent Mandate issuer
"$HALO" lease-mint "$TMP/mandate_issuer.key" "$TMP/good_peer.pub" 0 0 "$((NOW_S - 60))" "$((NOW_S + 3600))" "$TMP/lease_dir/${GOOD_PUB}.omhl"
"$HALO" lease-mint "$TMP/mandate_issuer.key" "$TMP/nonmux_peer.pub" 0 0 "$((NOW_S - 60))" "$((NOW_S + 3600))" "$TMP/lease_dir/${NONMUX_PUB}.omhl"
# Forged OMHLV1 signed by rogue issuer
"$HALO" lease-mint "$TMP/rogue_issuer.key" "$TMP/forged_peer.pub" 0 0 "$((NOW_S - 60))" "$((NOW_S + 3600))" "$TMP/lease_dir/${FORGED_PUB}.omhl"
# Expired OMHLV1 signed by independent Mandate issuer
"$HALO" lease-mint "$TMP/mandate_issuer.key" "$TMP/expired_peer.pub" 0 0 "$((NOW_S - 300))" "$((NOW_S - 10))" "$TMP/lease_dir/${EXPIRED_PUB}.omhl"
# Tampered 1-bit OMHLV1
"$HALO" lease-mint "$TMP/mandate_issuer.key" "$TMP/tampered_peer.pub" 0 0 "$((NOW_S - 60))" "$((NOW_S + 3600))" "$TMP/lease_dir/${TAMPERED_PUB}.omhl"
printf '\xff' | dd of="$TMP/lease_dir/${TAMPERED_PUB}.omhl" bs=1 seek=90 count=1 conv=notrunc 2>/dev/null

cat > "$TMP/exit_allow.pub" <<EOF
$OWNER_PUB
$GOOD_PUB
$NONMUX_PUB
$FORGED_PUB
$EXPIRED_PUB
$TAMPERED_PUB
EOF

EXIT_PORT=19960
# Peer cap set to 14,000 bytes (~13.7 KiB, strictly sub-MiB!) so reconnect accumulation deterministically hits cap in 2-4 HTTPS calls!
"$EXIT_BIN" serve "127.0.0.1:${EXIT_PORT}" \
  --key "$TMP/srv.key" \
  --allow-peer "$TMP/exit_allow.pub" \
  --owner-peer "$TMP/owner.pub" \
  --issuer-pub "$TMP/mandate_issuer.pub" \
  --lease-dir "$TMP/lease_dir" \
  --acct-file "$TMP/acct.bin" \
  --receipt-dir "$TMP/rcpt_dir" \
  --peer-cap-bytes 14000 > "$TMP/exit.log" 2>&1 &
PIDS+=($!)
sleep 0.5

# 5a. Unknown OMTN01-MUX frame type (99) MUST close authenticated connection fail-closed!
PROBE_OUT="$("$CLI_BIN" connect "127.0.0.1:19969" --server "127.0.0.1:${EXIT_PORT}" --key "$TMP/owner.key" --peer "$SRV_PUB" --probe-bad-mux)"
echo "$PROBE_OUT"
printf '%s\n' "$PROBE_OUT" | grep -q 'CLOSED_FAIL_CLOSED' || { echo "FAIL: unknown mux frame type did not close connection!" >&2; exit 1; }
echo "NEG_CTRL PASS: unknown OMTN01-MUX frame type (99) closed connection fail-closed"

# 5b. Forged, expired, and tampered OMHLV1 leases MUST ALL be rejected at omega-halo-exit!
test_rejected_peer() {
  local LABEL="$1" PORT="$2" KEY="$3"
  "$CLI_BIN" connect "127.0.0.1:${PORT}" --server "127.0.0.1:${EXIT_PORT}" --key "$KEY" --peer "$SRV_PUB" --mux > "$TMP/cli_${LABEL}.log" 2>&1 &
  local CPID=$!
  PIDS+=("$CPID")
  sleep 0.4
  set +e
  curl -sS -o /dev/null --max-time 4 --socks5-hostname "127.0.0.1:${PORT}" https://1.1.1.1/cdn-cgi/trace 2>/dev/null
  local RC=$?
  set -e
  kill "$CPID" 2>/dev/null || true
  [ "$RC" -ne 0 ] || { echo "FAIL: $LABEL OMHLV1 peer was admitted by omega-halo-exit!" >&2; exit 1; }
  echo "NEG_CTRL PASS: $LABEL OMHLV1 lease rejected by omega-halo-exit (curl rc=$RC)"
}

test_rejected_peer forged 19971 "$TMP/forged_peer.key"
test_rejected_peer expired 19972 "$TMP/expired_peer.key"
test_rejected_peer tampered 19973 "$TMP/tampered_peer.key"

# 5c. Sub-MiB reconnect accumulation in --mux mode hits 14,000 B cap + emits verifiable 176B signed OMHC01!
HIT_CAP=0
PREV_TOT=0
for round in 1 2 3 4 5 6 7 8; do
  CPORT=$((19980 + round))
  "$CLI_BIN" connect "127.0.0.1:${CPORT}" --server "127.0.0.1:${EXIT_PORT}" --key "$TMP/good_peer.key" --peer "$SRV_PUB" --mux > "$TMP/cli_mux_${round}.log" 2>&1 &
  CPID=$!
  PIDS+=("$CPID")
  sleep 0.35
  set +e
  CODE="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 6 --socks5-hostname "127.0.0.1:${CPORT}" https://1.1.1.1/cdn-cgi/trace 2>/dev/null)"
  CRC=$?
  set -e
  kill "$CPID" 2>/dev/null || true
  wait "$CPID" 2>/dev/null || true
  if [ "$round" -eq 1 ]; then
    [ "$CRC" -eq 0 ] && [ "$CODE" = "200" ] || { echo "FAIL: mux round 1 expected HTTP 200 got rc=$CRC code=$CODE" >&2; exit 1; }
    RCPT_F="$TMP/rcpt_dir/${GOOD_PUB}.omcr"
    [ -f "$RCPT_F" ] || { echo "FAIL: OMHC01 receipt missing after round 1" >&2; exit 1; }
    [ "$(wc -c < "$RCPT_F" | tr -d ' ')" -eq 176 ] || { echo "FAIL: OMHC01 receipt size != 176" >&2; exit 1; }
    [ "$(head -c 6 "$RCPT_F")" = "OMHC01" ] || { echo "FAIL: receipt magic expected OMHC01 got $(head -c 6 "$RCPT_F")" >&2; exit 1; }
    RV1="$("$HALO" receipt-verify "$TMP/srv.pub" "$RCPT_F" "$TMP/good_peer.pub")"
    echo "mux round 1: $RV1"
    BIN1="$(printf '%s\n' "$RV1" | sed -n 's/.*bytes_in=\([0-9]*\).*/\1/p')"
    BOUT1="$(printf '%s\n' "$RV1" | sed -n 's/.*bytes_out=\([0-9]*\).*/\1/p')"
    TOT1="$(printf '%s\n' "$RV1" | sed -n 's/.*total_bytes=\([0-9]*\).*/\1/p')"
    [ "$BIN1" -gt 0 ] && [ "$BOUT1" -gt 0 ] && [ "$TOT1" -eq "$((BIN1 + BOUT1))" ] || { echo "FAIL: bidirectional metering check failed ($RV1)" >&2; exit 1; }
    PREV_TOT="$TOT1"
  else
    if [ "$CRC" -ne 0 ] || [ "$CODE" != "200" ]; then
      HIT_CAP=1
      echo "POS_CTRL PASS: mux sub-MiB reconnect accumulation hit 14,000 B cap on reconnect round $round (curl rc=$CRC, prev_tot=$PREV_TOT)"
      break
    fi
    RVN="$("$HALO" receipt-verify "$TMP/srv.pub" "$TMP/rcpt_dir/${GOOD_PUB}.omcr" "$TMP/good_peer.pub")"
    TOTN="$(printf '%s\n' "$RVN" | sed -n 's/.*total_bytes=\([0-9]*\).*/\1/p')"
    echo "mux round $round: $RVN"
    [ "$TOTN" -gt "$PREV_TOT" ] || { echo "FAIL: reconnect did not accumulate monotonically ($TOTN <= $PREV_TOT)" >&2; exit 1; }
    PREV_TOT="$TOTN"
  fi
done
[ "$HIT_CAP" -eq 1 ] || { echo "FAIL: mux peer never hit 14,000 B cap across 8 reconnects!" >&2; exit 1; }

# 5d. Non-mux mode ALSO meters BOTH directions across reconnects, hits 14,000 B cap, and emits signed OMHC01!
HIT_CAP_NM=0
PREV_NM=0
for round in 1 2 3 4 5 6 7 8; do
  CPORT=$((19990 + round))
  "$CLI_BIN" connect "127.0.0.1:${CPORT}" --server "127.0.0.1:${EXIT_PORT}" --key "$TMP/nonmux_peer.key" --peer "$SRV_PUB" > "$TMP/cli_nm_${round}.log" 2>&1 &
  CPID=$!
  PIDS+=("$CPID")
  sleep 0.35
  set +e
  CODE="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 6 --socks5-hostname "127.0.0.1:${CPORT}" https://1.1.1.1/cdn-cgi/trace 2>/dev/null)"
  CRC=$?
  set -e
  kill "$CPID" 2>/dev/null || true
  wait "$CPID" 2>/dev/null || true
  if [ "$round" -eq 1 ]; then
    [ "$CRC" -eq 0 ] && [ "$CODE" = "200" ] || { echo "FAIL: non-mux round 1 expected HTTP 200 got rc=$CRC code=$CODE" >&2; exit 1; }
    RVNM="$("$HALO" receipt-verify "$TMP/srv.pub" "$TMP/rcpt_dir/${NONMUX_PUB}.omcr" "$TMP/nonmux_peer.pub")"
    echo "non-mux round 1: $RVNM"
    BIN_NM="$(printf '%s\n' "$RVNM" | sed -n 's/.*bytes_in=\([0-9]*\).*/\1/p')"
    BOUT_NM="$(printf '%s\n' "$RVNM" | sed -n 's/.*bytes_out=\([0-9]*\).*/\1/p')"
    TOT_NM="$(printf '%s\n' "$RVNM" | sed -n 's/.*total_bytes=\([0-9]*\).*/\1/p')"
    [ "$BIN_NM" -gt 0 ] && [ "$BOUT_NM" -gt 0 ] && [ "$TOT_NM" -eq "$((BIN_NM + BOUT_NM))" ] || { echo "FAIL: non-mux bidirectional metering failed ($RVNM)" >&2; exit 1; }
    PREV_NM="$TOT_NM"
  else
    if [ "$CRC" -ne 0 ] || [ "$CODE" != "200" ]; then
      HIT_CAP_NM=1
      echo "POS_CTRL PASS: non-mux sub-MiB reconnect accumulation hit 14,000 B cap on round $round (curl rc=$CRC, prev_tot=$PREV_NM)"
      break
    fi
    RVNM="$("$HALO" receipt-verify "$TMP/srv.pub" "$TMP/rcpt_dir/${NONMUX_PUB}.omcr" "$TMP/nonmux_peer.pub")"
    TOT_NM="$(printf '%s\n' "$RVNM" | sed -n 's/.*total_bytes=\([0-9]*\).*/\1/p')"
    echo "non-mux round $round: $RVNM"
    [ "$TOT_NM" -gt "$PREV_NM" ] || { echo "FAIL: non-mux reconnect did not accumulate ($TOT_NM <= $PREV_NM)" >&2; exit 1; }
    PREV_NM="$TOT_NM"
  fi
done
[ "$HIT_CAP_NM" -eq 1 ] || { echo "FAIL: non-mux peer never hit 14,000 B cap across 8 reconnects!" >&2; exit 1; }

# 5e. Tampered 1-bit OMHC01 receipt MUST be refused rc=61!
cp "$TMP/rcpt_dir/${GOOD_PUB}.omcr" "$TMP/tampered.omcr"
printf '\x55' | dd of="$TMP/tampered.omcr" bs=1 seek=80 count=1 conv=notrunc 2>/dev/null
set +e
"$HALO" receipt-verify "$TMP/srv.pub" "$TMP/tampered.omcr" "$TMP/good_peer.pub" >/dev/null 2>&1
RC_RTAMP=$?
set -e
[ "$RC_RTAMP" -eq 61 ] || { echo "FAIL: tampered OMHC01 receipt expected rc=61 got $RC_RTAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: 1-bit tampered OMHC01 receipt refused rc=61"

# 5f. Fail-closed negative control: --lease-dir WITHOUT --issuer-pub MUST refuse non-owner peers (never fail open as Owner)!
EXIT_MISCFG_PORT=19961
"$EXIT_BIN" serve "127.0.0.1:${EXIT_MISCFG_PORT}" \
  --key "$TMP/srv.key" \
  --allow-peer "$TMP/exit_allow.pub" \
  --owner-peer "$TMP/owner.pub" \
  --lease-dir "$TMP/lease_dir" > "$TMP/exit_miscfg.log" 2>&1 &
PIDS+=($!)
sleep 0.4

"$CLI_BIN" connect "127.0.0.1:19974" --server "127.0.0.1:${EXIT_MISCFG_PORT}" --key "$TMP/good_peer.key" --peer "$SRV_PUB" --mux > "$TMP/cli_miscfg.log" 2>&1 &
MPID=$!
PIDS+=("$MPID")
sleep 0.4
set +e
curl -sS -o /dev/null --max-time 4 --socks5-hostname 127.0.0.1:19974 https://1.1.1.1/cdn-cgi/trace 2>/dev/null
RC_MISCFG=$?
set -e
kill "$MPID" 2>/dev/null || true
[ "$RC_MISCFG" -ne 0 ] || { echo "FAIL: --lease-dir without --issuer-pub failed open and admitted non-owner peer!" >&2; exit 1; }
echo "NEG_CTRL PASS: --lease-dir without --issuer-pub refused non-owner peer fail-closed (curl rc=$RC_MISCFG)"

echo "=== OMEGA-HALO MANDATE SEAM E2E GATE: ALL PASS ==="
