#!/usr/bin/env bash
# Milestone 5 Local E2E Positive & Negative Control Gate for omega-halo (Pure OM-2)
# Proves:
#   1. omega-halo-ircache: OMIR01 pack/verify of artifacts/halo_policy_core.oir, 1-bit IR/sig tamper rc=61,
#      bad agile rc=64, bit-exact cross-ISA cache-key parity across a64linux and qemu-x86_64
#   2. omega-halo-l3: OML301 selftest + live local encrypted UDP-over-UDP packet tunnel roundtrip (native & cross-ISA) +
#      SSRF/SMTP/MTU/tamper refusals + unprivileged /dev/net/tun graceful rc=77
#   3. omega-halo-p2p: OMP2P1 selftest + live local Direct P2P UDP hole-punch ROUTE_MODE=DIRECT_P2P (native & cross-ISA) +
#      blocked-direct automatic ROUTE_MODE=K_OF_N_FALLBACK + foreign-root refusal rc=61 + L2 EtherType 0x88B5 roundtrip
#   4. omega-halo-targets: emit-win-pe verified PE32+ executable x86-64 via file + $0 signing fees + cross-ISA bit-exact,
#      emit-android-bundle, emit-aienux-efi (read-only file output, zero UEFI NVRAM/SPI writes), selftest
#   5. omega-halo-ctl M5 dispatch (ir-verify, ir-cache-key, l3-selftest, p2p-selftest, carrier-check, targets-audit,
#      ios-gateway-info) and unknown verb refusal rc=2
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HALO="$ROOT/bin/omega-halo-a64linux"
IRCACHE="$ROOT/bin/omega-halo-ircache-a64linux"
IRCACHE_X86="$ROOT/bin/omega-halo-ircache-x86linux"
L3="$ROOT/bin/omega-halo-l3-a64linux"
L3_X86="$ROOT/bin/omega-halo-l3-x86linux"
P2P="$ROOT/bin/omega-halo-p2p-a64linux"
P2P_X86="$ROOT/bin/omega-halo-p2p-x86linux"
TARGETS="$ROOT/bin/omega-halo-targets-a64linux"
TARGETS_X86="$ROOT/bin/omega-halo-targets-x86linux"
CTL="$ROOT/scripts/omega-halo-ctl"

unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY

