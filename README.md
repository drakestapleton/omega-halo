# `omega-halo` - Post-Quantum Multi-Seed VPN, K-of-N Sovereign Fabric, F_{p^2} ZK Privacy & Personal Inference Wormhole

> **Zero-Ask Pledge:** Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies, and zero trackers. Licensed under **Apache-2.0 WITH LLVM-exception**.

## What This Unlocks For You

Think of commercial VPNs and remote tunnels like renting a locked 500 MB delivery truck that demands root privileges on your machine, asks for your email, forces all your traffic through one company's choke point, and leaves you exposed whenever today's classical cryptography ages out. **Omega Halo** flips that model end to end in pure Seeded Omega (`OM-2`, zero C, zero `libc`, zero OpenSSL, zero Go, zero Rust, zero Docker, zero root daemons): mint your own Ed25519 droids inside a `192 B` `OMPR01` Personal Realm, join the live 6-seed **Omega Droid Network** with zero accounts and zero SSH, stripe private payloads across seeds with `K-of-N` GF(256) Reed-Solomon coding (`OMST01`), reach your home DGX Spark inference router through a blind-relay **Personal Wormhole (`OMWH01`)** with zero open firewall ports, and upgrade directly to **FIPS 203 `ML-KEM-1024 + X25519`**, **FIPS 204 `ML-DSA-65 + Ed25519`**, **`192 B` `OMDH01` SHA-256 -> SHA3-256 lineage bridges**, and **decentralized Goldilocks `F_{p^2}` ZK-STARK blind Turing credentials (`OMZK01`)** that prove non-slashed standing in `8.8 ms` on Apple Silicon with zero identity linkability.

- **Milestone 4 Algorithm-Agile Post-Quantum Crypto & Unlinkable `F_{p^2}` ZK-STARK Privacy (`SHIPPED`):**
  - **Hybrid Post-Quantum Key Exchange & Signatures (`omega-halo-pq`, `src/crypto/{sha3,mlkem1024,mldsa65}.om`):** Pure-OM-2 NIST FIPS 202 `SHA3-256`/`SHAKE128`/`SHAKE256`, NIST FIPS 203 `ML-KEM-1024 + X25519` (`k=4`, `ek=1568 B`, `ct=1568 B`, constant-time implicit rejection on tampered ciphertext: **`1.19 ms` encaps / `1.22 ms` decaps** on Apple Silicon, **`1.95 ms` / `2.04 ms`** on DGX Spark Grace ARMv9), and NIST FIPS 204 `ML-DSA-65 + Ed25519` (**`5.68 ms` sign / `1.85 ms` verify** on Apple Silicon, **`13.67 ms` / `3.20 ms`** on Spark).
  - **Zero-Downtime Dual-Hash Lineage Bridge (`OMDH01`, `192 B`, `OMDH01-HASHBRIDGE-V1`):** Cryptographically bridges `SHA-256` (`hash_alg=1`) history to `SHA3-256` (`hash_alg=2`), refusing 1-bit body/signature tamper (`rc=61`) and strictly blocking algorithm/suite downgrades (`rc=64`).
  - **Decentralized `F_{p^2}` ZK-STARK Blind Turing Epoch Credentials (`OMZK01`, `omega-halo-zk`):** Proves non-slashed (`fraud=0`) Turing membership (`turing_ub >= min_turing_ub`) under a public Merkle root with a one-time blinded epoch nullifier (`OMZK01-NULL-V1`) and **zero `droid_seed` or `droid_pub` bytes** anywhere in the `181,176 B` proof (`base_field_bits: 64` Goldilocks $p=2^{64}-2^{32}+1$, `challenge_field: F_{p^2}`, `extension_degree: 2`, `blowup_factor: 8`, `fri_queries: 68`, `pow_grinding_bits: 0`, **`conjectured_soundness_bits: 128`**, **`proven_johnson_bits: 102`**). Runs in **`8.8 ms` prove / `11.7 ms` verify** on Apple Silicon (`11 ms` / `16 ms` on DGX Spark), refusing double-spend nullifier replay (`rc=66`), slashed leaves (`rc=63`), 1-bit tamper or wrong root (`rc=61`), and weak prime-field `ext_deg=1` (`rc=64`).
