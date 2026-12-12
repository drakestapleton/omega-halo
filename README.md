# `omega-halo` - Droid-Operated Multi-Seed VPN & Sovereign Interplane Seed Network

> **Zero-Ask Pledge:** Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies, and zero trackers. Licensed under **Apache-2.0 WITH LLVM-exception**.

## What This Unlocks For You

Think of commercial "free" VPNs like borrowing a locked rental van that weighs half a gigabyte, demands root access to your operating system, makes you hand over an email address, and forces all your traffic through one crowded lane. **Omega Halo** flips that model: you download a `350 KiB` pure Seeded Omega (`OM-2`) suite (zero C, zero `libc`, zero Go, zero Rust, zero Docker, zero root daemons), mint your own personal Ed25519 droids inside a cryptographically isolated personal network, and join the **Omega Droid Network**.

- **Your personal network stays strictly yours:** Every user mints their own private Owner Root key and named Personal Droids (`OMPR01` signed certificates). Only your own root-signed droids can ever enter your personal network; foreign droids are refused fail-closed (`rc=61`) and can only interact through the public Halo / Interplane seed commons.
- **Turing-rewarded access instead of wasteful Proof-of-Work or freeloading:** Verified Droid Network participants unlock `5 GiB/day` of pooled Halo VPN egress plus `+256 MiB/day` for every verified **Turing** (`1 Turing = 1,000,000 micro-bits` of net held-out MDL compression sealed by `OMRC01` in Bazinga). Positive-Turing contributors are automatically promoted into the **Express Lane** and isolated **Contributor Reserve** so productive contributors are never cut off when base-tier traffic saturates a seed's GCP breaker (`100 GiB/month`). Wasteful or non-improving compute ($\mathcal{T} \le 0$ or invalid `OMRC01`) earns `0` Turings and triggers `OMQT01` quarantine after 3 strikes.
- **Zero-SSH Sovereign Interplane Seeding through Omega + Bazinga:** All 6 live global GCP seed servers replicate `OMZA01` Bazinga proof-lattice state directly over mutual-Ed25519 `OMTN01` (`omega-droid-node bazinga-tunnel`) with zero SSH and serve live plain-HTTP copies of core Interplane repositories (`omega-forge-mirror`) alongside the Halo exit (`omega-halo-exit`).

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

## Formal Proofs, Binary Mutant Extinction & Live 6-VM Seed Verification

Every security and Turing-economics invariant is verified at three independent layers:

1. **Lean 4.36.0 Formal Proof ([proofs/HaloPolicyLaw.lean](proofs/HaloPolicyLaw.lean)):**
   - Bound to canonical `OSC1IR` `artifacts/halo_policy_core.oir` (`SHA-256 f23b24b910be988b15b90514325b198117eea912a04144c73db9b8a0d2585fe8`).
   - Verified with `lean -DwarningAsError=true proofs/HaloPolicyLaw.lean`: **`22/22` declarations (`16` core theorems + `6` broken-model negative controls refuted)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` (`[]` on all 6 negative controls and layout theorems; verbatim log in [artifacts/lean4_axioms.txt](artifacts/lean4_axioms.txt)).
   - Proves: SMTP `25/465/587` hard-blocked; Personal Realm refuses every foreign droid; wasteful/invalid compute ($\mathcal{T} \le 0$ or bad `OMRC01`) adds `0` Turings and quarantines after 3 strikes; positive Turings monotonically raise daily quota and unlock Express Lane; positive-Turing contributors remain admitted when the GCP base breaker saturates while `T = 0` base traffic is stopped; owner key is never starved; `192 B` `OMPR01` and `192 B` `OMHLV1` wire layouts are strictly disjoint, 64-bit signature-aligned, and fully covered under Ed25519 signing.
   - `broken_model_controls` refuted: `neg_ctrl_01_broken_realm_admits_foreign_refuted`, `neg_ctrl_02_broken_waste_rewards_turings_refuted`, `neg_ctrl_03_broken_shared_breaker_cuts_off_contributor_refuted`, `neg_ctrl_04_broken_smtp_open_refuted`, `neg_ctrl_05_broken_waste_never_quarantines_refuted`, `neg_ctrl_06_broken_ompr01_160_overlap_refuted`.
2. **Native AArch64 Binary `OSC1IR` Mutant Collider ([artifacts/mutants_killed.tsv](artifacts/mutants_killed.tsv)):**
   - `142/148` (`95.9%`) `ngcheck`-valid binary IR mutants killed across all 11 core functions of `src/halo_policy_core.om` against `tests/halo_policy_oracle.om` (the remaining `6` are verified semantically equivalent clamp-boundary mutations).
3. **Live 6-VM Zero-SSH Sovereign Seed Verification ([docs/evidence/live_6vm_bazinga_omtn01_receipt.txt](docs/evidence/live_6vm_bazinga_omtn01_receipt.txt)):**
   - **`6/6` live GCP seed VMs** (`ca`, `us-c`, `us-c2`, `us-e`, `us-s`, `us-v`) running `omega-halo-exit` (`:19430`), `zinga` (`127.0.0.1:8850`), `omega-droid-node` (`:19431` `--bazinga-addr`), and `omega-forge-mirror` (`:8080`).
   - **`6/6` zero-SSH Bazinga `OMZA01` round-trip sync over `OMTN01`** directly from DGX Spark matching exact canonical lattice root `f3d5bcb1bd204e0605566cc200575271a5604765d81c6731b4b6fd0ca7d7ebd4`.
   - **`6/6` Pure-OM-2 Interplane Forge Mirrors** serving `/healthz` (`HTTP 200`), `/halo-bench.json` (`HTTP 200`), `42/42` live plain-HTTP `git ls-remote` across 7 core Interplane repositories, and `6/6` `HTTP 403` traversal refusal on `/../etc/passwd`.
   - **Live MacBook 6-node pool post-upgrade check:** `HTTP 200` with zero downtime, and SMTP port `25` refused fail-closed (`curl rc=97`).

---

## Verify It Yourself Today

```bash
# 1. Verify LICENSE pin, 12 binary SHA-256 hashes, omega-inspector scan, Lean 4 proofs & host selftests
./scripts/verify.sh

