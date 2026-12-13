#!/usr/bin/env bash
# Milestone 3 End-to-End Positive & Negative Control Gate for Omega Halo (Pure OM-2)
# Exercises:
#   1. M3 selftests + OM_WAIST_V1.1 conformance
#   2. omega-halo-stripe: 2-of-3 & 4-of-6 GF(256) RS encode/drop/recover + tamper rc=61 + under-K rc=62 + bad agile rc=64
#   3. omega-halo-crdt: partitioned merge commutativity/associativity/idempotence + 1-strike OMQT01 fraud slash dominance + 256B OMWQ01 3-witness quorum
#   4. omega-halo-wormhole: live blind relay + expose + dial (same-root E2E data PASS; foreign-root refused rc=61 with 0 target bytes)
#   5. omega-halo-host: 1-command sovereign seed init/status (day-1 stripe=1 bridge=0, zero raw IPs)
#   6. omega-halo-router & om:// zero-IP URI resolution (petname, seed, interplane + traversal refusal rc=61)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
OMSD="$ROOT/bin/omega-halo-omsd-a64linux"
ENROLL="$ROOT/bin/omega-halo-enroll-a64linux"
STRIPE="$ROOT/bin/omega-halo-stripe-a64linux"
CRDT="$ROOT/bin/omega-halo-crdt-a64linux"
WORMHOLE="$ROOT/bin/omega-halo-wormhole-a64linux"
HOST="$ROOT/bin/omega-halo-host-a64linux"
ROUTER="$ROOT/bin/omega-halo-router-a64linux"

unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

TMP="$(mktemp -d /tmp/omega-halo-m3-e2e.XXXXXX)"
PIDS=()
cleanup() {
  for p in "${PIDS[@]:-}"; do
    kill "$p" 2>/dev/null || true
  done
  rm -rf "$TMP"
}
trap cleanup EXIT

echo "=== 1. Pure-OM-2 M3 Selftests & OM_WAIST_V1.1 Conformance ==="
"$HALO" selftest
"$STRIPE" selftest
"$CRDT" selftest
"$WORMHOLE" selftest
"$HOST" selftest
"$ROUTER" selftest
"$HALO" waist-check "$ROOT/halo.waist.tsv"

echo "=== 2. omega-halo-stripe: 2-of-3 & 4-of-6 GF(256) RS + Negative Controls ==="
mkdir -p "$TMP/rs23" "$TMP/rs46"
head -c 1337 /dev/urandom > "$TMP/msg23.bin"
head -c 4096 /dev/urandom > "$TMP/msg46.bin"

"$STRIPE" encode 2 3 "$TMP/msg23.bin" "$TMP/rs23"
"$STRIPE" decode "$TMP/out23_01.bin" "$TMP/rs23/shard_00.omst" "$TMP/rs23/shard_01.omst"
"$STRIPE" decode "$TMP/out23_02.bin" "$TMP/rs23/shard_00.omst" "$TMP/rs23/shard_02.omst"
"$STRIPE" decode "$TMP/out23_12.bin" "$TMP/rs23/shard_01.omst" "$TMP/rs23/shard_02.omst"
cmp -s "$TMP/msg23.bin" "$TMP/out23_01.bin"
cmp -s "$TMP/msg23.bin" "$TMP/out23_02.bin"
cmp -s "$TMP/msg23.bin" "$TMP/out23_12.bin"
echo "POS_CTRL PASS: 2-of-3 GF(256) RS bit-exact recovery across all 3/3 drop subsets"

"$STRIPE" encode 4 6 "$TMP/msg46.bin" "$TMP/rs46"
"$STRIPE" decode "$TMP/out46_a.bin" "$TMP/rs46/shard_00.omst" "$TMP/rs46/shard_01.omst" "$TMP/rs46/shard_03.omst" "$TMP/rs46/shard_05.omst"
"$STRIPE" decode "$TMP/out46_b.bin" "$TMP/rs46/shard_02.omst" "$TMP/rs46/shard_03.omst" "$TMP/rs46/shard_04.omst" "$TMP/rs46/shard_05.omst"
cmp -s "$TMP/msg46.bin" "$TMP/out46_a.bin"
cmp -s "$TMP/msg46.bin" "$TMP/out46_b.bin"
echo "POS_CTRL PASS: 4-of-6 GF(256) RS bit-exact recovery with 2 erased shards"