- **Milestone 3 Sovereign Fabric & Personal Inference Wormhole (`SHIPPED`, `91f775e`):**
  - **Zero-SSH Personal Blind-Relay Wormhole (`OMWH01`, `omega-halo-wormhole`):** Live MacBook -> `us-c :19433` -> DGX Spark `127.0.0.1:18090` benchmark served real Pure-OM-2 inference at **`1.448 s` median (`22.10 tok/s`)** vs **`1.336 s`** for a LAN `ssh -L` tunnel (**`+112 ms`** blind-relay overhead across the public Internet, zero open home ports), while a foreign-root adversary was refused **`rc=61`** with `0 B` reaching Spark.
  - **Systematic `K-of-N` GF(256) Striping (`OMST01`), Confluent CRDT + `OMWQ01` Quorum, 1-Command `omega-halo-host`, Latency-Racing `omega-halo-router` (retiring `omega-auto-select.py`), & Zero-IP `om://` Naming.**
- **Constitutional Hierarchy, Global Magic Registry & Non-Escalation (`ADR 0047`, `open-humanity` `ed33f14`, `aien-architecture-mv` `593edc69`/`65069f70`/`cf033180`):** Operates as Layer 4 beneath Layer 1 `open-humanity`, Layer 2 `bazinga` (`495a3e5`), and Layer 3 mesh organs, with zero wire collisions across all 46 global registry rows (`OMHC01` exit metering receipts, `OMDH01`, `OMZK01`, `OMST01`, `OMWH01`, `OMWQ01`; zero `OMCR01` emitters remain). Express Lane, Contributor Reserve, and all GPU / `oh-infer` / `OMSW01` / `omega-loom` (`OMLOOM01` M6) compute stay strictly `quota = 0` until server-verified `OMRC01` `T > 0`. A valid Halo lease grants **zero** vault, account, signing, or payment authority; `omega-mandate` and Astra 6.3 remain strictly isolated.
- **Self-Contained macOS `Omega Halo.app` (`11/11` Mach-O, Zero Signing Fees):** `scripts/package-macos-app.sh` bundles `omega-halo-menubar-macos` (including 1-click **Verify PQ Hybrid & ZK Suite**, Auto-Route Fastest Seeds, and Spark Inference Wormhole), `omega-halo-ctl`, `halo.waist.tsv`, and all 10 macOS companion binaries inside `Contents/Resources/` with `BUNDLE_SHA256SUMS.txt` (`12/12 OK`), `<= 1` dylib (`/usr/lib/libSystem.B.dylib`), and ad-hoc `codesign --verify --deep --strict`.

---

## Live Benchmarks: Post-Quantum Crypto, F_{p^2} ZK-STARK, Wormhole & Free VPNs

### 1. Live Pure-OM-2 Post-Quantum Hybrid & `F_{p^2}` ZK-STARK Timings (2026-12-13)

Measured directly on real hardware with zero C, zero `libc`, and zero OpenSSL ([docs/evidence/live_m4_pq_zk_receipt.txt](docs/evidence/live_m4_pq_zk_receipt.txt)):

| Pure-OM-2 Primitive / Operation | Wire Size / Parameters | Apple Silicon (`Darwin 25.6.0 arm64`) | DGX Spark (`Grace ARMv9 aarch64`) | Negative Controls |
|---|---|---:|---:|---|
| **Hybrid `ML-KEM-1024 + X25519` Encaps** | FIPS 203 `k=4`, `ek=1568 B`, `ct=1568 B` | **`1.186 ms`** (`1,186 us`) | **`1.953 ms`** (`1,953 us`) | Constant-time implicit CT rejection |
| **Hybrid `ML-KEM-1024 + X25519` Decaps** | `ss=32 B` (`OMPQ02-KEM-V1` SHA3-256) | **`1.222 ms`** (`1,222 us`) | **`2.038 ms`** (`2,038 us`) | 1-bit CT tamper -> distinct rejected secret |
| **Hybrid `ML-DSA-65 + Ed25519` Sign** | FIPS 204 `q=8380417`, `k=6, l=5`, `sig=3309 B` | **`5.683 ms`** (`5,683 us`) | **`13.671 ms`** (`13,671 us`) | Deterministic rejection sampling |
| **Hybrid `ML-DSA-65 + Ed25519` Verify** | `pk=1952 B` + `32 B` Ed25519 | **`1.853 ms`** (`1,853 us`) | **`3.196 ms`** (`3,196 us`) | 1-bit tamper refused `rc=61` |
| **`OMZK01` `F_{p^2}` ZK-STARK Prove** | `181,176 B`, `ext_deg=2`, `blowup=8`, `queries=68` (`128c / 102p`) | **`8.8 ms`** | **`11 ms`** | Zero seed bytes in proof/stdout; slashed `rc=63` |
| **`OMZK01` `F_{p^2}` ZK-STARK Verify** | Goldilocks `base_field_bits=64`, `challenge_field=F_{p^2}` | **`11.7 ms`** | **`16 ms`** | Replay `rc=66`, tamper/root `rc=61`, weak `rc=64` |