# 2. Run the full local live encrypted E2E positive & negative control gate (Linux aarch64)
./tests/gate_halo_e2e.sh

# 3. Verify immutable evidence checksums from repo root
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# 4. Create your own isolated Personal Root + Personal Droid (macOS / Linux / WSL 2)
./scripts/omega-halo-ctl init
./scripts/omega-halo-ctl droid-create scout-1

# 5. Rebuild all 12 native static binaries from pure .om source
./scripts/build.sh all
```

### macOS Apple Silicon (Zero Signing Fees)

```bash
(cd bin && shasum -a 256 -c SHA256SUMS.txt)
./scripts/package-macos-app.sh "$HOME/Applications/Omega Halo.app"
```

---

## What Is NOT Built Yet (Honest Scope)

- **Layer-3 `utun`/TUN (UDP / ICMP):** Omega Halo v1 tunnels TCP SOCKS5 plus remote DNS so clients require zero root privileges. Native UDP multiplayer gaming, raw ICMP `ping`, and apps ignoring SOCKS5 proxy settings are tracked for Halo v2 (optional privileged mode).
- **Automated public self-service `OMBN01` -> `OMHLV1` enrollment daemon:** `omega-halo` mints/verifies `192 B` `OMPR01` realm certificates and `192 B` `OMHLV1` Turing leases (avoiding collision with `aienux` EFI hot-load `OMHL01`) and `omega-halo-exit` hot-reloads `leases.tsv` without restart today; the public HTTP/OMTN01 auto-enrollment gateway issuing leases automatically to new strangers without operator key sync is Milestone 2 (`NOT_BUILT`).
- **Native Windows `.exe` & iOS/Android mobile apps:** Windows users run `bin/omega-halo-client-x86linux` inside WSL 2; native mobile `VpnService` apps are `NOT_BUILT`.
- **Formal side-channel audit:** Pure-OM-2 crypto passes RFC 7748/8032/8439 test vectors and live negative controls, but has not received a third-party constant-time side-channel audit.
- **GPU execution:** `NOT_RUN` (pure CPU/network protocol workload; `XID_DELTA=0`).

## Links & License

- **Live Benchmark Dashboard:** [Omega Halo Dashboard](https://interplane.io/halo/) and [Raw Benchmark JSON](https://interplane.io/halo/bench.json)
- **Canonical Interplane Git:** [Interplane Bare Git Refs](https://interplane.io/drakestapleton/omega-halo.git/info/refs)
- **GitHub Mirror:** [drakestapleton/omega-halo](https://github.com/drakestapleton/omega-halo)
- **License:** **Apache-2.0 WITH LLVM-exception** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
