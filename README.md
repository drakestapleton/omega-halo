# `omega-halo` - Post-Quantum Multi-Seed VPN, Portable OSC1IR Carriers, Direct P2P, F_{p^2} ZK Privacy & Personal Inference Wormhole

> **Zero-Ask Pledge:** Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies, and zero trackers. Licensed under **Apache-2.0 WITH LLVM-exception**.

## What This Unlocks For You

Think of commercial VPNs and remote tunnels like renting a locked 500 MB delivery truck that demands root privileges on your machine, asks for your email, locks you to one OS or one vendor's app store fees, forces all your traffic through one company's choke point, and leaves you exposed whenever today's classical cryptography ages out. **Omega Halo** flips that model end to end in pure Seeded Omega (`OM-2`, zero C, zero `libc`, zero OpenSSL, zero Go, zero Rust, zero Docker, zero root daemons, `$0` Apple/Microsoft/Google signing fees): mint your own Ed25519 droids inside a `192 B` `OMPR01` Personal Realm, join the live 6-seed **Omega Droid Network** with zero accounts and zero SSH, stripe private payloads across seeds with `K-of-N` GF(256) Reed-Solomon coding (`OMST01`), reach your home DGX Spark inference router through a blind-relay **Personal Wormhole (`OMWH01`)** with zero open firewall ports, prove non-slashed standing unlinkably with **FIPS 203 `ML-KEM-1024` + FIPS 204 `ML-DSA-65` + Goldilocks `F_{p^2}` ZK-STARKs (`OMZK01`)**, and carry content-addressed **portable `OSC1IR` capsules (`OMIR01`)** across **zero-root symmetric 5-tuple Layer-3 encrypted UDP tunnels (`OML301`)**, **Direct P2P NAT/firewall hole-punching with instant `K-of-N` fallback (`OMP2P1`)**, **L2 Raw Ethernet (`0x88B5`)**, and **`$0`-fee cross-substrate targets** (Linux, macOS, Windows PE32+, Android sideload, Aienux EFI, and iOS LAN gateway).

- **Milestone 5 Substrate-Independent Execution & Universal Carriers (`SHIPPED`):**
  - **Portable `OSC1IR` Capsule & 3-ISA Deterministic Local Cache (`OMIR01`, `omega-halo-ircache`):** Packs canonical `OSC1IR` (`112 B` signed header + IR bytes) with deterministic `SHA256("OMIR01-ISA-V1" || ir_sha256 || isa_name)` cache keys verified bit-exact across DGX Spark `a64linux`, `qemu-x86_64`, and native Apple Silicon `a64macos`, refusing 1-bit IR/signature tamper (`rc=61`) and bad agile tags (`rc=64`).
  - **Dual-Mode Zero-Root Layer-3 Encrypted UDP/TUN Carrier (`OML301`, `omega-halo-l3`):** ChaCha20-Poly1305 AEAD framing with symmetric 5-tuple NAT/firewall traversal (`SO_REUSEADDR` + `SO_REUSEPORT` reply binding), strict SSRF (`127/8`, `10/8`, `172.16/12`, `192.168/16`, `169.254.169.254`, `rc=61`), SMTP (`25/465/587`, `rc=61`), and MTU (`> 1420`, `rc=64`) enforcement, and graceful unprivileged `/dev/net/tun` & macOS `utun` refusal (`rc=77`, automatic zero-root UDP fallback). Live DGX Spark (active UFW firewall, zero rules opened) <-> Apple Silicon MacBook LAN encrypted UDP tunnel delivered **`20/20` packets at `4.21 ms` avg (`3.05 ms` min)** - **`6.2x` faster** than the fastest `26 ms` global WAN seed.
  - **Mutual-`OMPR01` Direct P2P UDP Hole-Punching, Automatic `K-of-N` Fallback & L2 Raw Ethernet `0x88B5` (`OMP2P1`, `omega-halo-p2p`):** Live symmetric 5-tuple Spark (active UFW) <-> MacBook LAN race against live `26 ms` global Halo seed (`us-c2`) selects `ROUTE_MODE=DIRECT_P2P` when direct is faster (`20.88 ms` best full mutual-Ed25519 handshake), automatically switches to `ROUTE_MODE=K_OF_N_FALLBACK` (`rc=0`) on blocked or slower paths, refuses foreign-root Mallory **`rc=61`** on both endpoints over real LAN, and includes a verified L2 Raw Ethernet EtherType `0x88B5` frame codec (`tamper rc=61`, `wrong EtherType rc=64`).
  - **`$0`-Signing-Fee Cross-Substrate Emitters (`omega-halo-targets` & `ios-gateway-info`):** Emits a `file(1)`-verified `1,024 B` Windows `x86_64` `PE32+ executable` (bit-exact across `a64linux` & `qemu-x86_64`), Android `$0`-fee sideload `VpnService` + `libhalo_core_abi.tsv` bundle, read-only Aienux `SPARK.EFI` / Pi 5 `carrier_id=6` manifest (`nvram_writes=0`), and `$0`-fee iOS LAN/Pi 5 Wi-Fi proxy setup, while refusing any nonzero signing fee (`rc=64`).