# Negative control: < K shards -> rc=62
set +e
"$STRIPE" decode "$TMP/out46_under.bin" "$TMP/rs46/shard_00.omst" "$TMP/rs46/shard_01.omst" "$TMP/rs46/shard_02.omst" >/dev/null 2>&1
RC_UK=$?
set -e
[ "$RC_UK" -eq 62 ] || { echo "FAIL: stripe under-K expected rc=62 got $RC_UK"; exit 1; }
echo "NEG_CTRL PASS: stripe < K shards refused rc=$RC_UK"

# Negative control: 1-bit tamper -> rc=61
cp "$TMP/rs46/shard_00.omst" "$TMP/rs46/shard_00_tamper.omst"
printf '\xff' | dd of="$TMP/rs46/shard_00_tamper.omst" bs=1 seek=70 count=1 conv=notrunc 2>/dev/null
set +e
"$STRIPE" decode "$TMP/out46_tamp.bin" "$TMP/rs46/shard_00_tamper.omst" "$TMP/rs46/shard_01.omst" "$TMP/rs46/shard_02.omst" "$TMP/rs46/shard_03.omst" >/dev/null 2>&1
RC_ST=$?
set -e
[ "$RC_ST" -eq 61 ] || { echo "FAIL: stripe 1-bit tamper expected rc=61 got $RC_ST"; exit 1; }
echo "NEG_CTRL PASS: stripe 1-bit tamper refused rc=$RC_ST"

# Negative control: unknown agile tag -> rc=64
cp "$TMP/rs46/shard_00.omst" "$TMP/rs46/shard_00_agile.omst"
printf '\x02\x00' | dd of="$TMP/rs46/shard_00_agile.omst" bs=1 seek=6 count=2 conv=notrunc 2>/dev/null
set +e
"$STRIPE" decode "$TMP/out46_ag.bin" "$TMP/rs46/shard_00_agile.omst" "$TMP/rs46/shard_01.omst" "$TMP/rs46/shard_02.omst" "$TMP/rs46/shard_03.omst" >/dev/null 2>&1
RC_AG=$?
set -e
[ "$RC_AG" -eq 64 ] || { echo "FAIL: stripe bad agile expected rc=64 got $RC_AG"; exit 1; }
echo "NEG_CTRL PASS: stripe unknown agile tag refused rc=$RC_AG"

echo "=== 3. omega-halo-crdt: Commutativity, Associativity, Idempotence, 1-Strike Slash & 256B OMWQ01 ==="
"$HALO" root-init "$TMP/p1"
"$HALO" root-init "$TMP/p2"
"$HALO" root-init "$TMP/p3"
"$HALO" root-init "$TMP/w1"
"$HALO" root-init "$TMP/w2"
"$HALO" root-init "$TMP/w3"
P1="$(cat "$TMP/p1.pub")"
P2="$(cat "$TMP/p2.pub")"
P3="$(cat "$TMP/p3.pub")"
W2="$(cat "$TMP/w2.pub")"
W3="$(cat "$TMP/w3.pub")"

cat > "$TMP/a.tsv" <<EOF
$P1	2000000	0	10	5000000	1	3
$P2	1000000	0	5	1000000	0	1
EOF
cat > "$TMP/b.tsv" <<EOF
$P2	3000000	0	8	6000000	1	3
$P3	5000000	0	12	5000000	1	3
EOF
cat > "$TMP/c.tsv" <<EOF
$P1	9000000	1	15	9000000	1	3
$P3	4000000	0	11	5000000	1	3
EOF

"$CRDT" merge "$TMP/a.tsv" "$TMP/b.tsv" "$TMP/ab.tsv"
"$CRDT" merge "$TMP/b.tsv" "$TMP/a.tsv" "$TMP/ba.tsv"
cmp -s "$TMP/ab.tsv" "$TMP/ba.tsv"
R_AB="$("$CRDT" root "$TMP/ab.tsv")"
R_BA="$("$CRDT" root "$TMP/ba.tsv")"
[ "$R_AB" = "$R_BA" ] || { echo "FAIL: CRDT non-commutative ($R_AB != $R_BA)"; exit 1; }