### 2. Flagship Live Zero-SSH Personal Inference Wormhole (`om://spark.drake`)

Measured live on 2026-12-13 from Apple Silicon macOS (`omega-halo-wormhole-macos`) to DGX Spark (`127.0.0.1:18090`, loopback-only) serving Pure-OM-2 `omega-llm-15.8m-om2` (`32` completion tokens, `3` trials per path; [docs/evidence/live_m3_sovereign_receipt.txt](docs/evidence/live_m3_sovereign_receipt.txt)):

| Transport Path | Open Spark Ports | SSH Keys Needed | Median Total (32 tok) | Throughput | Status |
|---|---|---|---:|---:|---|
| **OMWH01 Global Blind Relay (`Mac -> us-c :19433 -> Spark`)** | **0 (loopback only)** | **0 (zero SSH)** | **`1.448 s`** (`+112 ms` vs SSH) | **`22.10 tok/s`** | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **Foreign-Root Adversary (`mallory -> us-c :19433 -> Spark`)** | 0 | 0 | **Refused `rc=61`** (`0 B` to target) | `0 tok/s` | `NEG_CTRL_PASS` |
| **Traditional LAN `ssh -L` Tunnel (`Mac -> Spark LAN`)** | SSH `:22` | Yes | `1.336 s` | `23.95 tok/s` | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **DGX Spark Localhost Direct (`127.0.0.1:18090`)** | Loopback | None | `1.146 s` | `27.92 tok/s` | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **GB10 GPU `qwen4-35b-a3b-om2` / `nvfp4` over Wormhole** | 0 | 0 | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` (GB10 held by live reflex daemon; untouched) |

### 3. Side-by-Side Comparison: Omega Halo vs. Popular Free VPNs

Measured directly on Apple Silicon macOS (`Darwin 25.6.0 arm64`) on 2026-12-12 ([docs/evidence/halo_free_vpn_bench.txt](docs/evidence/halo_free_vpn_bench.txt), [docs/evidence/halo_free_vpn_bench.json](docs/evidence/halo_free_vpn_bench.json)). Free VPNs requiring privileged root daemon installs or email/CAPTCHA logins are labeled `NOT_RUN`.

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

## Dual Formal Proofs, Binary Mutant Extinction & Live Verification

Every isolation, admission, metering, striping, CRDT convergence, wormhole, PQ anti-downgrade, and `F_{p^2}` ZK-STARK soundness invariant is verified across five independent layers:

1. **Pure-OM-2 `omega-evidentia` `OMEV01` Zero-Axiom Deductive Proofs (`47/47` No-Lean + Dual-Check):**
   - **M3 (`24/24`):** [proofs/halo_m3.espec](proofs/halo_m3.espec) & [artifacts/evidentia_m3_receipt.txt](artifacts/evidentia_m3_receipt.txt) (`used_axioms=NONE`).
   - **M4 (`23/23`):** [proofs/halo_m4.espec](proofs/halo_m4.espec) & [artifacts/evidentia_m4_receipt.txt](artifacts/evidentia_m4_receipt.txt) (`omev01_sha256=136d0adea66840551f633618ec324ced0df36ca1a44b5d7fecc5d8b515850ce1`, `used_axioms=NONE`).
   - Both pass under strict No-Lean environment (`env -i PATH=/usr/bin:/bin`, `EVIDENTIA_VERIFIED_ONLY`) AND Dual-Check with Lean 4.36.0 (`DUAL_VERIFIED`); `--neg-flip-ge-gt` mutation refused **`rc=81`** in both modes.
2. **Lean 4.36.0 Formal Proofs (`130/130` cumulative declarations across M1 + M2 + M2.5 + M3 + M4):**
   - **M1 + M2.5 ([proofs/HaloPolicyLaw.lean](proofs/HaloPolicyLaw.lean)):** `29/29` (`20` core + `9` negative controls), [artifacts/lean4_axioms.txt](artifacts/lean4_axioms.txt).
   - **M2 + M2.5 ([proofs/HaloEnrollmentLaw.lean](proofs/HaloEnrollmentLaw.lean)):** `43/43` (`34` core + `9` negative controls), [artifacts/lean4_m2_axioms.txt](artifacts/lean4_m2_axioms.txt).
   - **M3 ([proofs/HaloSovereignM3Law.lean](proofs/HaloSovereignM3Law.lean)):** `32/32` (`26` core + `6` negative controls), [artifacts/lean4_m3_axioms.txt](artifacts/lean4_m3_axioms.txt).
   - **M4 ([proofs/HaloCryptoM4Law.lean](proofs/HaloCryptoM4Law.lean)):** Bound to `artifacts/halo_crypto_policy.oir` (`44e8207b...`). **`26/26` declarations (`20` core + `6` broken-model negative controls: `neg_ctrl_pq_downgrade`, `neg_ctrl_prime_field_stark`, `neg_ctrl_double_spend_nullifier`, `neg_ctrl_slashed_blind_pass`, `neg_ctrl_unsigned_hash_bridge`, `neg_ctrl_weak_queries`)**, [artifacts/lean4_m4_axioms.txt](artifacts/lean4_m4_axioms.txt).
   - Across all 4 Lean suites: `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]`, `broken_model_controls` (`30/30` refuted).
3. **Native AArch64 Binary `OSC1IR` Mutant Colliders (`500/512` killed, `100.0%` non-equivalent killed):**
   - **M1 ([artifacts/mutants_killed.tsv](artifacts/mutants_killed.tsv)):** `142/148` (`95.9%`, `6` equiv clamp survivors).
   - **M2 ([artifacts/mutants_m2_killed.tsv](artifacts/mutants_m2_killed.tsv)):** `156/160` (`97.5%`, `4` equiv clamp survivors).
   - **M3 ([artifacts/mutants_m3_killed.tsv](artifacts/mutants_m3_killed.tsv)):** `102/104` (`98.1%`, `2` equiv clamp survivors).
   - **M4 ([artifacts/mutants_m4_killed.tsv](artifacts/mutants_m4_killed.tsv)):** **`100/100` (`100.0%`, `0` survivors)**.
4. **Live 6-Seed Global Fleet (`6/11` Live Owned GCP VMs, `5/11` Extended Regions Absent `NOT_RUN`):**
   - `6/6` live seeds (`ca`, `us-c`, `us-c2`, `us-e`, `us-s`, `us-v`) run `:19433` wormhole relay, `OMHC01` exit (`:19430`), `omega-droid` (`:19431`), and `omega-halo-syncd`, with `omega-halo-enroll` (`:19432`) strictly isolated on `us-c` ONLY (`5/6 CLOSED`) and `COLD_GUARDIAN` strictly offline. `5/11` extended regions (`or`, `eu`, `jp`, `au`, `br`) are verified absent in GCP (`NOT_RUN`).
5. **Fail-Closed Verification Matrix & Clean Isolated-HOME macOS Replay:**
   - `./scripts/verify.sh --strict-all`: `39/39` binaries (`14` `a64linux` native + `14` `x86linux` `qemu-x86_64` + `11` `macos` Mach-O), `46/46` `.om` files `omega-inspector --strict` CLEAN, `8/8` `ngcheck` `.oir`, `4/4` Lean 4 suites (`130/130`), `2/2` `OMEV01` receipts (`47/47`), `optional_unmet=0`.
   - Clean isolated-HOME macOS replay (`Darwin 25.6.0 arm64`, repo deleted, `env -i HOME=<isolated> PATH=/usr/bin:/bin`): `BUNDLE_SHA256SUMS.txt` `12/12 OK`, `11/11` Mach-O `<= 1` dylib, `codesign --verify --deep --strict` PASS, `OMEGA_HALO_CHECK=1` PASS, `omega-halo-ctl pq-check` PASS, `bogus-m4-cmd` refused `rc=2`.

---

## Verify It Yourself & Join Today

```bash
# 1. Run the fail-closed Verification Target Matrix (LICENSE, 39 binaries, 46/46 inspector, 130/130 Lean 4, 47/47 OMEV01, 8/8 ngcheck)
./scripts/verify.sh --strict-all