- **Milestone 4 Algorithm-Agile Post-Quantum Crypto & Unlinkable `F_{p^2}` ZK-STARK Privacy (`SHIPPED`, `4ab9eb4`):**
  - Pure-OM-2 NIST FIPS 202 `SHA3-256`/`SHAKE128`/`SHAKE256`, NIST FIPS 203 `ML-KEM-1024 + X25519` (`1.19 ms` encaps / `1.22 ms` decaps on Apple Silicon), NIST FIPS 204 `ML-DSA-65 + Ed25519` (`5.68 ms` sign / `1.85 ms` verify), `192 B` `OMDH01` SHA-256 -> SHA3-256 bridge (`downgrade rc=64`), and decentralized Goldilocks `F_{p^2}` ZK-STARK blind Turing credentials (`OMZK01`, `181,176 B`, `base_field_bits: 64`, `challenge_field: F_{p^2}`, `extension_degree: 2`, `blowup_factor: 8`, `fri_queries: 68`, `pow_grinding_bits: 0`, `conjectured_soundness_bits: 128`, `proven_johnson_bits: 102`, `8.8 ms` prove / `11.7 ms` verify on Apple Silicon, replay `rc=66`, zero seed leak).
- **Milestone 3 Sovereign Fabric & Personal Inference Wormhole (`SHIPPED`, `91f775e`):**
  - Live MacBook -> `us-c :19433` -> DGX Spark `:18090` `OMWH01` blind-relay Wormhole (`1.448 s` median, `22.10 tok/s`, `+112 ms` vs LAN SSH, foreign-root `rc=61`), Systematic `K-of-N` GF(256) `OMST01`, Confluent CRDT + `256 B` `OMWQ01` Quorum, 1-Command `omega-halo-host`, Latency-Racing `omega-halo-router`, and Zero-IP `om://` Naming.
- **Constitutional Hierarchy, Global Magic Registry & Non-Escalation (`ADR 0047`, `open-humanity` `ed33f14`, `aien-architecture-mv` `593edc69`/`65069f70`/`cf033180`/`3574e073`):** Operates as Layer 4 beneath Layer 1 `open-humanity`, Layer 2 `bazinga` (`495a3e5`), and Layer 3 mesh organs, with zero wire collisions across all 49 global registry rows (`OMIR01`, `OML301`, `OMP2P1`, `OMDH01`, `OMZK01`, `OMST01`, `OMWH01`, `OMWQ01`, `OMHC01`; zero `OMCR01` emitters remain). Express Lane, Contributor Reserve, and all GPU / `oh-infer` / `OMSW01` / `omega-loom` compute stay strictly `quota = 0` until server-verified `OMRC01` `T > 0`. A valid Halo lease grants **zero** vault, account, signing, or payment authority; `omega-mandate` and Astra 6.3 remain strictly isolated.
- **Self-Contained macOS `Omega Halo.app` (`14/14` Mach-O, `$0` Signing Fees):** `scripts/package-macos-app.sh` bundles `omega-halo-menubar-macos` (including 1-click **P2P / L3 Carrier Self-Check**, **Verify PQ Hybrid & ZK Suite**, Auto-Route Fastest Seeds, and Spark Inference Wormhole), `omega-halo-ctl`, `halo.waist.tsv`, and all 13 macOS companion binaries inside `Contents/Resources/` with `BUNDLE_SHA256SUMS.txt` (`15/15 OK`), `<= 1` dylib (`/usr/lib/libSystem.B.dylib`), and ad-hoc `codesign --verify --deep --strict`.

