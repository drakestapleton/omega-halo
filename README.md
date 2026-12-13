# `omega-halo` - Droid-Operated Multi-Seed VPN, K-of-N Sovereign Fabric & Personal Inference Wormhole

> **Zero-Ask Pledge:** Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies, and zero trackers. Licensed under **Apache-2.0 WITH LLVM-exception**.

## What This Unlocks For You

Think of commercial VPNs and remote tunnels like renting a locked 500 MB delivery truck that demands root privileges on your machine, asks for your email, and sends every packet through one company's choke point. **Omega Halo** flips that model end to end: you download a tiny pure Seeded Omega (`OM-2`) binary suite (zero C, zero `libc`, zero Go, zero Rust, zero Docker, zero root daemons), mint your own Ed25519 droids inside a cryptographically isolated `192 B` `OMPR01` Personal Realm, join the live 6-seed **Omega Droid Network** with zero accounts and zero SSH, stripe private payloads across multiple seeds with `K-of-N` GF(256) Reed-Solomon erasure coding (`OMST01`), and reach your own home machine (like a DGX Spark inference router) over a blind-relay **Personal Wormhole (`OMWH01`)** with zero open firewall ports and zero plaintext exposed to the relay.

- **Milestone 3 Sovereign Fabric & Personal Inference Wormhole (`SHIPPED`):**
  - **Zero-SSH Personal Blind-Relay Wormhole (`OMWH01`, `omega-halo-wormhole`):** Mutual X25519 ephemeral ECDH + Ed25519 + `192 B` `OMPR01` same-root authentication + RFC 8439 ChaCha20-Poly1305 AEAD over any live seed's `:19433` blind relay (`--direct` LAN-first auto-upgrade). Live MacBook -> `us-c :19433` -> DGX Spark `127.0.0.1:18090` benchmark served real Pure-OM-2 inference at **`1.448 s` median (`22.10 tok/s`)** vs **`1.336 s`** for a LAN `ssh -L` tunnel (**`+112 ms`** blind-relay overhead across the public Internet, zero open home ports), while a foreign-root adversary was refused **`rc=61`** with `0 B` reaching Spark.
  - **Systematic `K-of-N` GF(256) Striping (`OMST01`, `omega-halo-stripe`):** Splits encrypted payloads across independent seeds (`RS(2,3)` `3/3` subsets and `RS(4,6)` `15/15` subsets bit-identical SHA-256), refusing tampered shards (`rc=61`), under-`K` sets (`rc=62`), and bad agile tags (`rc=64`).
  - **Confluent Join-Semilattice CRDT & 3-Witness Quorum (`OMWQ01`, `omega-halo-crdt`):** Commutative, associative, idempotent merge (`halo_crdt_policy.oir`) with monotonic 1-strike cryptographic fraud dominance removing single-writer reliance.
  - **1-Command Community Sovereign Host (`omega-halo-host`):** Unbonded hosts join day-1 blind `K-of-N` Sovereign Striping (`roles_mask=72`); Turing-bonded Legacy HTTPS Bridges stay gated behind `>= 5` verified Turings (`5,000,000 ub`) + `>= 3` witnesses and slash to `0` on a single verified fraud proof.
  - **Pure-OM-2 Latency-Racing Router & Zero-IP `om://` Naming (`omega-halo-router`, `halo_om_uri.om`):** Retires legacy `omega-auto-select.py`, resolves `om://spark.drake` petnames / seeds / forge repos with zero raw IPs printed, and ranks all `6/6` live seeds (`26-36 ms` from macOS Apple Silicon).
- **Constitutional Hierarchy & Two-Tier Admission (`ADR 0047` + Amendments `593edc69` & `65069f70`):** `omega-halo` operates as Layer 4 beneath Layer 1 `open-humanity` (`ed33f14`, M1-M3 shipped: `CONSTITUTION.md`, Personal Data Firewall, `oh-share`, `oh-infer`), Layer 2 `bazinga` (`495a3e5`), and Layer 3 `omega-droid-net` / `omega-fleet` / `omega-telepathy` / `omega-zeroip`, alongside `omega-exit` and `p2126` (`omega-inspector` `904ef25`, `synapse-claims` `e3732ff`). Zero free rides apply across all layers:
  - **Tier 1 (Base VPN Onboarding):** Nonce-bound verified `OMBN01` LABS/CA science work unlocks bounded `5 GiB/day` (`5,120 MiB/day`) Base egress capped by each seed's `100 GiB/month` breaker.
  - **Tier 2 (Express Lane, Contributor Reserve & Compute):** Express Lane (`lane=2`, `+256 MiB/day` per verified Turing), the isolated Contributor Reserve, and all GPU / `oh-infer` / `OMSW01` / `omega-loom` (`OMLOOM01` M6) compute stay strictly at **`quota = 0`** until the first server-verified `OMRC01`-proven Turing ($\mathcal{T} > 0$, `1 Turing = 1,000,000 ub`).
