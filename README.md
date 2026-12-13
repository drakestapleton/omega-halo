# `omega-halo` - Droid-Operated Multi-Seed VPN & Sovereign Interplane Seed Network

> **Zero-Ask Pledge:** Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies, and zero trackers. Licensed under **Apache-2.0 WITH LLVM-exception**.

## What This Unlocks For You

Think of commercial "free" VPNs like borrowing a locked rental van that weighs half a gigabyte, demands root access to your operating system, makes you hand over an email address, and forces all your traffic through one crowded lane. **Omega Halo** flips that model: you download a `350 KiB` pure Seeded Omega (`OM-2`) suite (zero C, zero `libc`, zero Go, zero Rust, zero Docker, zero root daemons), mint your own personal Ed25519 droids inside a cryptographically isolated `192 B` `OMPR01` Personal Realm, solve a fast nonce-bound combinatorial science shard (LABS merit factor or Covering Array), and join the live 6-seed **Omega Droid Network** with zero accounts and zero SSH.

- **Constitutional Hierarchy & Two-Tier Admission (ADR 0047 Amendment `2026-12-12b`, `593edc69`):** `omega-halo` operates as Layer 4 beneath Layer 1 `open-humanity` (`CONSTITUTION.md`, Personal Data Firewall, `oh-share`, `oh-infer`), Layer 2 `bazinga` (`495a3e5`), and Layer 3 `omega-droid-net` / `omega-fleet` / `omega-telepathy` / `omega-zeroip`, alongside `omega-exit` and `p2126` (`omega-inspector` `904ef25`, `synapse-claims` `e3732ff`). Zero free rides apply across all layers:
  - **Tier 1 (Base VPN Onboarding):** Completing verified `OMBN01` useful science work (~10 s target / ~1 ms native AArch64 LABS+CA shards) unlocks bounded `5 GiB/day` (`5,120 MiB/day`) Base egress capped by each seed's `100 GiB/month` breaker.
  - **Tier 2 (Express Lane, Contributor Reserve & Compute):** Express Lane (`lane=2`, `+256 MiB/day` per verified Turing), the isolated Contributor Reserve, and all GPU / `oh-infer` / `OMSW01` compute stay strictly at **`quota = 0`** until the first server-verified `OMRC01`-proven Turing ($\mathcal{T} > 0$, `1 Turing = 1,000,000 micro-bits` held-out MDL compression). Client self-escalation (`omrc_flag=1` / forged `delta_ub`) is refused fail-closed.
- **Issued Leases vs. Metered Route Receipts & Non-Escalation Boundary:** Signed `192 B` `OMHLV1` leases record admission entitlement only and are strictly separated from signed `176 B` `OMCR01-RCPT-V1` metered exit consumption receipts (`omega-halo receipt-verify`). A valid Halo lease grants **zero** vault, account, signing, or payment authority; private tooling (`omega-mandate`) and Astra 6.3 workspaces stay strictly isolated inside the owner's `OMPR01` Personal Cell.
- **Immortal Waist `OM_WAIST_V1.1` (`halo.waist.tsv`):** Retires placeholder `OMMX01` and binds directly to `omega-immortal` (`2b4b26e`: `OMUM01`+`CXNEUR01`, `OMPT01`, `OMIA01`, `OMCR01`+`om-kernel`, `OMGN01`), read-only `astra-cortex` MCP, `omega-evidentia` (`f85e148`: `OMEV01` zero-axiom deductive kernel + `LEAN_SEVERANCE`), `omega-inspector` `OSC1IR v2` (`version=10`), and the 6-droid Science Council (`omega-droids` `752d817`). Full specification in [docs/WAIST_V1.md](docs/WAIST_V1.md) and [docs/ROADMAP.md](docs/ROADMAP.md).
- **Self-Contained macOS `Omega Halo.app` & Fail-Closed Audit Hardening (M2.5):** `scripts/package-macos-app.sh` bundles `omega-halo-menubar-macos`, `omega-halo-ctl`, `halo.waist.tsv`, and all 4 macOS companion binaries inside `Contents/Resources/` with verified `BUNDLE_SHA256SUMS.txt` and ad-hoc `codesign --verify --deep --strict` (zero signing fees). The menu bar resolves its bundled controller via `_NSGetExecutablePath` with zero `~/.local/bin` dependency, unknown `omega-halo-ctl` commands exit `2` fail-closed, and `./scripts/verify.sh --strict-all` enforces an explicit `REQUIRED` vs `OPTIONAL` Verification Target Matrix with zero silent skips.

