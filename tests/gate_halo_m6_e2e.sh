#!/usr/bin/env bash
# Milestone 6 Local E2E Positive & Negative Control Gate for omega-halo (Pure OM-2)
# Proves:
#   1. omega-halo-grid: OMSW01 selftest, dispatch/verify (160B hdr + payload), payload/sig tamper rc=61,
#      unconsented public prompt & dirty firewall refusals, settle exact Turing conservation (spot_match=1)
#      and 1-strike 176B OMQT01 slash + requester full refund (spot_match=0 -> rc=63)
#   2. omega-halo-infer: OMIF01 selftest, 256B commit + exact-match audit PASS (rc=0), 1-token cheap-model
#      swap caught by audit (rc=63 + signed 176B OMQT01 -> CRDT lattice slash), 1-bit OMIF01 sig tamper rc=61
#   3. omega-halo-repl: selftest + live strictly read-only verify-ompt01 on omega-immortal patterns.ompt01
#      PASS + copy-to-tmp 1-bit tamper refused rc=61
#   4. Cross-ISA parity via qemu-x86_64 across OMSW01, OMIF01, and patterns.ompt01
#   5. omega-halo-ctl M6 dispatch (grid/infer/repl/compute-check) and unknown verb refusal rc=2
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
CRDT="$ROOT/bin/omega-halo-crdt-a64linux"
GRID="$ROOT/bin/omega-halo-grid-a64linux"
GRID_X86="$ROOT/bin/omega-halo-grid-x86linux"
INFER="$ROOT/bin/omega-halo-infer-a64linux"
INFER_X86="$ROOT/bin/omega-halo-infer-x86linux"
REPL="$ROOT/bin/omega-halo-repl-a64linux"
REPL_X86="$ROOT/bin/omega-halo-repl-x86linux"
CTL="$ROOT/scripts/omega-halo-ctl"
OMPT_REAL="$HOME/workspace/omega-immortal/docs/evidence/patterns.ompt01"

unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

TMP="$(mktemp -d /tmp/omega-halo-m6-e2e.XXXXXX)"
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

command -v qemu-x86_64 >/dev/null 2>&1 || { echo "FAIL: qemu-x86_64 required for M6 cross-ISA parity gate" >&2; exit 1; }
[ -f "$OMPT_REAL" ] || { echo "FAIL: required read-only OMPT01 fixture missing at $OMPT_REAL" >&2; exit 1; }

echo "=== 1. Pure-OM-2 M6 Selftests, Waist Check & Controller Dispatch ==="
"$GRID" selftest
"$INFER" selftest
"$REPL" selftest
"$HALO" waist-check "$ROOT/halo.waist.tsv"
"$CTL" grid-selftest >/dev/null
"$CTL" infer-selftest >/dev/null
"$CTL" repl-selftest >/dev/null
"$CTL" compute-check
set +e
"$CTL" bogus-m6-unknown-cmd >/dev/null 2>&1
RC_BOGUS=$?
set -e
[ "$RC_BOGUS" -eq 2 ] || { echo "FAIL: unknown ctl verb expected rc=2 got $RC_BOGUS" >&2; exit 1; }
echo "NEG_CTRL PASS: unknown omega-halo-ctl command refused rc=2"

echo "=== 2. omega-halo-grid: OMSW01 Dispatch/Verify & Privacy/Firewall Refusals ==="
"$HALO" root-init "$TMP/req" >/dev/null
"$HALO" root-init "$TMP/wrk" >/dev/null
"$HALO" root-init "$TMP/auditor" >/dev/null
WRK_PUB="$(cat "$TMP/wrk.pub")"
EPOCH_S="$(date +%s)"

printf 'omega-halo-m6-verifiable-compute-payload-v1\n' > "$TMP/job_payload.bin"
"$GRID" dispatch "$TMP/req.key" 4 1 1 1 2000000 "$EPOCH_S" "$TMP/job_payload.bin" "$TMP/job.omsw"
OMSW_SZ="$(wc -c < "$TMP/job.omsw" | tr -d ' ')"
[ "$OMSW_SZ" -ge 160 ] || { echo "FAIL: OMSW01 size expected >= 160 got $OMSW_SZ" >&2; exit 1; }
[ "$(head -c 6 "$TMP/job.omsw")" = "OMSW01" ] || { echo "FAIL: OMSW01 magic mismatch" >&2; exit 1; }
"$GRID" verify "$TMP/job.omsw" "$TMP/job_payload.bin"
"$CTL" grid-verify "$TMP/job.omsw" "$TMP/job_payload.bin" >/dev/null
echo "POS_CTRL PASS: OMSW01 dispatched & verified ($OMSW_SZ B)"