# 2. Run all five local live encrypted E2E positive & negative control gates (M1 + M2 + M2.5 seam + M3 + M4 PQ/ZK)
./tests/gate_halo_e2e.sh
./tests/gate_halo_m2_e2e.sh
./tests/gate_halo_mandate_seam.sh
./tests/gate_halo_m3_e2e.sh
./tests/gate_halo_m4_e2e.sh

# 3. Verify immutable evidence checksums from repo root (33/33 OK)
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# 4. Run live PQ Hybrid benchmark & F_{p^2} ZK-STARK blind credential check
./scripts/omega-halo-ctl pq-check
./scripts/omega-halo-ctl pq-bench

# 5. Join the live 6-seed Omega Halo network (zero account, zero SSH) & verify checksums first
curl -fsSLO https://interplane.io/halo/SHA256SUMS.txt
curl -fsSLO https://interplane.io/halo/seeds.omsd
curl -fsSLO https://interplane.io/halo/hot.pub
shasum -a 256 -c --ignore-missing SHA256SUMS.txt
./scripts/omega-halo-ctl join ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl route-rank ./seeds.omsd ./hot.pub 6 exit
./scripts/omega-halo-ctl status ./seeds.omsd ./hot.pub

# 6. Rebuild all 39 native static binaries from pure .om source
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
- **Layer-3 `utun`/TUN (UDP / ICMP), Direct P2P NAT Hole-Punching, Native Windows `.exe`, & Mobile Apps:** Omega Halo runs zero-root TCP SOCKS5 plus remote DNS, `K-of-N` striping, blind-relay `OMWH01` wormholes, and M4 PQ/ZK primitives on Linux `aarch64`, Linux `x86_64` (including Windows WSL 2), and macOS Apple Silicon; native UDP/ICMP TUN mode, P2P hole-punching, native Windows `.exe`, and mobile clients are Milestone 5 (`NOT_BUILT`, see [docs/ROADMAP.md](docs/ROADMAP.md)).
- **Physical EM/power side-channel lab audit:** Pure-OM-2 crypto passes static `omega-inspector --strict` constant-time branchless secret arithmetic checks (`46/46` `.om` files CLEAN), FIPS 202/203/204 + RFC 7748/8032/8439 test vectors, and live negative controls; an independent physical EM/power lab side-channel audit has not been performed (`NOT_RUN`).
- **GPU execution:** `verdict: NOT_RUN` (`XID_DELTA=0`; pure CPU/cryptographic/network protocol workload in M1-M4; live M3 `om://spark.drake` Wormhole benchmark ran Pure-OM-2 `omega-llm-15.8m-om2` while GB10 35B models were `NOT_RUN` due to a live background reflex daemon).