---

## Side-by-Side Comparison: Omega Halo vs. Popular Free VPNs

All package footprints, privilege counts, active RAM, and live network numbers below were **directly measured on Apple Silicon macOS (`Darwin 25.6.0 arm64`) on 2026-12-12** ([docs/evidence/halo_free_vpn_bench.txt](docs/evidence/halo_free_vpn_bench.txt), [docs/evidence/halo_free_vpn_bench.json](docs/evidence/halo_free_vpn_bench.json)). Anything requiring a privileged root daemon install or mandatory email/CAPTCHA login is kept strictly labeled `NOT_RUN`.

| VPN / Path | Account Wall | Root / SysExt | Measured App Suite Size (macOS) | Ratio vs Halo | Active / Idle RAM | Median HTTPS TTFB | Single-Stream | 6-Stream Parallel | Live Speed Status |
|---|---|---|---|---:|---|---:|---:|---:|---|
| **Omega Halo (6-Node Pool)** | **None** | **0 (zero root)** | **`350 KiB`** (`177 KiB` client + `81 KiB` pool + `92 KiB` `Omega Halo.app`) | `1x` | **`4.45 MiB`** across 7 procs (`0 B` idle) | **`197.4 ms`** | **`49.62 Mbps`** | **`154.58 Mbps`** | `VERIFIED_LIVE` |
| **Omega Halo (Single Exit)** | **None** | **0 (zero root)** | **`350 KiB`** (`1` dylib) | `1x` | **`0.76 MiB`** avg | **`187.9 ms`** | **`51.14 Mbps`** | **`53.57 Mbps`** | `VERIFIED_LIVE` |
| **Tor Free SOCKS5 (`0.4.9.18`)** | None | 0 | `33.2 MiB` (`34,008 KiB` Cellar, `6` dylibs) | `97x` | `52.52 MiB` active (`11.8x` more) | `847.1 ms` | `13.66 Mbps` | `23.20 Mbps` | `VERIFIED_LIVE` (`6.66x` slower parallel) |
| **Cloudflare WARP Free (`2026.9.3927.0`)** | None | **2 root daemons/sysext** | `503.0 MiB` (`515,020 KiB` unpacked pkg) | **`1,471x`** | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `REQUIRES_ROOT_DAEMON_INSTALL (NOT_RUN)` |
| **Proton VPN Free (`6.5.2`)** | **Mandatory email** | **2 helpers/sysext** | `237.1 MiB` (`242,808 KiB` `.app`) | **`694x`** | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `REQUIRES_ACCOUNT_LOGIN (NOT_RUN)` |
| **TunnelBear Free (`5.10.0`)** | **Mandatory email** | **1 root helper** | `122.1 MiB` (`124,992 KiB` `.app`; `2 GB/mo` cap) | **`357x`** | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `REQUIRES_ACCOUNT_LOGIN (NOT_RUN)` |
| **Windscribe Free (`2.24.12`)** | **Mandatory login** | **1 root helper** | `100.6 MiB` (`103,012 KiB` `.app`; `10 GB/mo` cap) | **`294x`** | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `REQUIRES_ACCOUNT_LOGIN (NOT_RUN)` |
| **Tailscale Free (Local Baseline)** | **Mandatory SSO** | **Network SysExt** | `75.1 MiB` (`76,892 KiB` `.app`) | **`220x`** | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` |
| **NordVPN (Commercial Ref)** | **Paid account** | **2 root daemons** | `608.7 MiB` (`623,352 KiB` `.app`) | **`1,781x`** | `24.7 MiB` idle root RSS | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` |
| **Direct ISP Baseline (No VPN)** | None | None | N/A | N/A | N/A | `110.9 ms` | `349.65 Mbps` | `131.01 Mbps` | `VERIFIED_LIVE` |

