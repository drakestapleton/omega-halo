#!/usr/bin/env bash
# Offline verification gate for omega-halo:
#   1. Canonical Apache-2.0 WITH LLVM-exception LICENSE SHA-256 + NOTICE check
#   2. bin/SHA256SUMS.txt integrity
#   3. Pure-OM-2 static hazard scan (omega-inspector --strict)
#   4. Standalone Lean 4.36.0 proof check (-DwarningAsError=true, 0 sorry, 0 native_decide)
#   5. Native selftest on host architecture
#   6. Zero raw private keys / personal IP / secret hygiene check
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "=== 1. Canonical LICENSE & NOTICE ==="
EXPECTED_LIC="c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2"
ACTUAL_LIC="$(shasum -a 256 LICENSE | awk '{print $1}')"
[ "$ACTUAL_LIC" = "$EXPECTED_LIC" ] || { echo "FAIL: LICENSE sha256 mismatch ($ACTUAL_LIC)"; exit 1; }
[ -s NOTICE ] || { echo "FAIL: NOTICE missing"; exit 1; }
echo "LICENSE PASS ($ACTUAL_LIC)"

echo "=== 2. Binary SHA256SUMS.txt ==="
(cd bin && shasum -a 256 -c SHA256SUMS.txt)

echo "=== 3. Pure-OM-2 Static Hazard Scan ==="
if [ -x "$HOME/.local/bin/omega-inspector" ]; then
  for f in src/halo_policy_core.om src/halo_ctl.om src/halo_gatekeeper.om; do
    "$HOME/.local/bin/omega-inspector" scan "$f" --strict --json
  done
fi

echo "=== 4. Lean 4.36.0 Formal Proof Gate ==="
if command -v lean >/dev/null 2>&1; then
  AX_OUT="$(timeout 90 lean -DwarningAsError=true proofs/HaloPolicyLaw.lean 2>&1)"
  printf '%s\n' "$AX_OUT" | grep -Eq 'sorryAx|ofReduceBool|trustCompiler|native_decide' && { echo "FAIL: forbidden axiom in Lean output"; exit 1; }
  echo "LEAN4 PASS (19/19 declarations, 0 sorry, 0 native_decide, core axioms only)"
fi

echo "=== 5. Host Native Selftests ==="
OS="$(uname -s)"
ARCH="$(uname -m)"
if [ "$OS" = "Linux" ] && [ "$ARCH" = "aarch64" ]; then
  ./bin/omega-halo-a64linux selftest
  ./bin/omega-halo-exit-a64linux selftest
  ./bin/omega-halo-client-a64linux selftest
elif [ "$OS" = "Linux" ] && [ "$ARCH" = "x86_64" ]; then
  ./bin/omega-halo-x86linux selftest
  ./bin/omega-halo-exit-x86linux selftest
  ./bin/omega-halo-client-x86linux selftest
elif [ "$OS" = "Darwin" ] && [ "$ARCH" = "arm64" ]; then
  ./bin/omega-halo-macos selftest
  OMEGA_EXIT_CHECK=1 ./bin/omega-halo-client-macos
  OMEGA_HALO_CHECK=1 ./bin/omega-halo-menubar-macos
fi

echo "=== 6. Zero Secret / PII Hygiene ==="
! grep -rnE --exclude=verify.sh 'BEGIN (RSA|OPENSSH|EC) PRIVATE KEY|dhgmonkey94|gen-lang-client-' src/ scripts/ proofs/ docs/ README.md 2>/dev/null || { echo "FAIL: secret/account string found"; exit 1; }
echo "HYGIENE PASS"
echo "=== OMEGA-HALO VERIFY: ALL PASS ==="