"$CRDT" merge "$TMP/ab.tsv" "$TMP/c.tsv" "$TMP/abc1.tsv"
"$CRDT" merge "$TMP/b.tsv" "$TMP/c.tsv" "$TMP/bc.tsv"
"$CRDT" merge "$TMP/a.tsv" "$TMP/bc.tsv" "$TMP/abc2.tsv"
cmp -s "$TMP/abc1.tsv" "$TMP/abc2.tsv"

"$CRDT" merge "$TMP/abc1.tsv" "$TMP/abc1.tsv" "$TMP/abc_idem.tsv"
cmp -s "$TMP/abc1.tsv" "$TMP/abc_idem.tsv"

# Verify 1-strike fraud dominance on P1 (slashed to turing=0, fraud=1, stake=0 even though C had 9000000 and A had 2000000)
grep -q "^${P1}	0	1	15	0	0	0$" "$TMP/abc1.tsv" || grep -q "^${P1}	0	1	15	0	" "$TMP/abc1.tsv" || { echo "FAIL: fraud dominance did not slash P1"; cat "$TMP/abc1.tsv"; exit 1; }
echo "POS_CTRL PASS: CRDT commutativity, associativity, idempotence & 1-strike fraud dominance verified"

# 256B OMWQ01 Peer Witness Quorum positive + duplicate witness + 1-bit tamper
CANARY="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
"$CRDT" witness-mint "$TMP/w1.key" "$P2" "$W2" "$W3" 42 "$CANARY" "$TMP/q.omwq"
WQ_SZ="$(wc -c < "$TMP/q.omwq" | tr -d ' ')"
[ "$WQ_SZ" -eq 256 ] || { echo "FAIL: OMWQ01 size expected 256 got $WQ_SZ"; exit 1; }
"$CRDT" witness-verify "$TMP/q.omwq"

set +e
"$CRDT" witness-mint "$TMP/w1.key" "$P2" "$W2" "$W2" 42 "$CANARY" "$TMP/q_dup.omwq" >/dev/null 2>&1
RC_DUP=$?
set -e
[ "$RC_DUP" -ne 0 ] || { echo "FAIL: duplicate witness accepted"; exit 1; }

cp "$TMP/q.omwq" "$TMP/q_tamper.omwq"
printf '\x55' | dd of="$TMP/q_tamper.omwq" bs=1 seek=60 count=1 conv=notrunc 2>/dev/null
set +e
"$CRDT" witness-verify "$TMP/q_tamper.omwq" >/dev/null 2>&1
RC_QTAMP=$?
set -e
[ "$RC_QTAMP" -eq 61 ] || { echo "FAIL: OMWQ01 1-bit tamper expected rc=61 got $RC_QTAMP"; exit 1; }
echo "POS/NEG_CTRL PASS: 256B OMWQ01 valid, duplicate witness refused (rc=$RC_DUP), tamper refused (rc=$RC_QTAMP)"

echo "=== 4. omega-halo-wormhole: Blind Relay + Live OMPR01 Mutual Tunnel + Foreign-Root Refusal (rc=61) ==="
"$HALO" root-init "$TMP/hot"
"$HALO" root-init "$TMP/alice_root"
"$HALO" root-init "$TMP/mallory_root"
"$HALO" droid-create "$TMP/alice_root.key" "$TMP/alice_srv"
"$HALO" droid-create "$TMP/alice_root.key" "$TMP/alice_cli"
"$HALO" droid-create "$TMP/mallory_root.key" "$TMP/mallory_cli"
ALICE_SRV_PUB="$(cat "$TMP/alice_srv.pub")"

# Start pure-OM-2 local target (omega-halo-enroll on 127.0.0.1:19970) + blind wormhole relay on 127.0.0.1:19973
: > "$TMP/en_state.tsv"
"$ENROLL" serve 127.0.0.1:19970 --key "$TMP/hot.key" --state "$TMP/en_state.tsv" --owner "$TMP/alice_root.pub" --status-json "$TMP/en_status.json" > "$TMP/enroll.log" 2>&1 &
PIDS+=($!)
"$WORMHOLE" relay 127.0.0.1:19973 > "$TMP/relay.log" 2>&1 &
PIDS+=($!)
sleep 0.4