- **Zero-Collision Wire Registry (`OMHC01`) & Non-Escalation Boundary:** Signed `192 B` `OMHLV1` leases record admission entitlement only and are strictly separated from signed `176 B` `OMHC01` (`OMHC01-RCPT-V1`) metered exit consumption receipts (`MAGIC_REGISTRY.tsv` `65069f70` resolved the earlier `OMCR01` collision with `omega-immortal`; zero `OMCR01` emitters remain in `omega-halo`). A valid Halo lease grants **zero** vault, account, signing, or payment authority; private tooling (`omega-mandate`) and Astra 6.3 workspaces stay strictly isolated inside the owner's `OMPR01` Personal Cell.
- **Self-Contained macOS `Omega Halo.app` (`9/9` Mach-O, Zero Signing Fees):** `scripts/package-macos-app.sh` bundles `omega-halo-menubar-macos` (26 menu verbs including 1-click Auto-Route Fastest Seeds and Spark Inference Wormhole), `omega-halo-ctl`, `halo.waist.tsv`, and all 8 macOS companion binaries inside `Contents/Resources/` with `BUNDLE_SHA256SUMS.txt` (`10/10 OK`), `1` dylib (`/usr/lib/libSystem.B.dylib`), and ad-hoc `codesign --verify --deep --strict`.

---

## Side-by-Side Comparison: Omega Halo vs. Popular Free VPNs

All package footprints, privilege counts, active RAM, and live VPN throughput numbers below were **directly measured on Apple Silicon macOS (`Darwin 25.6.0 arm64`) on 2026-12-12** ([docs/evidence/halo_free_vpn_bench.txt](docs/evidence/halo_free_vpn_bench.txt), [docs/evidence/halo_free_vpn_bench.json](docs/evidence/halo_free_vpn_bench.json)). Anything requiring a privileged root daemon install or mandatory email/CAPTCHA login is kept strictly labeled `NOT_RUN`.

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

### Flagship Live Benchmark: Zero-SSH Personal Inference Wormhole (`om://spark.drake`)

Measured live on 2026-12-13 from Apple Silicon macOS (`omega-halo-wormhole-macos`) to DGX Spark (`127.0.0.1:18090`, strictly loopback-only with direct LAN probe `UNREACHABLE`) serving Pure-OM-2 `omega-llm-15.8m-om2` (`32` completion tokens, `temperature=0`, `3` trials per path; full receipt in [docs/evidence/live_m3_sovereign_receipt.txt](docs/evidence/live_m3_sovereign_receipt.txt)):

| Transport Path | Open Spark Ports | SSH Keys Needed | Median Total (32 tok) | Throughput | Status |
|---|---|---|---:|---:|---|
| **OMWH01 Global Blind Relay (`Mac -> us-c :19433 -> Spark`)** | **0 (loopback only)** | **0 (zero SSH)** | **`1.448 s`** (`+112 ms` vs SSH) | **`22.10 tok/s`** | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **Foreign-Root Adversary (`mallory -> us-c :19433 -> Spark`)** | 0 | 0 | **Refused `rc=61`** (`0 B` to target) | `0 tok/s` | `NEG_CTRL_PASS` |
| **Traditional LAN `ssh -L` Tunnel (`Mac -> Spark LAN`)** | SSH `:22` | Yes | `1.336 s` | `23.95 tok/s` | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **DGX Spark Localhost Direct (`127.0.0.1:18090`)** | Loopback | None | `1.146 s` | `27.92 tok/s` | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **GB10 GPU `qwen4-35b-a3b-om2` / `nvfp4` over Wormhole** | 0 | 0 | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` (GB10 held by live reflex daemon; untouched) |

---

## Dual Formal Proofs, Binary Mutant Extinction & Live Verification

Every isolation, admission, metering, striping, CRDT convergence, and wormhole invariant is verified across five independent layers:

1. **Pure-OM-2 `omega-evidentia` `OMEV01` Zero-Axiom Deductive Proof (`24/24` No-Lean + Dual-Check):**
   - Verified in [proofs/halo_m3.espec](proofs/halo_m3.espec) and [artifacts/evidentia_m3_receipt.txt](artifacts/evidentia_m3_receipt.txt) (`omev01_sha256=c08a21b8cabf35a0cc71914fcf4e35b01db69d54dbb0a6c557db13af2ef56727`, `axioms_mask=0x0000000000000000`, `used_axioms=NONE`).
   - Passes under strict No-Lean environment (`env -i PATH=/usr/bin:/bin`, `EVIDENTIA_VERIFIED_ONLY`) AND Dual-Check with Lean 4.36.0 (`DUAL_VERIFIED`); `--neg-flip-ge-gt` mutation refused **`rc=81`** in both modes.
2. **Lean 4.36.0 Formal Proofs (`104/104` cumulative declarations across M1 + M2 + M2.5 + M3):**
   - **M1 + M2.5 Policy & Metering Law ([proofs/HaloPolicyLaw.lean](proofs/HaloPolicyLaw.lean)):** Bound to `artifacts/halo_policy_core.oir` (`f23b24b9...`). **`29/29` declarations (`20` core + `9` broken-model negative controls)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` ([artifacts/lean4_axioms.txt](artifacts/lean4_axioms.txt)).
   - **M2 + M2.5 Enrollment & Seam Law ([proofs/HaloEnrollmentLaw.lean](proofs/HaloEnrollmentLaw.lean)):** Bound to `artifacts/halo_enroll_policy.oir` (`0c6db1cd...`). **`43/43` declarations (`34` core + `9` broken-model negative controls)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` ([artifacts/lean4_m2_axioms.txt](artifacts/lean4_m2_axioms.txt)).
   - **M3 Sovereign Fabric, CRDT, GF(256) & Wormhole Law ([proofs/HaloSovereignM3Law.lean](proofs/HaloSovereignM3Law.lean)):** Bound to `artifacts/halo_crdt_policy.oir` (`3914bb4b...`). **`32/32` declarations (`26` core + `6` broken-model negative controls)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` ([artifacts/lean4_m3_axioms.txt](artifacts/lean4_m3_axioms.txt)).
   - `broken_model_controls` refuted (`24/24` total across all 3 Lean files, including M3 `neg_ctrl_crdt_noncomm`, `neg_ctrl_fraud_unslash`, `neg_ctrl_unbonded_bridge`, `neg_ctrl_under_k_reconstruct`, `neg_ctrl_foreign_wormhole`, `neg_ctrl_replay_wormhole`).