## Links & License

- **Live Portal, Signed Directory & Release Kits:** [Omega Halo Portal](https://interplane.io/halo/), [Signed Seed Directory](https://interplane.io/halo/seeds.omsd), [Zero-PII Live Status JSON](https://interplane.io/halo/status.json), [Release Checksums](https://interplane.io/halo/SHA256SUMS.txt), [macOS Release Kit](https://interplane.io/halo/omega-halo-m4-macos-arm64.tar.gz), [Linux aarch64 Kit](https://interplane.io/halo/omega-halo-m4-linux-aarch64.tar.gz), [Linux x86_64 Kit](https://interplane.io/halo/omega-halo-m4-linux-x86_64.tar.gz), and [Benchmark JSON](https://interplane.io/halo/bench.json)
- **Architecture & Master Roadmap:** [OM_WAIST_V1.1 Specification](docs/WAIST_V1.md) and [M1 to M7 Master Roadmap](docs/ROADMAP.md)
- **Canonical Interplane Git:** [Interplane Bare Git Refs](https://interplane.io/drakestapleton/omega-halo.git/info/refs)
- **GitHub Mirror:** [drakestapleton/omega-halo](https://github.com/drakestapleton/omega-halo)
- **License:** **Apache-2.0 WITH LLVM-exception** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