---

## Formal Proofs, Binary Mutant Extinction & Live Verification

Every security, isolation, admission, metering, and Turing-economics invariant is verified across four independent layers:

1. **Lean 4.36.0 Formal Proofs (`59/59` declarations total across M1 + M2):**
   - **M1 Policy & Wire Core ([proofs/HaloPolicyLaw.lean](proofs/HaloPolicyLaw.lean)):** Bound to canonical `OSC1IR` `artifacts/halo_policy_core.oir` (`SHA-256 f23b24b910be988b15b90514325b198117eea912a04144c73db9b8a0d2585fe8`). Verified with `lean -DwarningAsError=true proofs/HaloPolicyLaw.lean`: **`22/22` declarations (`16` core theorems + `6` broken-model negative controls refuted)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` ([artifacts/lean4_axioms.txt](artifacts/lean4_axioms.txt)).
   - **M2 Enrollment, Projection & Waist Law ([proofs/HaloEnrollmentLaw.lean](proofs/HaloEnrollmentLaw.lean)):** Bound to canonical `OSC1IR` `artifacts/halo_enroll_policy.oir` (`SHA-256 0c6db1cdbfdcae793e179e3d745f597ebc807447406ce615e15f921f9394ef68`). Verified with `lean -DwarningAsError=true proofs/HaloEnrollmentLaw.lean`: **`37/37` declarations (`31` core theorems + `6` broken-model negative controls refuted)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` ([artifacts/lean4_m2_axioms.txt](artifacts/lean4_m2_axioms.txt)).
   - `broken_model_controls` refuted (`12/12`): `neg_ctrl_01_broken_realm_admits_foreign_refuted`, `neg_ctrl_02_broken_waste_rewards_turings_refuted`, `neg_ctrl_03_broken_shared_breaker_cuts_off_contributor_refuted`, `neg_ctrl_04_broken_smtp_open_refuted`, `neg_ctrl_05_broken_waste_never_quarantines_refuted`, `neg_ctrl_06_broken_ompr01_160_overlap_refuted`, `neg_ctrl_replay_bypass`, `neg_ctrl_cap_overflow`, `neg_ctrl_quarantine_leak`, `neg_ctrl_unverified_express`, `neg_ctrl_bad_suite_accept`, `neg_ctrl_pii_leak`.
2. **Native AArch64 Binary `OSC1IR` Mutant Colliders (`298/308` killed, `100.0%` non-equivalent killed):**
   - **M1 ([artifacts/mutants_killed.tsv](artifacts/mutants_killed.tsv)):** `142/148` (`95.9%`) killed (`6` verified equivalent clamp-boundary survivors).
   - **M2 ([artifacts/mutants_m2_killed.tsv](artifacts/mutants_m2_killed.tsv)):** `156/160` (`97.5%`) killed (`4` verified equivalent clamp-boundary survivors; `156/156 = 100.0%` non-equivalent killed).