3. **Native AArch64 Binary `OSC1IR` Mutant Colliders (`400/412` killed, `100.0%` non-equivalent killed):**
   - **M1 ([artifacts/mutants_killed.tsv](artifacts/mutants_killed.tsv)):** `142/148` (`95.9%`) killed (`6` verified equivalent clamp-boundary survivors).
   - **M2 ([artifacts/mutants_m2_killed.tsv](artifacts/mutants_m2_killed.tsv)):** `156/160` (`97.5%`) killed (`4` verified equivalent clamp-boundary survivors).
   - **M3 ([artifacts/mutants_m3_killed.tsv](artifacts/mutants_m3_killed.tsv)):** `102/104` (`98.1%`) killed (`2` verified equivalent clamp-boundary survivors; `102/102 = 100.0%` non-equivalent killed).
4. **Live 6-Seed Global Fleet Rollout (`6/11` Live Owned GCP VMs, `5/11` Extended Regions Absent `NOT_RUN`):**
   - Live upgraded seeds (`ca`, `us-c`, `us-c2`, `us-e`, `us-s`, `us-v`): all `6/6` running `omega-halo-wormhole-relay` (`:19433 OPEN`), `omega-exit` (`omhc01=176`), `omega-droid`, and `omega-halo-syncd`, with `omega-halo-enroll` (`:19432 OPEN`) strictly isolated on `us-c` ONLY (`5/6 CLOSED`) and `COLD_GUARDIAN` strictly offline.
   - Live `omega-halo-router rank` (zero raw IPs printed) verified `6/6` healthy seeds from both DGX Spark (`26-41 ms`) and Apple Silicon MacBook (`26-36 ms`).
   - Extended 5/11 regions (`or`, `eu`, `jp`, `au`, `br`): verified absent across all GCP accounts (`NOT_RUN`).
   - Prior M2 live 6-seed stranger join, Express promotion, replay refusal (`rc=66`), `/24` anti-Sybil cap (`rc=67`), and 3-strike `OMQT01` quarantine across `6/6` exits remain verified in [docs/evidence/live_m2_6seed_enroll_receipt.txt](docs/evidence/live_m2_6seed_enroll_receipt.txt).
5. **Fail-Closed Verification Matrix & Clean Isolated-HOME macOS Replay ([docs/evidence/live_m3_sovereign_receipt.txt](docs/evidence/live_m3_sovereign_receipt.txt)):**
   - `./scripts/verify.sh --strict-all`: `33/33` binaries verified (`12` `a64linux` native + `12` `x86linux` `qemu-x86_64` + `9` `macos` Mach-O), `39/39` `.om` files `omega-inspector --strict` CLEAN, `6/6` `ngcheck` `.oir`, `3/3` Lean 4 suites (`104/104`), and `OMEV01` zero-axiom receipt verified (`optional_unmet=0`).
   - Clean isolated-HOME macOS replay (`Darwin 25.6.0 arm64`, repo deleted, `env -i HOME=<isolated> PATH=/usr/bin:/bin`): `BUNDLE_SHA256SUMS.txt` `10/10 OK`, `9/9` Mach-O `dylibs=1`, `codesign --verify --deep --strict` PASS, `OMEGA_HALO_CHECK=1` PASS, `bogus-m3-cmd` refused `rc=2`.