---

## Live Benchmarks: Universal Carriers, Post-Quantum Crypto, Wormhole & Free VPNs

### 1. Live Cross-Machine Spark <-> MacBook M5 Universal Carriers (2026-12-13)

Measured live between DGX Spark (`Grace ARMv9 aarch64`, active UFW firewall with zero ports opened) and Apple Silicon MacBook (`Darwin 25.6.0 arm64`) over home Wi-Fi/LAN using symmetric 5-tuple UDP ([docs/evidence/live_m5_carriers_receipt.txt](docs/evidence/live_m5_carriers_receipt.txt)):

| Carrier / Path | Wire Protocol & Scope | Measured Live Latency / Delivery | Negative Controls & Status |
|---|---|---|---|
| **Live Spark <-> MacBook LAN `OML301` Encrypted UDP** | ChaCha20-Poly1305 AEAD, symmetric 5-tuple through active UFW | **`4.21 ms` avg** (`3.05 ms` min, `8.29 ms` max; `20/20`, `0%` loss) | SSRF/SMTP/tamper `rc=61`, MTU `>1420` `rc=64`, unpriv TUN/`utun` `rc=77` (`VERIFIED_LIVE`, `6.2x` faster than WAN) |
| **Live Spark <-> MacBook LAN `OMP2P1` Direct P2P Race** | `384 B` mutual-`OMPR01` + Ed25519 probe vs live `26 ms` `us-c2` WAN seed | **`20.88 ms` best / `26.99 ms` median** (`3/5` `DIRECT_P2P`, `2/5` `K_OF_N_FALLBACK` on Wi-Fi jitter) | Blocked-direct -> `K_OF_N_FALLBACK` (`rc=0`); slower-direct (`relay=1ms`) -> `K_OF_N_FALLBACK`; foreign-root Mallory `rc=61` both sides (`VERIFIED_LIVE`) |
| **Live Global 6-Seed WAN Baseline (`omega-halo-router`)** | `OMSD01` verified directory across 6 live NA GCP seeds | **`26 ms`** fastest (`us-c2`; `us-c=27 ms`, `us-s=28 ms`, `us-v=29 ms`, `ca=30-35 ms`, `us-e=36-41 ms`) | `6/6` healthy (`VERIFIED_LIVE`) |
| **Portable `OSC1IR` `OMIR01` 3-ISA Cache Key** | `artifacts/halo_policy_core.oir` (`6,139 B` capsule) | **Bit-exact 3-ISA match** (`a64linux`, `qemu-x86_64`, Apple Silicon `a64macos`) | 1-bit IR/sig tamper `rc=61`, bad agile `rc=64` (`VERIFIED_LIVE`) |
| **Cross-Substrate `$0`-Fee Targets (`omega-halo-targets`)** | Windows `PE32+` (`1,024 B`), Android `VpnService`, Aienux `carrier_id=6` | `file(1)` verified `PE32+ executable x86-64` (bit-exact `a64linux`/`qemu-x86_64`), `nvram_writes=0` | Paid signing fee refused `rc=64`; physical Windows PC / Android phone / UEFI boot `NOT_RUN` |

### 2. Live Pure-OM-2 Post-Quantum Hybrid & `F_{p^2}` ZK-STARK Timings (2026-12-13)

Measured directly on real hardware with zero C, zero `libc`, and zero OpenSSL ([docs/evidence/live_m4_pq_zk_receipt.txt](docs/evidence/live_m4_pq_zk_receipt.txt)):