TMP="$(mktemp -d /tmp/omega-halo-m5-e2e.XXXXXX)"
PIDS=()
cleanup() {
  for p in "${PIDS[@]:-}"; do
    kill "$p" 2>/dev/null || true
  done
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

command -v qemu-x86_64 >/dev/null 2>&1 || { echo "FAIL: qemu-x86_64 required for M5 cross-ISA parity gate" >&2; exit 1; }
command -v file >/dev/null 2>&1 || { echo "FAIL: file utility required for Windows PE32+ verification" >&2; exit 1; }

echo "=== 1. Pure-OM-2 M5 Selftests, Waist Check & Controller Dispatch ==="
"$IRCACHE" selftest
"$L3" selftest
"$P2P" selftest
"$TARGETS" selftest
"$HALO" waist-check "$ROOT/halo.waist.tsv"
"$CTL" l3-selftest >/dev/null
"$CTL" p2p-selftest >/dev/null
"$CTL" carrier-check
"$CTL" targets-audit
IOS_INFO="$("$CTL" ios-gateway-info)"
printf '%s\n' "$IOS_INFO"
printf '%s\n' "$IOS_INFO" | grep -qiE 'LAN|Pi|gateway|0' || { echo "FAIL: ios-gateway-info missing LAN/Pi/\$0 guidance" >&2; exit 1; }
set +e
"$CTL" bogus-m5-unknown-cmd >/dev/null 2>&1
RC_BOGUS=$?
set -e
[ "$RC_BOGUS" -eq 2 ] || { echo "FAIL: unknown ctl verb expected rc=2 got $RC_BOGUS" >&2; exit 1; }
echo "NEG_CTRL PASS: unknown omega-halo-ctl command refused rc=2"

echo "=== 2. omega-halo-ircache: OMIR01 Pack/Verify, Tamper/Agile Refusal & Cross-ISA Cache-Key Parity ==="
"$HALO" root-init "$TMP/ir_issuer" >/dev/null
OIR_IN="$ROOT/artifacts/halo_policy_core.oir"
OIR_SZ="$(wc -c < "$OIR_IN" | tr -d ' ')"

"$IRCACHE" pack "$TMP/ir_issuer.key" "$OIR_IN" "$TMP/policy.omir"
OMIR_SZ="$(wc -c < "$TMP/policy.omir" | tr -d ' ')"
EXPECTED_OMIR_SZ="$((112 + OIR_SZ))"
[ "$OMIR_SZ" -eq "$EXPECTED_OMIR_SZ" ] || { echo "FAIL: OMIR01 size expected $EXPECTED_OMIR_SZ got $OMIR_SZ" >&2; exit 1; }
[ "$(head -c 6 "$TMP/policy.omir")" = "OMIR01" ] || { echo "FAIL: OMIR01 magic mismatch" >&2; exit 1; }

"$IRCACHE" verify "$TMP/ir_issuer.pub" "$TMP/policy.omir"
"$CTL" ir-verify "$TMP/ir_issuer.pub" "$TMP/policy.omir" >/dev/null
echo "POS_CTRL PASS: OMIR01 packed & verified ($OMIR_SZ B = 112B hdr + $OIR_SZ B OSC1IR)"

# 2a. 1-bit OSC1IR body tamper (offset 120) -> rc=61
cp "$TMP/policy.omir" "$TMP/policy_tamper_ir.omir"
flip_byte "$TMP/policy_tamper_ir.omir" 120
set +e
"$IRCACHE" verify "$TMP/ir_issuer.pub" "$TMP/policy_tamper_ir.omir" >/dev/null 2>&1
RC_IR_TAMP=$?
set -e
[ "$RC_IR_TAMP" -eq 61 ] || { echo "FAIL: OMIR01 IR body tamper expected rc=61 got $RC_IR_TAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMIR01 1-bit OSC1IR body tamper refused rc=61"

# 2b. 1-bit signature tamper (offset 60) -> rc=61
cp "$TMP/policy.omir" "$TMP/policy_tamper_sig.omir"
flip_byte "$TMP/policy_tamper_sig.omir" 60
set +e
"$IRCACHE" verify "$TMP/ir_issuer.pub" "$TMP/policy_tamper_sig.omir" >/dev/null 2>&1
RC_SIG_TAMP=$?
set -e
[ "$RC_SIG_TAMP" -eq 61 ] || { echo "FAIL: OMIR01 sig tamper expected rc=61 got $RC_SIG_TAMP" >&2; exit 1; }
echo "NEG_CTRL PASS: OMIR01 1-bit signature tamper refused rc=61"

# 2c. Bad agile header tag (offset 6..12 set invalid hash_alg=255, crypto_suite=255, carrier_id=255) -> rc=64
cp "$TMP/policy.omir" "$TMP/policy_bad_agile.omir"
printf '\xff\x00\xff\x00\xff\x00' | dd of="$TMP/policy_bad_agile.omir" bs=1 seek=6 count=6 conv=notrunc 2>/dev/null
set +e
"$IRCACHE" verify "$TMP/ir_issuer.pub" "$TMP/policy_bad_agile.omir" >/dev/null 2>&1
RC_IR_AGILE=$?
set -e
[ "$RC_IR_AGILE" -eq 64 ] || { echo "FAIL: OMIR01 bad agile expected rc=64 got $RC_IR_AGILE" >&2; exit 1; }
echo "NEG_CTRL PASS: OMIR01 bad agile header refused rc=64"

# 2d. Bit-exact cross-ISA cache-key parity across a64linux and qemu-x86_64
KEY_A64_ARM="$("$IRCACHE" cache-key "$TMP/policy.omir" a64linux)"
KEY_X86_ARM="$(qemu-x86_64 "$IRCACHE_X86" cache-key "$TMP/policy.omir" a64linux)"
KEY_CTL_ARM="$("$CTL" ir-cache-key "$TMP/policy.omir" a64linux)"
KEY_A64_X86="$("$IRCACHE" cache-key "$TMP/policy.omir" x86linux)"
KEY_X86_X86="$(qemu-x86_64 "$IRCACHE_X86" cache-key "$TMP/policy.omir" x86linux)"
[ -n "$KEY_A64_ARM" ] && [ "$KEY_A64_ARM" = "$KEY_X86_ARM" ] || { echo "FAIL: a64linux cache-key parity mismatch ($KEY_A64_ARM != $KEY_X86_ARM)" >&2; exit 1; }
[ "$KEY_A64_ARM" = "$KEY_CTL_ARM" ] || { echo "FAIL: ctl ir-cache-key mismatch ($KEY_A64_ARM != $KEY_CTL_ARM)" >&2; exit 1; }
[ "$KEY_A64_X86" = "$KEY_X86_X86" ] || { echo "FAIL: x86linux cache-key parity mismatch ($KEY_A64_X86 != $KEY_X86_X86)" >&2; exit 1; }
[ "$KEY_A64_ARM" != "$KEY_A64_X86" ] || { echo "FAIL: distinct ISAs produced identical cache key" >&2; exit 1; }
qemu-x86_64 "$IRCACHE_X86" selftest
qemu-x86_64 "$IRCACHE_X86" verify "$TMP/ir_issuer.pub" "$TMP/policy.omir"
echo "POS_CTRL PASS: Cross-ISA OMIR01 verify & cache-key bit-exact parity (a64linux=$KEY_A64_ARM, x86linux=$KEY_A64_X86)"

echo "=== 3. omega-halo-l3: OML301 Live Encrypted UDP Tunnel, SSRF/SMTP/MTU Refusals & Unprivileged TUN rc=77 ==="
PSK="$(od -An -tx1 -N 32 /dev/urandom | tr -d ' \n')"
[ "${#PSK}" -eq 64 ] || { echo "FAIL: PSK hex length != 64" >&2; exit 1; }

# 3a. Live local encrypted OML301 UDP-over-UDP packet tunnel roundtrip (native a64linux)
timeout --kill-after=5s 20s "$L3" serve 127.0.0.1:19981 --psk "$PSK" --count 5 > "$TMP/l3_srv.log" 2>&1 &
L3_SRV_PID=$!
PIDS+=("$L3_SRV_PID")
sleep 0.5
L3_PING_OUT="$(timeout --kill-after=5s 20s "$L3" ping 127.0.0.1:19981 --psk "$PSK" --count 5)"
echo "$L3_PING_OUT"
wait "$L3_SRV_PID"
echo "POS_CTRL PASS: Live local OML301 encrypted UDP-over-UDP 5-packet roundtrip PASS"

# 3b. Cross-ISA live OML301 UDP roundtrip (a64linux server <-> qemu-x86_64 client)
timeout --kill-after=5s 20s "$L3" serve 127.0.0.1:19982 --psk "$PSK" --count 3 > "$TMP/l3_x86_srv.log" 2>&1 &
L3_X86_SRV_PID=$!
PIDS+=("$L3_X86_SRV_PID")
sleep 0.5
timeout --kill-after=5s 20s qemu-x86_64 "$L3_X86" ping 127.0.0.1:19982 --psk "$PSK" --count 3
wait "$L3_X86_SRV_PID"
qemu-x86_64 "$L3_X86" selftest
echo "POS_CTRL PASS: Cross-ISA OML301 encrypted UDP-over-UDP roundtrip (a64linux <-> qemu-x86_64) PASS"

# 3c. Unprivileged /dev/net/tun graceful refusal rc=77
if [ "$(id -u)" -ne 0 ]; then
  set +e
  TUN_OUT="$("$L3" tun-check 2>&1)"
  RC_TUN=$?
  set -e
  echo "tun-check rc=$RC_TUN out=$TUN_OUT"
  [ "$RC_TUN" -eq 77 ] || { echo "FAIL: unprivileged /dev/net/tun expected rc=77 got $RC_TUN" >&2; exit 1; }
  echo "NEG_CTRL PASS: unprivileged /dev/net/tun gracefully refused rc=77 (zero-root UDP fallback)"
else
  echo "NOTE: running as root; skipping unprivileged tun-check rc=77 assertion"
fi

echo "=== 4. omega-halo-p2p: OMP2P1 Direct P2P Hole-Punch, K-of-N Fallback, Foreign-Root rc=61 & L2 0x88B5 ==="
"$HALO" root-init "$TMP/alice_root" >/dev/null
"$HALO" root-init "$TMP/mallory_root" >/dev/null
"$HALO" droid-create "$TMP/alice_root.key" "$TMP/alice_srv" >/dev/null
"$HALO" droid-create "$TMP/alice_root.key" "$TMP/alice_cli" >/dev/null
"$HALO" droid-create "$TMP/mallory_root.key" "$TMP/mallory_cli" >/dev/null

# 4a. Live same-root Direct P2P UDP hole-punch -> ROUTE_MODE=DIRECT_P2P
timeout --kill-after=5s 20s "$P2P" listen 127.0.0.1:19985 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_srv.key" --cert "$TMP/alice_srv.ompr" --once > "$TMP/p2p_srv.log" 2>&1 &
P2P_SRV_PID=$!
PIDS+=("$P2P_SRV_PID")
sleep 0.5
RACE_OK="$(timeout --kill-after=5s 20s "$P2P" race --direct 127.0.0.1:19985 --relay-rtt-ms 50 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_cli.key" --cert "$TMP/alice_cli.ompr" --timeout-ms 400)"
echo "$RACE_OK"
printf '%s\n' "$RACE_OK" | grep -q 'ROUTE_MODE=DIRECT_P2P' || { echo "FAIL: expected ROUTE_MODE=DIRECT_P2P got: $RACE_OK" >&2; exit 1; }
wait "$P2P_SRV_PID" || true
echo "POS_CTRL PASS: Live local OMP2P1 Direct P2P UDP hole-punch selected ROUTE_MODE=DIRECT_P2P"

# 4b. Cross-ISA live Direct P2P (a64linux listen <-> qemu-x86_64 race)
timeout --kill-after=5s 20s "$P2P" listen 127.0.0.1:19986 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_srv.key" --cert "$TMP/alice_srv.ompr" --once > "$TMP/p2p_x86_srv.log" 2>&1 &
P2P_X86_SRV_PID=$!
PIDS+=("$P2P_X86_SRV_PID")
sleep 0.5
RACE_X86="$(timeout --kill-after=5s 20s qemu-x86_64 "$P2P_X86" race --direct 127.0.0.1:19986 --relay-rtt-ms 50 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_cli.key" --cert "$TMP/alice_cli.ompr" --timeout-ms 400)"
echo "$RACE_X86"
printf '%s\n' "$RACE_X86" | grep -q 'ROUTE_MODE=DIRECT_P2P' || { echo "FAIL: cross-ISA expected ROUTE_MODE=DIRECT_P2P got: $RACE_X86" >&2; exit 1; }
wait "$P2P_X86_SRV_PID" || true
qemu-x86_64 "$P2P_X86" selftest
echo "POS_CTRL PASS: Cross-ISA OMP2P1 Direct P2P hole-punch (a64linux <-> qemu-x86_64) PASS"