# 2a. Payload 1-bit tamper -> rc=61
cp "$TMP/job_payload.bin" "$TMP/job_payload_tamper.bin"
flip_byte "$TMP/job_payload_tamper.bin" 10
set +e
"$GRID" verify "$TMP/job.omsw" "$TMP/job_payload_tamper.bin" >/dev/null 2>&1
RC_PTAMP=$?
set -e
[ "$RC_PTAMP" -eq 61 ] || { echo "FAIL: OMSW01 payload tamper expected rc=61 got $RC_PTAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMSW01 payload tamper refused rc=61"

# 2b. OMSW01 signature 1-bit tamper (offset 120) -> rc=61
cp "$TMP/job.omsw" "$TMP/job_sig_tamper.omsw"
flip_byte "$TMP/job_sig_tamper.omsw" 120
set +e
"$GRID" verify "$TMP/job_sig_tamper.omsw" "$TMP/job_payload.bin" >/dev/null 2>&1
RC_STAMP=$?
set -e
[ "$RC_STAMP" -eq 61 ] || { echo "FAIL: OMSW01 sig tamper expected rc=61 got $RC_STAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMSW01 signature tamper refused rc=61"

# 2c. Unconsented public prompt (scope=1, opt_in=0, fw_clean=1) -> refused non-zero
set +e
"$GRID" dispatch "$TMP/req.key" 4 1 0 1 2000000 "$EPOCH_S" "$TMP/job_payload.bin" "$TMP/bad_optin.omsw" >/dev/null 2>&1
RC_OPT=$?
set -e
[ "$RC_OPT" -ne 0 ] || { echo "FAIL: unconsented public OMSW01 unexpectedly succeeded" >&2; exit 1; }
echo "NEG_CTRL PASS: unconsented public prompt refused rc=$RC_OPT"

# 2d. Dirty Personal Data Firewall (scope=1, opt_in=1, fw_clean=0) -> refused non-zero
set +e
"$GRID" dispatch "$TMP/req.key" 4 1 1 0 2000000 "$EPOCH_S" "$TMP/job_payload.bin" "$TMP/bad_fw.omsw" >/dev/null 2>&1
RC_FW=$?
set -e
[ "$RC_FW" -ne 0 ] || { echo "FAIL: dirty firewall OMSW01 unexpectedly succeeded" >&2; exit 1; }
echo "NEG_CTRL PASS: dirty Personal Data Firewall refused rc=$RC_FW"

# 2e. Sub-floor cost (< 1000000 ub) -> refused non-zero
set +e
"$GRID" dispatch "$TMP/req.key" 4 1 1 1 500000 "$EPOCH_S" "$TMP/job_payload.bin" "$TMP/bad_cost.omsw" >/dev/null 2>&1
RC_COST=$?
set -e
[ "$RC_COST" -ne 0 ] || { echo "FAIL: sub-floor cost OMSW01 unexpectedly succeeded" >&2; exit 1; }
echo "NEG_CTRL PASS: sub-floor Turing cost refused rc=$RC_COST"

# 2f. Optimal alternating specialist scheduling & shared-foundation layer work (L_min = 1 + (S-1)*ceil(P/C))
SCHED_OUT="$("$GRID" plan-schedule 17 8 3 8 2)"
echo "$SCHED_OUT"
EXPECTED_SCHED="OMSW01 SCHEDULE l_min=49 grouped=51 indep=136 actual_loads=49 pairs=136 w_shared=42 w_indep=170 optimal=1"
printf '%s\n' "$SCHED_OUT" | grep -Fq "$EXPECTED_SCHED" || { echo "FAIL: plan-schedule 17 8 3 8 2 mismatch: $SCHED_OUT" >&2; exit 1; }
set +e
"$GRID" plan-schedule 0 8 3 8 2 >/dev/null 2>&1
RC_SBAD=$?
set -e
[ "$RC_SBAD" -ne 0 ] || { echo "FAIL: plan-schedule with S=0 unexpectedly passed" >&2; exit 1; }
echo "POS/NEG_CTRL PASS: optimal alternating specialist schedule verified (49 loads vs 51 grouped / 136 indep; w_shared=42 vs 170; S=0 refused rc=$RC_SBAD)"

echo "=== 3. omega-halo-infer (256B OMIF01) & omega-halo-grid Settlement + 1-Strike Slashing ==="
printf 'Explain the Turing conservation invariant in one concise sentence.\n' > "$TMP/prompt.txt"
printf 'Exact Turing settlement conserves total micro-bits with zero inflation and slashes forged tokens on strike one.\n' > "$TMP/output_ref.txt"
printf 'Exact Turing settlement conserves total micro-bits with zero inflation and slashes forged tokens on strike two.\n' > "$TMP/output_forged.txt"

COMMIT_OUT="$("$INFER" commit "$TMP/wrk.key" 1 "omega-llm-15.8m-om2" "$TMP/prompt.txt" "$TMP/output_ref.txt" 4 "$EPOCH_S" "$TMP/rcpt.omif")"
echo "$COMMIT_OUT"
OMIF_SZ="$(wc -c < "$TMP/rcpt.omif" | tr -d ' ')"
[ "$OMIF_SZ" -eq 256 ] || { echo "FAIL: OMIF01 size expected 256 got $OMIF_SZ" >&2; exit 1; }
[ "$(head -c 6 "$TMP/rcpt.omif")" = "OMIF01" ] || { echo "FAIL: OMIF01 magic mismatch" >&2; exit 1; }

# 3a. Exact-match audit PASS (rc=0)
AUDIT_OK="$("$INFER" audit "$TMP/rcpt.omif" "$TMP/prompt.txt" "$TMP/output_ref.txt" "$TMP/auditor.key" "$TMP/no_slash.omqt")"
echo "$AUDIT_OK"
printf '%s\n' "$AUDIT_OK" | grep -q 'OMIF01 AUDIT PASS' || { echo "FAIL: expected OMIF01 AUDIT PASS got: $AUDIT_OK" >&2; exit 1; }

# 3b. Exact Turing conservation settlement (spot_match=1: 10M + 3M -> 8M + 5M, conserved=1)
SETTLE_OK="$("$GRID" settle "$TMP/job.omsw" "$TMP/rcpt.omif" 1 10000000 3000000 5000000 "$TMP/auditor.key" "$TMP/no_slash_settle.omqt")"
echo "$SETTLE_OK"
printf '%s\n' "$SETTLE_OK" | grep -q 'OMSW01 SETTLED' || { echo "FAIL: expected OMSW01 SETTLED got: $SETTLE_OK" >&2; exit 1; }
printf '%s\n' "$SETTLE_OK" | grep -q 'req_out=8000000' || { echo "FAIL: req_out mismatch: $SETTLE_OK" >&2; exit 1; }
printf '%s\n' "$SETTLE_OK" | grep -q 'wrk_out=5000000' || { echo "FAIL: wrk_out mismatch: $SETTLE_OK" >&2; exit 1; }
printf '%s\n' "$SETTLE_OK" | grep -q 'conserved=1' || { echo "FAIL: missing conserved=1: $SETTLE_OK" >&2; exit 1; }
echo "POS_CTRL PASS: OMIF01 exact audit & OMSW01 Turing conservation settlement verified (8M + 5M = 13M)"

# 3c. 1-token cheap-model swap caught by OMIF01 audit -> rc=63 + signed 176B OMQT01
set +e
AUDIT_CHEAT="$("$INFER" audit "$TMP/rcpt.omif" "$TMP/prompt.txt" "$TMP/output_forged.txt" "$TMP/auditor.key" "$TMP/audit_slash.omqt" 2>&1)"
RC_CHEAT=$?
set -e
echo "forged_audit rc=$RC_CHEAT out=$AUDIT_CHEAT"
[ "$RC_CHEAT" -eq 63 ] || { echo "FAIL: forged output audit expected rc=63 got $RC_CHEAT" >&2; exit 1; }
printf '%s\n' "$AUDIT_CHEAT" | grep -q 'OMIF01 AUDIT MISMATCH SLASHED' || { echo "FAIL: missing OMIF01 AUDIT MISMATCH SLASHED" >&2; exit 1; }
SLASH_SZ="$(wc -c < "$TMP/audit_slash.omqt" | tr -d ' ')"
[ "$SLASH_SZ" -eq 176 ] || { echo "FAIL: audit OMQT01 expected 176 B got $SLASH_SZ" >&2; exit 1; }
[ "$(head -c 6 "$TMP/audit_slash.omqt")" = "OMQT01" ] || { echo "FAIL: audit slash missing OMQT01 magic" >&2; exit 1; }
echo "NEG_CTRL PASS: 1-token cheap-model swap caught rc=63 with signed 176B OMQT01"

# 3d. OMSW01 settle with spot_match=0 -> rc=63 + signed 176B OMQT01 + stake_out=0 + full refund
set +e
SETTLE_SL="$("$GRID" settle "$TMP/job.omsw" "$TMP/rcpt.omif" 0 10000000 3000000 5000000 "$TMP/auditor.key" "$TMP/settle_slash.omqt" 2>&1)"
RC_SSL=$?
set -e
echo "settle_slash rc=$RC_SSL out=$SETTLE_SL"
[ "$RC_SSL" -eq 63 ] || { echo "FAIL: settle spot_match=0 expected rc=63 got $RC_SSL" >&2; exit 1; }
printf '%s\n' "$SETTLE_SL" | grep -q 'OMSW01 SLASHED' || { echo "FAIL: missing OMSW01 SLASHED" >&2; exit 1; }
printf '%s\n' "$SETTLE_SL" | grep -q 'req_refund=10000000' || { echo "FAIL: requester not refunded full 10M" >&2; exit 1; }
printf '%s\n' "$SETTLE_SL" | grep -q 'stake_out=0' || { echo "FAIL: worker stake not zeroed" >&2; exit 1; }
[ "$(wc -c < "$TMP/settle_slash.omqt" | tr -d ' ')" -eq 176 ] || { echo "FAIL: settle OMQT01 != 176 B" >&2; exit 1; }
echo "NEG_CTRL PASS: OMSW01 spot_match=0 slashed stake_out=0, refunded 10M, emitted 176B OMQT01 (rc=63)"

# 3e. Feed signed 176B OMQT01 directly into Confluent CRDT slash proving fraud dominance!
printf '%s\t5000000\t0\t10\t5000000\t1\t3\n' "$WRK_PUB" > "$TMP/crdt_pre.tsv"
"$CRDT" slash "$TMP/crdt_pre.tsv" "$TMP/audit_slash.omqt" "$TMP/auditor.pub" "$TMP/crdt_post.tsv"
grep -q "^${WRK_PUB}	0	1	" "$TMP/crdt_post.tsv" || { echo "FAIL: CRDT slash did not collapse cheating worker"; cat "$TMP/crdt_post.tsv"; exit 1; }
"$CRDT" merge "$TMP/crdt_post.tsv" "$TMP/crdt_pre.tsv" "$TMP/crdt_merged.tsv"
grep -q "^${WRK_PUB}	0	1	" "$TMP/crdt_merged.tsv" || { echo "FAIL: CRDT merge did not preserve fraud dominance"; cat "$TMP/crdt_merged.tsv"; exit 1; }
echo "POS_CTRL PASS: 176B OMQT01 collapsed cheating worker to turing=0/fraud=1/stake=0 across CRDT merge"

# 3f. 1-bit OMIF01 signature tamper (offset 220) -> rc=61
cp "$TMP/rcpt.omif" "$TMP/rcpt_tamper.omif"
flip_byte "$TMP/rcpt_tamper.omif" 220
set +e
"$INFER" audit "$TMP/rcpt_tamper.omif" "$TMP/prompt.txt" "$TMP/output_ref.txt" "$TMP/auditor.key" "$TMP/tamper_slash.omqt" >/dev/null 2>&1
RC_ITAMP=$?
set -e
[ "$RC_ITAMP" -eq 61 ] || { echo "FAIL: OMIF01 sig tamper expected rc=61 got $RC_ITAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMIF01 1-bit signature tamper refused rc=61"

echo "=== 4. omega-halo-repl: Strictly Read-Only Live OMPT01 Blind Mechanism Verification ==="
OMPT_SHA_BEFORE="$(shasum -a 256 "$OMPT_REAL" | awk '{print $1}')"
REPL_OUT="$("$REPL" verify-ompt01 "$OMPT_REAL")"
echo "$REPL_OUT"
printf '%s\n' "$REPL_OUT" | grep -q 'OMPT01 BLIND_REPL_VERIFY PASS' || { echo "FAIL: patterns.ompt01 verification failed: $REPL_OUT" >&2; exit 1; }
"$CTL" repl-verify-ompt01 "$OMPT_REAL" >/dev/null
OMPT_SHA_AFTER="$(shasum -a 256 "$OMPT_REAL" | awk '{print $1}')"
[ "$OMPT_SHA_BEFORE" = "$OMPT_SHA_AFTER" ] || { echo "FAIL: read-only patterns.ompt01 was modified!" >&2; exit 1; }

# 4a. Copy to /tmp and flip 1 byte -> MUST refuse rc=61
cp "$OMPT_REAL" "$TMP/patterns_tamper.ompt01"
OMPT_SZ="$(wc -c < "$TMP/patterns_tamper.ompt01" | tr -d ' ')"
flip_byte "$TMP/patterns_tamper.ompt01" "$((OMPT_SZ / 2))"
set +e
"$REPL" verify-ompt01 "$TMP/patterns_tamper.ompt01" >/dev/null 2>&1
RC_OMPT_TAMP=$?
set -e
[ "$RC_OMPT_TAMP" -eq 61 ] || { echo "FAIL: tampered OMPT01 expected rc=61 got $RC_OMPT_TAMP" >&2; exit 1; }
echo "POS/NEG_CTRL PASS: live read-only patterns.ompt01 verified & copy 1-bit tamper refused rc=61"

echo "=== 5. Cross-ISA Parity (qemu-x86_64 across OMSW01, OMIF01 & patterns.ompt01) ==="
qemu-x86_64 "$GRID_X86" selftest
qemu-x86_64 "$INFER_X86" selftest
qemu-x86_64 "$REPL_X86" selftest
qemu-x86_64 "$GRID_X86" verify "$TMP/job.omsw" "$TMP/job_payload.bin"
SCHED_X86="$(qemu-x86_64 "$GRID_X86" plan-schedule 17 8 3 8 2)"
[ "$SCHED_OUT" = "$SCHED_X86" ] || { echo "FAIL: x86_64 plan-schedule mismatch ($SCHED_X86 != $SCHED_OUT)" >&2; exit 1; }
qemu-x86_64 "$INFER_X86" audit "$TMP/rcpt.omif" "$TMP/prompt.txt" "$TMP/output_ref.txt" "$TMP/auditor.key" "$TMP/no_slash_x86.omqt"
set +e
qemu-x86_64 "$INFER_X86" audit "$TMP/rcpt.omif" "$TMP/prompt.txt" "$TMP/output_forged.txt" "$TMP/auditor.key" "$TMP/slash_x86.omqt" >/dev/null 2>&1
RC_X86_CHEAT=$?
set -e
[ "$RC_X86_CHEAT" -eq 63 ] || { echo "FAIL: x86_64 forged audit expected rc=63 got $RC_X86_CHEAT" >&2; exit 1; }
[ "$(wc -c < "$TMP/slash_x86.omqt" | tr -d ' ')" -eq 176 ] || { echo "FAIL: x86_64 slash OMQT01 != 176 B" >&2; exit 1; }
qemu-x86_64 "$REPL_X86" verify-ompt01 "$OMPT_REAL"
echo "POS_CTRL PASS: Cross-ISA qemu-x86_64 parity verified across OMSW01, OMIF01 (slash rc=63), and patterns.ompt01"

echo "=== OMEGA-HALO MILESTONE 6 LOCAL E2E GATE: ALL PASS ==="