| Pure-OM-2 Primitive / Operation | Wire Size / Parameters | Apple Silicon (`Darwin 25.6.0 arm64`) | DGX Spark (`Grace ARMv9 aarch64`) | Negative Controls |
|---|---|---:|---:|---|
| **Hybrid `ML-KEM-1024 + X25519` Encaps** | FIPS 203 `k=4`, `ek=1568 B`, `ct=1568 B` | **`1.186 ms`** (`1,186 us`) | **`1.953 ms`** (`1,953 us`) | Constant-time implicit CT rejection |
| **Hybrid `ML-KEM-1024 + X25519` Decaps** | `ss=32 B` (`OMPQ02-KEM-V1` SHA3-256) | **`1.222 ms`** (`1,222 us`) | **`2.038 ms`** (`2,038 us`) | 1-bit CT tamper -> distinct rejected secret |
| **Hybrid `ML-DSA-65 + Ed25519` Sign** | FIPS 204 `q=8380417`, `k=6, l=5`, `sig=3309 B` | **`5.683 ms`** (`5,683 us`) | **`13.671 ms`** (`13,671 us`) | Deterministic rejection sampling |
| **Hybrid `ML-DSA-65 + Ed25519` Verify** | `pk=1952 B` + `32 B` Ed25519 | **`1.853 ms`** (`1,853 us`) | **`3.196 ms`** (`3,196 us`) | 1-bit tamper refused `rc=61` |
| **`OMZK01` `F_{p^2}` ZK-STARK Prove** | `181,176 B`, `ext_deg=2`, `blowup=8`, `queries=68` (`128c / 102p`) | **`8.8 ms`** | **`11 ms`** | Zero seed bytes in proof/stdout; slashed `rc=63` |
| **`OMZK01` `F_{p^2}` ZK-STARK Verify** | Goldilocks `base_field_bits=64`, `challenge_field=F_{p^2}` | **`11.7 ms`** | **`16 ms`** | Replay `rc=66`, tamper/root `rc=61`, weak `rc=64` |

### 3. Flagship Live Zero-SSH Personal Inference Wormhole (`om://spark.drake`)

Measured live on 2026-12-13 from Apple Silicon macOS (`omega-halo-wormhole-macos`) to DGX Spark (`127.0.0.1:18090`, loopback-only) serving Pure-OM-2 `omega-llm-15.8m-om2` (`32` completion tokens, `3` trials per path; [docs/evidence/live_m3_sovereign_receipt.txt](docs/evidence/live_m3_sovereign_receipt.txt)):

| Transport Path | Open Spark Ports | SSH Keys Needed | Median Total (32 tok) | Throughput | Status |
|---|---|---|---:|---:|---|
| **OMWH01 Global Blind Relay (`Mac -> us-c :19433 -> Spark`)** | **0 (loopback only)** | **0 (zero SSH)** | **`1.448 s`** (`+112 ms` vs SSH) | **`22.10 tok/s`** | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **Foreign-Root Adversary (`mallory -> us-c :19433 -> Spark`)** | 0 | 0 | **Refused `rc=61`** (`0 B` to target) | `0 tok/s` | `NEG_CTRL_PASS` |
| **Traditional LAN `ssh -L` Tunnel (`Mac -> Spark LAN`)** | SSH `:22` | Yes | `1.336 s` | `23.95 tok/s` | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **DGX Spark Localhost Direct (`127.0.0.1:18090`)** | Loopback | None | `1.146 s` | `27.92 tok/s` | `VERIFIED_LIVE` (`3/3 HTTP 200`) |
| **GB10 GPU `qwen4-35b-a3b-om2` / `nvfp4` over Wormhole** | 0 | 0 | `NOT_RUN` | `NOT_RUN` | `NOT_RUN` (GB10 held by live reflex daemon; untouched) |

### 4. Side-by-Side Comparison: Omega Halo vs. Popular Free VPNs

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