3. **Live 6-Seed Zero-SSH Self-Enrollment & Quarantine Proof ([docs/evidence/live_m2_6seed_enroll_receipt.txt](docs/evidence/live_m2_6seed_enroll_receipt.txt), [docs/evidence/live_6vm_bazinga_omtn01_receipt.txt](docs/evidence/live_6vm_bazinga_omtn01_receipt.txt)):**
   - **Firewall Isolation (`1/6` open `:19432`):** `omega-halo-enroll` runs on `us-c :19432` ONLY (`allow-omega-halo-enroll` tag on `us-c`); `:19432` is verified `CLOSED` on the other 5 seeds (`ca`, `us-c2`, `us-e`, `us-s`, `us-v`), and `COLD_GUARDIAN` stays strictly offline.
   - **Live Stranger Join + Express Promotion (`6/6 HTTP 200`):** Brand-new unprivileged stranger Droid (`aa7781d7...`) dialed live `us-c :19432` from signed `896 B` `seeds.omsd`, solved a live LABS shard (`score_x100=313`), received signed `192 B` `OMHLV1` (`lane=1`, `5,120 MiB/day`), propagated across all 6 seeds over zero-SSH mutual-Ed25519 `OMTN01` (`zinga lattice-sync` over `omega-droid-node bazinga-tunnel`) in `~2 s`, and connected live (`6/6 HTTP 200`); `omega-halo earn` solved a Covering Array shard (`score_x100=9100`) and promoted to Express (`lane=2`, `5,376 MiB/day`, `1,000,000` micro-bits) across `6/6` seeds.
   - **Live Negative Controls (`6/6` Abuser Rejection + Uninterrupted Owner):** Replayed nonce refused (`rc=66`), `/24` anti-Sybil prefix cap refused 3rd stranger (`rc=67`), and 3-strike adversarial Droid (`0da74a8e...`) triggered `176 B` `OMQT01` quarantine (`rc=63`) and was rejected across all `6/6` live exits (`curl rc=97`) while the Owner pool remained `HTTP 200` uninterrupted.
4. **M2.5 Audit Hardening & Clean Isolated-HOME macOS Replay ([docs/evidence/m25_alignment_audit_receipt.txt](docs/evidence/m25_alignment_audit_receipt.txt)):**
   - **Fail-Closed Verification Matrix (`./scripts/verify.sh --strict-all`):** `31/31` `.om` files `omega-inspector --strict` CLEAN, `19/19` binaries verified (`7/7` `a64linux` native + `7/7` `x86linux` `qemu-x86_64` + `5/5` `macos` Mach-O & bundle SHA-256), `5/5` missing-tool negative controls fail closed (`rc=1`), and `omega-halo-ctl unknown-cmd` fails closed (`rc=2`).
   - **Seam & Anti-Escalation Gate (`./tests/gate_halo_mandate_seam.sh`):** Blocks client `omrc_flag=1`/`delta_ub=1e12` self-escalation, blocks exact `SUBMIT_REQ` replay across enroll daemon restart (`rc=66`), enforces unknown OMTN01-MUX frame refusal, rejects forged/expired/tampered `OMHLV1` at exit, and verifies `176 B` signed `OMCR01` reconnect sub-MiB quota accumulation.
   - **Clean Isolated-HOME macOS Replay (`Darwin 25.6.0 arm64`):** Packaged `Omega Halo.app` verified with repo directory deleted and `env -i HOME=<isolated> PATH=/usr/bin:/bin` (zero `~/.local/bin`): `BUNDLE_SHA256SUMS.txt` `6/6 OK`, `codesign --verify --deep --strict` PASS, all 5 Mach-O binaries `<= 1` dylib (`/usr/lib/libSystem.B.dylib`), `OMEGA_HALO_CHECK=1` resolved `CTL_PATH=<bundle>/Contents/Resources/omega-halo-ctl`, and all 24 menu verbs wired.

---

## Verify It Yourself & Join Today

```bash
# 1. Run the fail-closed Verification Target Matrix (LICENSE, 19 binaries, 31/31 inspector, 59/59 Lean 4, ngcheck, selftests)
./scripts/verify.sh --strict-all

# 2. Run all three local live encrypted E2E positive & negative control gates (M1 + M2 + M2.5 seam)
./tests/gate_halo_e2e.sh
./tests/gate_halo_m2_e2e.sh
./tests/gate_halo_mandate_seam.sh

# 3. Verify immutable evidence checksums from repo root (16/16 OK)
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# 4. Join the live 6-seed Omega Halo network (zero account, zero SSH) & verify checksums first
curl -fsSLO https://interplane.io/halo/SHA256SUMS.txt
curl -fsSLO https://interplane.io/halo/seeds.omsd
curl -fsSLO https://interplane.io/halo/hot.pub
shasum -a 256 -c --ignore-missing SHA256SUMS.txt
./scripts/omega-halo-ctl join ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl earn ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl status ./seeds.omsd ./hot.pub

# 5. Rebuild all 19 native static binaries from pure .om source
./scripts/build.sh all
```

