#!/usr/bin/env bash
# Unconditional fail-closed verification gate for omega-halo:
#   1. Canonical Apache-2.0 WITH LLVM-exception LICENSE SHA-256 + NOTICE check
#   2. bin/SHA256SUMS.txt + docs/evidence/SHA256SUMS.txt integrity
#   3. Pure-OM-2 static hazard scan (omega-inspector on ALL src/ & tests/ .om files — fail closed if missing)
#   4. Standalone Lean 4.36.0 proof check (-DwarningAsError=true, 0 sorry, 0 native_decide) + ngcheck on all .oir
#   5. Host native selftests (including pool --check, waist-check, macOS codesign) — fail closed on unknown host
#   6. Controller fail-closed negative control (unknown command MUST exit 2)
#   7. Zero raw private keys / personal IP / secret hygiene check
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "=== 1. Canonical LICENSE & NOTICE ==="
EXPECTED_LIC="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
ACTUAL_LIC="$(shasum -a 256 LICENSE | awk '{print $1}')"
[ "$ACTUAL_LIC" = "$EXPECTED_LIC" ] || { echo "FAIL: LICENSE sha256 mismatch ($ACTUAL_LIC)" >&2; exit 1; }
[ -s NOTICE ] || { echo "FAIL: NOTICE missing" >&2; exit 1; }
echo "LICENSE PASS ($ACTUAL_LIC)"

echo "=== 2. Binary & Evidence SHA256SUMS.txt ==="
(cd bin && shasum -a 256 -c SHA256SUMS.txt)
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

echo "=== 3. Pure-OM-2 Static Hazard Scan (ALL .om files, fail-closed) ==="
INSPECTOR="${OMEGA_INSPECTOR:-$HOME/.local/bin/omega-inspector}"
[ -x "$INSPECTOR" ] || { echo "FAIL: required omega-inspector binary missing at $INSPECTOR" >&2; exit 1; }