Every isolation, admission, metering, striping, CRDT convergence, wormhole, PQ anti-downgrade, `F_{p^2}` ZK-STARK soundness, portable IR cache, L3 SSRF/SMTP, P2P fallback, and `$0`-signing-fee invariant is verified across five independent layers:

1. **Pure-OM-2 `omega-evidentia` `OMEV01` Zero-Axiom Deductive Proofs (`72/72` No-Lean + Dual-Check):**
   - **M3 (`24/24`):** [proofs/halo_m3.espec](proofs/halo_m3.espec) & [artifacts/evidentia_m3_receipt.txt](artifacts/evidentia_m3_receipt.txt) (`used_axioms=NONE`).
   - **M4 (`23/23`):** [proofs/halo_m4.espec](proofs/halo_m4.espec) & [artifacts/evidentia_m4_receipt.txt](artifacts/evidentia_m4_receipt.txt) (`used_axioms=NONE`).
   - **M5 (`25/25`):** [proofs/halo_m5.espec](proofs/halo_m5.espec) & [artifacts/evidentia_m5_receipt.txt](artifacts/evidentia_m5_receipt.txt) (`omev01_sha256=74378fde64c5aceee796825a7491cdc9f0bb26567718816a99c04ee60ff75f65`, `used_axioms=NONE`).
   - All three pass under strict No-Lean environment (`env -i PATH=/usr/bin:/bin`, `EVIDENTIA_VERIFIED_ONLY`) AND Dual-Check with Lean 4.36.0 (`DUAL_VERIFIED`); `--neg-flip-ge-gt` mutation refused **`rc=81`** in both modes.
2. **Lean 4.36.0 Formal Proofs (`151/151` cumulative declarations across M1 + M2 + M2.5 + M3 + M4 + M5):**
   - **M1 + M2.5 ([proofs/HaloPolicyLaw.lean](proofs/HaloPolicyLaw.lean)):** `29/29` (`20` core + `9` negative controls), [artifacts/lean4_axioms.txt](artifacts/lean4_axioms.txt).
   - **M2 + M2.5 ([proofs/HaloEnrollmentLaw.lean](proofs/HaloEnrollmentLaw.lean)):** `43/43` (`34` core + `9` negative controls), [artifacts/lean4_m2_axioms.txt](artifacts/lean4_m2_axioms.txt).
   - **M3 ([proofs/HaloSovereignM3Law.lean](proofs/HaloSovereignM3Law.lean)):** `32/32` (`26` core + `6` negative controls), [artifacts/lean4_m3_axioms.txt](artifacts/lean4_m3_axioms.txt).
   - **M4 ([proofs/HaloCryptoM4Law.lean](proofs/HaloCryptoM4Law.lean)):** `26/26` (`20` core + `6` negative controls), [artifacts/lean4_m4_axioms.txt](artifacts/lean4_m4_axioms.txt).
   - **M5 ([proofs/HaloCarrierM5Law.lean](proofs/HaloCarrierM5Law.lean)):** Bound to `artifacts/halo_carrier_policy.oir` (`3812880d...`). **`21/21` declarations (`15` core + `6` broken-model negative controls: `neg_ctrl_unverified_ir_exec`, `neg_ctrl_l3_ssrf_leak`, `neg_ctrl_l3_smtp_leak`, `neg_ctrl_p2p_foreign_root`, `neg_ctrl_p2p_no_fallback`, `neg_ctrl_paid_signing_fee`)**, [artifacts/lean4_m5_axioms.txt](artifacts/lean4_m5_axioms.txt).
   - Across all 5 Lean suites: `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]`, `broken_model_controls` (`36/36` refuted).
3. **Native AArch64 Binary `OSC1IR` Mutant Colliders (`567/579` killed, `100.0%` non-equivalent killed):**
   - **M1 ([artifacts/mutants_killed.tsv](artifacts/mutants_killed.tsv)):** `142/148` (`95.9%`, `6` equiv clamp survivors).
   - **M2 ([artifacts/mutants_m2_killed.tsv](artifacts/mutants_m2_killed.tsv)):** `156/160` (`97.5%`, `4` equiv clamp survivors).
   - **M3 ([artifacts/mutants_m3_killed.tsv](artifacts/mutants_m3_killed.tsv)):** `102/104` (`98.1%`, `2` equiv clamp survivors).
   - **M4 ([artifacts/mutants_m4_killed.tsv](artifacts/mutants_m4_killed.tsv)):** `100/100` (`100.0%`, `0` survivors).
   - **M5 ([artifacts/mutants_m5_killed.tsv](artifacts/mutants_m5_killed.tsv)):** **`67/67` (`100.0%`, `0` survivors)**.