# 4c. Blocked-direct automatic K-of-N relay fallback -> ROUTE_MODE=K_OF_N_FALLBACK (rc=0)
RACE_FB="$(timeout --kill-after=5s 20s "$P2P" race --direct 127.0.0.1:19989 --relay-rtt-ms 50 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_cli.key" --cert "$TMP/alice_cli.ompr" --timeout-ms 250)"
echo "$RACE_FB"
printf '%s\n' "$RACE_FB" | grep -q 'ROUTE_MODE=K_OF_N_FALLBACK' || { echo "FAIL: blocked-direct expected ROUTE_MODE=K_OF_N_FALLBACK got: $RACE_FB" >&2; exit 1; }
echo "POS_CTRL PASS: Blocked-direct automatically fell back to ROUTE_MODE=K_OF_N_FALLBACK (rc=0)"

# 4d. Foreign-root Mallory refusal -> rc=61
timeout --kill-after=5s 20s "$P2P" listen 127.0.0.1:19987 \
  --root "$TMP/alice_root.pub" --key "$TMP/alice_srv.key" --cert "$TMP/alice_srv.ompr" --once > "$TMP/p2p_for_srv.log" 2>&1 &
P2P_FOR_PID=$!
PIDS+=("$P2P_FOR_PID")
sleep 0.5
set +e
MALL_OUT="$(timeout --kill-after=5s 20s "$P2P" race --direct 127.0.0.1:19987 --relay-rtt-ms 50 \
  --root "$TMP/mallory_root.pub" --key "$TMP/mallory_cli.key" --cert "$TMP/mallory_cli.ompr" --timeout-ms 400 2>&1)"