STRICT_FILES=(
  src/halo_policy_core.om
  src/halo_enroll_policy.om
  src/halo_science_shard.om
  src/halo_omsd.om
  src/halo_enroll_server.om
  src/halo_syncd.om
  src/halo_client_join.om
  src/halo_ctl.om
  src/halo_gatekeeper.om
  src/halo_menubar_macos.om
  src/dns_linux.om
  src/exit_pool_core.om
  src/exit_pool_linux.om
  src/plat_linux.om
  src/plat_macos_ng.om
  src/plat_macos_cli_ext.om
  src/proto_client.om
  src/util.om
  src/crypto/sha256.om
  src/crypto/ed25519.om
  src/crypto/ed_sign.om
  src/crypto/chacha.om
  tests/halo_policy_oracle.om
  tests/halo_enroll_oracle.om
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
while IFS= read -r omf; do
  omf="${omf#./}"
  FOUND=0
  for s in "${STRICT_FILES[@]}" "${LEGACY_FILES[@]}"; do
    if [ "$omf" = "$s" ]; then FOUND=1; break; fi
  done
  [ "$FOUND" -eq 1 ] || { echo "FAIL: uncovered .om file not in verify.sh scan list: $omf" >&2; exit 1; }
done < <(find src tests -name '*.om' | sort)
echo "INSPECTOR PASS (100% of src/ and tests/ .om files verified)"

echo "=== 4. Lean 4.36.0 Formal Proof Gate & OSC1IR Check (fail-closed) ==="
LEAN_BIN="$(command -v lean 2>/dev/null || true)"
if [ -z "$LEAN_BIN" ] && [ -x "$HOME/.elan/bin/lean" ]; then
  LEAN_BIN="$HOME/.elan/bin/lean"
fi
[ -n "$LEAN_BIN" ] && [ -x "$LEAN_BIN" ] || { echo "FAIL: required lean binary not found" >&2; exit 1; }
for lf in proofs/HaloPolicyLaw.lean proofs/HaloEnrollmentLaw.lean; do
  [ -f "$lf" ] || { echo "FAIL: missing Lean proof file $lf" >&2; exit 1; }
  AX_OUT="$(timeout --kill-after=10s 120s "$LEAN_BIN" -DwarningAsError=true "$lf" 2>&1)"
  printf '%s\n' "$AX_OUT" | grep -Eq 'sorryAx|ofReduceBool|trustCompiler|native_decide' && { echo "FAIL: forbidden axiom in Lean output ($lf)" >&2; exit 1; }
  echo "LEAN4 PASS ($lf: 0 warnings, 0 sorry, 0 native_decide, core axioms only)"
done

NGCHECK_BIN="${NGCHECK_BIN:-$HOME/workspace/p2126/bin/ngcheck}"
[ -x "$NGCHECK_BIN" ] || { echo "FAIL: required ngcheck binary missing at $NGCHECK_BIN" >&2; exit 1; }
for oir in artifacts/halo_policy_core.oir artifacts/halo_enroll_policy.oir artifacts/halo_policy_oracle.oir artifacts/halo_enroll_oracle.oir; do
  [ -f "$oir" ] || { echo "FAIL: missing OSC1IR artifact $oir" >&2; exit 1; }
  timeout --kill-after=10s 60s "$NGCHECK_BIN" < "$oir"
done

echo "=== 5. Host Native Selftests, Pool Check & Waist Conformance ==="
OS="$(uname -s)"
ARCH="$(uname -m)"
if [ "$OS" = "Linux" ] && [ "$ARCH" = "aarch64" ]; then
  ./bin/omega-halo-a64linux selftest
  ./bin/omega-halo-a64linux waist-check halo.waist.tsv
  ./bin/omega-halo-omsd-a64linux selftest
  ./bin/omega-halo-enroll-a64linux selftest
  ./bin/omega-halo-syncd-a64linux selftest
  ./bin/omega-halo-exit-a64linux selftest
  ./bin/omega-halo-client-a64linux selftest
  ./bin/omega-halo-pool-a64linux --check
elif [ "$OS" = "Linux" ] && [ "$ARCH" = "x86_64" ]; then
  ./bin/omega-halo-x86linux selftest
  ./bin/omega-halo-x86linux waist-check halo.waist.tsv
  ./bin/omega-halo-omsd-x86linux selftest
  ./bin/omega-halo-enroll-x86linux selftest
  ./bin/omega-halo-syncd-x86linux selftest
  ./bin/omega-halo-exit-x86linux selftest
  ./bin/omega-halo-client-x86linux selftest
  ./bin/omega-halo-pool-x86linux --check
elif [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
  ./bin/omega-halo-macos selftest
  ./bin/omega-halo-macos waist-check halo.waist.tsv
  ./bin/omega-halo-omsd-macos selftest
  OMEGA_EXIT_CHECK=1 ./bin/omega-halo-client-macos
  OMEGA_EXIT_CHECK=1 ./bin/omega-halo-pool-macos
  OMEGA_HALO_CHECK=1 ./bin/omega-halo-menubar-macos
  TMP_APP="$(mktemp -d /tmp/omega-halo-app-verify.XXXXXX)/Omega Halo.app"
  ./scripts/package-macos-app.sh "$TMP_APP"
  codesign --verify --deep --strict "$TMP_APP"
  rm -rf "$(dirname "$TMP_APP")"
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
echo "CTL FAIL-CLOSED PASS (unknown cmd rc=2)"

echo "=== 7. Zero Secret / PII Hygiene ==="
! grep -rnE --exclude=verify.sh 'BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|dhgmonkey94|gen-lang-client-' src/ scripts/ proofs/ docs/ README.md 2>/dev/null || { echo "FAIL: secret/account string found" >&2; exit 1; }
echo "HYGIENE PASS"
echo "=== OMEGA-HALO VERIFY: ALL PASS ==="