4. **Live 6-Seed Global Fleet (`6/11` Live Owned GCP VMs, `5/11` Extended Regions Absent `NOT_RUN`):**
   - `6/6` live seeds (`ca`, `us-c`, `us-c2`, `us-e`, `us-s`, `us-v`) run `:19433` wormhole relay, `OMHC01` exit (`:19430`), `omega-droid` (`:19431`), and `omega-halo-syncd`, with `omega-halo-enroll` (`:19432`) strictly isolated on `us-c` ONLY (`5/6 CLOSED`) and `COLD_GUARDIAN` strictly offline. `5/11` extended regions (`or`, `eu`, `jp`, `au`, `br`) are verified absent in GCP (`NOT_RUN`).
5. **Fail-Closed Verification Matrix & Clean Isolated-HOME macOS Replay:**
   - `./scripts/verify.sh --strict-all`: `50/50` binaries (`18` `a64linux` native + `18` `x86linux` `qemu-x86_64` + `14` `macos` Mach-O), `52/52` `.om` files `omega-inspector --strict` CLEAN, `10/10` `ngcheck` `.oir`, `5/5` Lean 4 suites (`151/151`), `3/3` `OMEV01` receipts (`72/72`), `optional_unmet=0`.
   - Clean isolated-HOME macOS replay (`Darwin 25.6.0 arm64`, repo deleted, `env -i HOME=<isolated> PATH=/usr/bin:/bin`): `BUNDLE_SHA256SUMS.txt` `15/15 OK`, `14/14` Mach-O `<= 1` dylib, `codesign --verify --deep --strict` PASS, `OMEGA_HALO_CHECK=1` PASS, `omega-halo-ctl carrier-check` & `pq-check` PASS, `bogus-m5-mac-cmd` refused `rc=2`.

---

## Verify It Yourself & Join Today

```bash
# 1. Run the fail-closed Verification Target Matrix (LICENSE, 50 binaries, 52/52 inspector, 151/151 Lean 4, 72/72 OMEV01, 10/10 ngcheck)
./scripts/verify.sh --strict-all

# 2. Run all six local live encrypted E2E positive & negative control gates (M1 + M2 + M2.5 seam + M3 + M4 PQ/ZK + M5 Carriers)
./tests/gate_halo_e2e.sh
./tests/gate_halo_m2_e2e.sh
./tests/gate_halo_mandate_seam.sh
./tests/gate_halo_m3_e2e.sh
./tests/gate_halo_m4_e2e.sh
./tests/gate_halo_m5_e2e.sh

# 3. Verify immutable evidence checksums from repo root (41/41 OK)
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# 4. Run live M5 carrier self-check, $0-fee target audit, iOS LAN gateway guide & M4 PQ/ZK checks
./scripts/omega-halo-ctl carrier-check
./scripts/omega-halo-ctl targets-audit
./scripts/omega-halo-ctl ios-gateway-info
./scripts/omega-halo-ctl pq-check

# 5. Join the live 6-seed Omega Halo network (zero account, zero SSH) & verify checksums first
curl --http1.1 -fsSLO https://interplane.io/halo/SHA256SUMS.txt
curl --http1.1 -fsSLO https://interplane.io/halo/seeds.omsd
curl --http1.1 -fsSLO https://interplane.io/halo/hot.pub
shasum -a 256 -c --ignore-missing SHA256SUMS.txt
./scripts/omega-halo-ctl join ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl route-rank ./seeds.omsd ./hot.pub 6 exit
./scripts/omega-halo-ctl status ./seeds.omsd ./hot.pub

# 6. Rebuild all 50 native static binaries from pure .om source
./scripts/build.sh all
```