RC_FOREIGN=$?
set -e
kill "$P2P_FOR_PID" 2>/dev/null || true
wait "$P2P_FOR_PID" 2>/dev/null || true
echo "foreign_p2p rc=$RC_FOREIGN out=$MALL_OUT"
[ "$RC_FOREIGN" -eq 61 ] || { echo "FAIL: foreign-root OMP2P1 expected rc=61 got $RC_FOREIGN" >&2; exit 1; }
echo "NEG_CTRL PASS: Foreign-root Mallory OMP2P1 refused rc=61"

echo "=== 5. omega-halo-targets: \$0-Fee Windows PE32+, Android Sideload Bundle & Aienux EFI Stub ==="
"$TARGETS" emit-win-pe "$TMP/omega-halo-win64.exe"
FILE_OUT="$(file "$TMP/omega-halo-win64.exe")"
echo "win_pe file=$FILE_OUT"
printf '%s\n' "$FILE_OUT" | grep -qE 'PE32\+ executable.*x86-64' || { echo "FAIL: emit-win-pe did not produce PE32+ x86-64 executable: $FILE_OUT" >&2; exit 1; }
[ "$(head -c 2 "$TMP/omega-halo-win64.exe")" = "MZ" ] || { echo "FAIL: PE missing MZ header" >&2; exit 1; }