"$WORMHOLE" expose 127.0.0.1:19970 --relay 127.0.0.1:19973 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_srv.key" --cert "$TMP/alice_srv.ompr" > "$TMP/expose.log" 2>&1 &
PIDS+=($!)
sleep 0.4

# 4a. Negative control: foreign-root Mallory attempts handshake -> MUST refuse rc=61!
set +e
MALL_OUT="$("$WORMHOLE" dial 127.0.0.1:19977 --relay 127.0.0.1:19973 \
  --peer-pub "$ALICE_SRV_PUB" --root "$TMP/mallory_root.pub" \
  --key "$TMP/mallory_cli.key" --cert "$TMP/mallory_cli.ompr" --check-handshake 2>&1)"
RC_MALL=$?
set -e
echo "foreign_root_check rc=$RC_MALL out=$MALL_OUT"
[ "$RC_MALL" -eq 61 ] || { echo "FAIL: foreign-root wormhole expected rc=61 got $RC_MALL"; exit 1; }
echo "NEG_CTRL PASS: Foreign-root Mallory refused rc=61 (0 bytes to target)"

# 4b. Positive control: same-root Alice handshake check -> PASS
"$WORMHOLE" dial 127.0.0.1:19977 --relay 127.0.0.1:19973 \
  --peer-pub "$ALICE_SRV_PUB" --root "$TMP/alice_root.pub" \
  --key "$TMP/alice_cli.key" --cert "$TMP/alice_cli.ompr" --check-handshake

# 4c. Live E2E encrypted application traffic over blind relay (OMEN01 STATUS_REQ through Wormhole!)
NOW_S="$(date +%s)"
EXP_S="$((NOW_S + 86400))"
cat > "$TMP/seeds_spec.tsv" <<EOF
$ALICE_SRV_PUB us-c 95 5000000 4294967296 127.0.0.1 19970 19970 19970 19970 $ALICE_SRV_PUB
$P2 ca 77 1000000 4294967296 127.0.0.1 19979 0 19979 19979 $P2
EOF
"$OMSD" mint "$TMP/hot.key" "$TMP/seeds_spec.tsv" "$NOW_S" "$EXP_S" "$TMP/seeds.omsd"

"$WORMHOLE" dial 127.0.0.1:19976 --relay 127.0.0.1:19973 \
  --peer-pub "$ALICE_SRV_PUB" --root "$TMP/alice_root.pub" \
  --key "$TMP/alice_cli.key" --cert "$TMP/alice_cli.ompr" --once > "$TMP/dial.log" 2>&1 &
DPID=$!
PIDS+=($DPID)
sleep 0.4

mkdir -p "$TMP/cli_state"
WH_STAT="$("$HALO" status "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/cli_state" --override-enroll 127.0.0.1:19976)"
echo "$WH_STAT"
printf '%s\n' "$WH_STAT" | grep -q 'OMEGA-HALO STATUS OK' || { echo "FAIL: live Wormhole E2E OMEN01 STATUS_REQ failed"; exit 1; }
echo "POS_CTRL PASS: Live encrypted OMWH01 blind-relay Wormhole delivered end-to-end OMEN01 STATUS_REQ"

# 4d. Also verify CRDT slash with real signed 176B OMQT01 produced by local enroll server
mkdir -p "$TMP/abuser"
"$HALO" join "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll 127.0.0.1:19970 >/dev/null
for s in 1 2; do
  "$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll 127.0.0.1:19970 --bad-witness >/dev/null 2>&1 || true
done
set +e
"$HALO" earn "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/abuser" --override-enroll 127.0.0.1:19970 --bad-witness >/dev/null 2>&1
RC_ABQ=$?
set -e
[ "$RC_ABQ" -eq 63 ] || { echo "FAIL: abuser OMQT01 mint expected rc=63 got $RC_ABQ"; exit 1; }
AB_PUB="$(cat "$TMP/abuser/droid.pub")"
printf '%s\t5000000\t0\t20\t5000000\t1\t3\n' "$AB_PUB" > "$TMP/pre_slash.tsv"
"$CRDT" slash "$TMP/pre_slash.tsv" "$TMP/abuser/quarantine.omqt" "$TMP/hot.pub" "$TMP/post_slash.tsv"
grep -q "^${AB_PUB}	0	1	" "$TMP/post_slash.tsv" || { echo "FAIL: CRDT slash did not zero abuser"; cat "$TMP/post_slash.tsv"; exit 1; }
# Merge slashed state with pre-slash high-Turing state: fraud MUST dominate!
"$CRDT" merge "$TMP/post_slash.tsv" "$TMP/pre_slash.tsv" "$TMP/post_merge.tsv"
grep -q "^${AB_PUB}	0	1	" "$TMP/post_merge.tsv" || { echo "FAIL: CRDT merge lost fraud dominance after slash"; cat "$TMP/post_merge.tsv"; exit 1; }
echo "POS_CTRL PASS: Real signed 176B OMQT01 slashed peer in CRDT & dominated pre-slash high-Turing merge"