### macOS Apple Silicon (`$0` Signing Fees, Self-Contained Bundle)

```bash
(cd bin && shasum -a 256 -c SHA256SUMS.txt)
./scripts/package-macos-app.sh "$HOME/Applications/Omega Halo.app"
(cd "$HOME/Applications/Omega Halo.app/Contents/Resources" && shasum -a 256 -c BUNDLE_SHA256SUMS.txt)
```

---

## What Is NOT Built Or Run Yet (Honest Scope)

- **Extended 5/11 International GCP Seeds (`or`, `eu`, `jp`, `au`, `br`):** Only the 6 North American seeds (`ca`, `us-c`, `us-c2`, `us-e`, `us-s`, `us-v`) are currently live (`6/11`); the 5 extended regions are absent in GCP (`NOT_RUN`).
- **Physical Windows x86_64 PC, Physical Android Phone, & Bare-Metal UEFI `SPARK.EFI` Boot Execution:** Cross-compiled `$0`-fee artifacts (`PE32+ executable x86-64` verified via `file(1)` and cross-ISA bit-exact across `a64linux` & `qemu-x86_64`, Android `VpnService` + `libhalo_core_abi.tsv`, read-only Aienux `carrier_id=6` manifest with `nvram_writes=0`) are verified on Linux & QEMU, while live execution on a physical Windows PC, physical Android phone, and bare-metal UEFI boot is `NOT_RUN (physical hardware absent; cross-compiled artifacts + host/QEMU gates verified)`.
- **Verifiable Compute & Self-Reproducing Immortality (`M6` & `M7`):** Distributed portable-IR science/inference dispatch (`OMSW01`/`OMIF01`/`OMLOOM01`) and zero-Lean self-reproducing lattice upgrades (`OMUP01`/`OMDT01`) are Milestone 6 and Milestone 7 (`NOT_BUILT`, see [docs/ROADMAP.md](docs/ROADMAP.md)).
- **Physical EM/power side-channel lab audit:** Pure-OM-2 crypto passes static `omega-inspector --strict` constant-time branchless secret arithmetic checks (`52/52` `.om` files CLEAN), FIPS 202/203/204 + RFC 7748/8032/8439 test vectors, and live negative controls; an independent physical EM/power lab side-channel audit has not been performed (`NOT_RUN`).
- **GPU execution:** `verdict: NOT_RUN` (`XID_DELTA=0`; pure CPU/cryptographic/network/carrier protocol workload in M1-M5; live M3 `om://spark.drake` Wormhole benchmark ran Pure-OM-2 `omega-llm-15.8m-om2` while GB10 35B models were `NOT_RUN` due to a live background reflex daemon).

## Links & License

- **Live Portal, Signed Directory & Release Kits:** [Omega Halo Portal](https://interplane.io/halo/), [Signed Seed Directory](https://interplane.io/halo/seeds.omsd), [Zero-PII Live Status JSON](https://interplane.io/halo/status.json), [Release Checksums](https://interplane.io/halo/SHA256SUMS.txt), [macOS Release Kit](https://interplane.io/halo/omega-halo-m5-macos-arm64.tar.gz), [Linux aarch64 Kit](https://interplane.io/halo/omega-halo-m5-linux-aarch64.tar.gz), [Linux x86_64 Kit](https://interplane.io/halo/omega-halo-m5-linux-x86_64.tar.gz), and [Benchmark JSON](https://interplane.io/halo/bench.json)
- **Architecture & Master Roadmap:** [OM_WAIST_V1.1 Specification](docs/WAIST_V1.md) and [M1 to M7 Master Roadmap](docs/ROADMAP.md)
- **Canonical Interplane Git:** [Interplane Bare Git Refs](https://interplane.io/drakestapleton/omega-halo.git/info/refs)
- **GitHub Mirror:** [drakestapleton/omega-halo](https://github.com/drakestapleton/omega-halo)
- **License:** **Apache-2.0 WITH LLVM-exception** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