---

## Verify It Yourself & Join Today

```bash
# 1. Run the fail-closed Verification Target Matrix (LICENSE, 33 binaries, 39/39 inspector, 104/104 Lean 4, OMEV01, 6/6 ngcheck)
./scripts/verify.sh --strict-all

# 2. Run all four local live encrypted E2E positive & negative control gates (M1 + M2 + M2.5 seam + M3 sovereign fabric)
./tests/gate_halo_e2e.sh
./tests/gate_halo_m2_e2e.sh
./tests/gate_halo_mandate_seam.sh
./tests/gate_halo_m3_e2e.sh

# 3. Verify immutable evidence checksums from repo root
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# 4. Join the live 6-seed Omega Halo network (zero account, zero SSH) & verify checksums first
curl -fsSLO https://interplane.io/halo/SHA256SUMS.txt
curl -fsSLO https://interplane.io/halo/seeds.omsd
curl -fsSLO https://interplane.io/halo/hot.pub
shasum -a 256 -c --ignore-missing SHA256SUMS.txt
./scripts/omega-halo-ctl join ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl route-rank ./seeds.omsd ./hot.pub 6 exit
./scripts/omega-halo-ctl status ./seeds.omsd ./hot.pub

# 5. Rebuild all 33 native static binaries from pure .om source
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

- **Extended 5/11 International GCP Seeds (`or`, `eu`, `jp`, `au`, `br`):** Only the 6 North American seeds (`ca`, `us-c`, `us-c2`, `us-e`, `us-s`, `us-v`) are currently live (`6/11`); the 5 extended regions are absent in GCP (`NOT_RUN`).
- **Post-Quantum Hybrid (`crypto_suite=2`) & Unlinkable Zero-Knowledge Leases:** Agile envelope tags are active and fail-closed in M3 (`(1, 1, 1)` for directories/enrolls/quorums and `(1, 1, 3)` for `OMST01` stripes); live post-quantum rotation (`ML-KEM-1024`/`ML-DSA-65`) and unlinkable zero-knowledge epoch credentials are Milestone 4 (`NOT_BUILT`, see [docs/ROADMAP.md](docs/ROADMAP.md)).
- **Layer-3 `utun`/TUN (UDP / ICMP), Native Windows `.exe`, & Mobile Apps:** Omega Halo runs zero-root TCP SOCKS5 plus remote DNS and blind-relay `OMWH01` wormholes on Linux `aarch64`, Linux `x86_64` (including Windows WSL 2), and macOS Apple Silicon; native UDP/ICMP TUN mode, native Windows `.exe`, and mobile clients are Milestone 5 (`NOT_BUILT`).
- **Formal side-channel audit:** Pure-OM-2 crypto passes RFC 7748/8032/8439 test vectors and live negative controls, and has not received a third-party constant-time side-channel audit.
- **GPU execution:** `NOT_RUN` (pure CPU/network protocol workload in M1-M3; live `om://spark.drake` Wormhole benchmark ran Pure-OM-2 `omega-llm-15.8m-om2` while GB10 35B models were `NOT_RUN` due to a live background reflex daemon; `XID_DELTA=0`).

## Links & License

- **Live Portal, Signed Directory & Release Kits:** [Omega Halo Portal](https://interplane.io/halo/), [Signed Seed Directory](https://interplane.io/halo/seeds.omsd), [Zero-PII Live Status JSON](https://interplane.io/halo/status.json), [Release Checksums](https://interplane.io/halo/SHA256SUMS.txt), [macOS Release Kit](https://interplane.io/halo/omega-halo-m3-macos-arm64.tar.gz), [Linux aarch64 Kit](https://interplane.io/halo/omega-halo-m3-linux-aarch64.tar.gz), [Linux x86_64 Kit](https://interplane.io/halo/omega-halo-m3-linux-x86_64.tar.gz), and [Benchmark JSON](https://interplane.io/halo/bench.json)
- **Architecture & Master Roadmap:** [OM_WAIST_V1.1 Specification](docs/WAIST_V1.md) and [M1 to M7 Master Roadmap](docs/ROADMAP.md)
- **Canonical Interplane Git:** [Interplane Bare Git Refs](https://interplane.io/drakestapleton/omega-halo.git/info/refs)
- **GitHub Mirror:** [drakestapleton/omega-halo](https://github.com/drakestapleton/omega-halo)
- **License:** **Apache-2.0 WITH LLVM-exception** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