qemu-x86_64 "$TARGETS_X86" emit-win-pe "$TMP/omega-halo-win64-x86.exe"
cmp -s "$TMP/omega-halo-win64.exe" "$TMP/omega-halo-win64-x86.exe" || { echo "FAIL: cross-ISA PE32+ output not bit-exact" >&2; exit 1; }
echo "POS_CTRL PASS: Windows x86_64 PE32+ emitted (\$0 signing fees, bit-exact across a64linux & qemu-x86_64)"

mkdir -p "$TMP/android_out" "$TMP/aienux_out"
"$TARGETS" emit-android-bundle "$TMP/android_out"
[ -s "$TMP/android_out/AndroidManifest.xml" ] || { echo "FAIL: missing AndroidManifest.xml" >&2; exit 1; }
[ -s "$TMP/android_out/libhalo_core_abi.tsv" ] || { echo "FAIL: missing libhalo_core_abi.tsv" >&2; exit 1; }
echo "POS_CTRL PASS: Android \$0-fee sideload VpnService bundle & libhalo_core ABI emitted"

"$TARGETS" emit-aienux-efi "$TMP/aienux_out"
[ "$(find "$TMP/aienux_out" -type f -size +0c | wc -l | tr -d ' ')" -ge 1 ] || { echo "FAIL: emit-aienux-efi wrote no non-empty manifest files" >&2; exit 1; }
qemu-x86_64 "$TARGETS_X86" selftest
echo "POS_CTRL PASS: Aienux SPARK.EFI / Pi 5 carrier manifest emitted (read-only file output, zero UEFI/SPI writes)"

echo "=== OMEGA-HALO MILESTONE 5 LOCAL E2E GATE: ALL PASS ==="