### macOS Apple Silicon (Zero Signing Fees, Self-Contained Bundle)

```bash
(cd bin && shasum -a 256 -c SHA256SUMS.txt)
./scripts/package-macos-app.sh "$HOME/Applications/Omega Halo.app"
(cd "$HOME/Applications/Omega Halo.app/Contents/Resources" && shasum -a 256 -c BUNDLE_SHA256SUMS.txt)
```

---

## What Is NOT Built Yet (Honest Scope)

- **Milestone 3 (`K-of-N` GF(256) Striping, Confluent Multi-Writer CRDT & Personal `OMWH01` Wormholes):** Milestone 2 uses `us-c :19432` as the canonical Admission Droid pushing over zero-SSH `OMTN01` to all 6 seeds (`15s` self-heal poll). Multi-writer Confluent CRDT admission removing `us-c` single-writer reliance, `K-of-N` erasure striping, `om://` zero-IP naming, and 1-command community `omega-halo host` cells are tracked for Milestone 3 (`NOT_BUILT`, see [docs/ROADMAP.md](docs/ROADMAP.md)).
- **Post-Quantum Hybrid (`crypto_suite=2`) & Unlinkable Zero-Knowledge Leases:** Agile envelope tags are active and fail-closed in M2 (`(1, 1, 1)` only); live post-quantum rotation (`ML-KEM-1024`/`ML-DSA-65`) and unlinkable epoch credentials are Milestone 4 (`NOT_BUILT`).
- **Layer-3 `utun`/TUN (UDP / ICMP), Native Windows `.exe`, & Mobile Apps:** Omega Halo runs zero-root TCP SOCKS5 plus remote DNS on Linux `aarch64`, Linux `x86_64` (including Windows WSL 2), and macOS Apple Silicon; native UDP/ICMP TUN mode, native Windows `.exe`, and mobile clients are Milestone 5 (`NOT_BUILT`).
- **Formal side-channel audit:** Pure-OM-2 crypto passes RFC 7748/8032/8439 test vectors and live negative controls, and has not received a third-party constant-time side-channel audit.
- **GPU execution:** `NOT_RUN` (pure CPU/network protocol workload; `XID_DELTA=0`).

## Links & License

- **Live Portal, Signed Directory & Release Kits:** [Omega Halo Portal](https://interplane.io/halo/), [Signed Seed Directory](https://interplane.io/halo/seeds.omsd), [Zero-PII Live Status JSON](https://interplane.io/halo/status.json), [Release Checksums](https://interplane.io/halo/SHA256SUMS.txt), [macOS Release Kit](https://interplane.io/halo/omega-halo-m25-macos-arm64.tar.gz), [Linux aarch64 Kit](https://interplane.io/halo/omega-halo-m25-linux-aarch64.tar.gz), [Linux x86_64 Kit](https://interplane.io/halo/omega-halo-m25-linux-x86_64.tar.gz), and [Benchmark JSON](https://interplane.io/halo/bench.json)
- **Architecture & Master Roadmap:** [OM_WAIST_V1.1 Specification](docs/WAIST_V1.md) and [M1 to M7 Master Roadmap](docs/ROADMAP.md)
- **Canonical Interplane Git:** [Interplane Bare Git Refs](https://interplane.io/drakestapleton/omega-halo.git/info/refs)
- **GitHub Mirror:** [drakestapleton/omega-halo](https://github.com/drakestapleton/omega-halo)
- **License:** **Apache-2.0 WITH LLVM-exception** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