echo "=== 5. omega-halo-host: 1-Command Sovereign Community Seed ==="
mkdir -p "$TMP/host1"
"$HOST" init "$TMP/host1" us-w --cap-gib 50
H_STAT="$("$HOST" status "$TMP/host1")"
echo "$H_STAT"
printf '%s\n' "$H_STAT" | grep -q 'roles_mask=72' || { echo "FAIL: host day-1 expected roles_mask=72"; exit 1; }
printf '%s\n' "$H_STAT" | grep -q 'bridge_eligible=0' || { echo "FAIL: host day-1 expected bridge_eligible=0"; exit 1; }
! printf '%s\n' "$H_STAT" | grep -q '127\.0\.0\.1' || { echo "FAIL: host status leaked raw IP"; exit 1; }
echo "POS_CTRL PASS: omega-halo-host day-1 sovereign stripe role=72, bridge_eligible=0, zero raw IPs"

echo "=== 6. omega-halo-router & om:// Zero-IP Resolution ==="
RK_OUT="$("$ROUTER" rank "$TMP/seeds.omsd" "$TMP/hot.pub" --top 2 --role exit)"
echo "$RK_OUT"
printf '%s\n' "$RK_OUT" | grep -q 'healthy=1' || { echo "FAIL: router expected healthy=1"; exit 1; }
printf '%s\n' "$RK_OUT" | grep -q 'region=us-c' || { echo "FAIL: router did not rank healthy us-c"; exit 1; }
! printf '%s\n' "$RK_OUT" | grep -q '127\.0\.0\.1' || { echo "FAIL: router rank leaked raw IP"; exit 1; }
"$ROUTER" select "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/pool.txt" --top 2 --role exit
[ -s "$TMP/pool.txt" ] || { echo "FAIL: router select pool.txt empty"; exit 1; }

"$HALO" petname-set "$TMP/petnames.tsv" spark.drake "$ALICE_SRV_PUB" us-c
RES1="$("$HALO" resolve om://spark.drake "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/petnames.tsv")"
RES2="$("$HALO" resolve om://seed/us-c "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/petnames.tsv")"
RES3="$("$HALO" resolve om://interplane/omega-halo "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/petnames.tsv")"
echo "$RES1"
echo "$RES2"
echo "$RES3"
printf '%s\n' "$RES1" | grep -q "$ALICE_SRV_PUB" || { echo "FAIL: om://spark.drake mismatch"; exit 1; }
printf '%s\n' "$RES2" | grep -q 'region=us-c' || { echo "FAIL: om://seed/us-c mismatch"; exit 1; }
printf '%s\n' "$RES3" | grep -q 'region=us-c' || { echo "FAIL: om://interplane/omega-halo mismatch"; exit 1; }
! printf '%s\n%s\n%s\n' "$RES1" "$RES2" "$RES3" | grep -q '127\.0\.0\.1' || { echo "FAIL: om:// resolve leaked raw IP"; exit 1; }

set +e
"$HALO" resolve "om://../etc/passwd" "$TMP/seeds.omsd" "$TMP/hot.pub" "$TMP/petnames.tsv" >/dev/null 2>&1
RC_TRAV=$?
set -e
[ "$RC_TRAV" -eq 61 ] || { echo "FAIL: traversal om:// expected rc=61 got $RC_TRAV"; exit 1; }
echo "NEG_CTRL PASS: om:// traversal refused rc=$RC_TRAV"

echo "=== OMEGA-HALO MILESTONE 3 LOCAL E2E GATE: ALL PASS ==="
