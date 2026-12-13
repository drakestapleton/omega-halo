# `omega-halo` - Droid-Operated Multi-Seed VPN & Sovereign Interplane Seed Network

> **Zero-Ask Pledge:** Nothing for sale. No login, no email wall, no waitlist, no telemetry, no cookies, and zero trackers. Licensed under **Apache-2.0 WITH LLVM-exception**.

## What This Unlocks For You

Think of commercial "free" VPNs like borrowing a locked rental van that weighs half a gigabyte, demands root access to your operating system, makes you hand over an email address, and forces all your traffic through one crowded lane. **Omega Halo** flips that model: you download a `350 KiB` pure Seeded Omega (`OM-2`) suite (zero C, zero `libc`, zero Go, zero Rust, zero Docker, zero root daemons), mint your own personal Ed25519 droids inside a cryptographically isolated personal network, solve a fast nonce-bound science shard (LABS merit factor or Covering Array), and immediately join the live 6-seed **Omega Droid Network** with zero accounts and zero SSH.

- **Self-service zero-account enrollment (`OMEN01` + `OMSD01` + `OM_WAIST_V1`):** Run `omega-halo join` (or click **Join Halo & Earn Turings** in `Omega Halo.app`) with the signed binary seed directory (`seeds.omsd`). Your machine mints an isolated `192 B` `OMPR01` Personal Realm keypair, solves a live nonce-bound combinatorial science shard (~1 ms native AArch64), receives a `192 B` `OMHLV1` lease signed by the daily `HOT_ROOT` (while `COLD_GUARDIAN` stays strictly offline), and propagates across all 6 global seeds over mutual-Ed25519 `OMTN01` (`omega-droid-node bazinga-tunnel`) in under 2 seconds.
- **Your personal network stays strictly yours:** Only your own root-signed droids (`OMPR01`) can ever enter your personal network; foreign droids are refused fail-closed (`rc=61`) and can only interact through the public Halo / Interplane seed commons.
- **Turing-rewarded access instead of wasteful Proof-of-Work or freeloading:** Verified participants unlock `5 GiB/day` (`5,120 MiB/day`) of pooled Halo VPN egress plus `+256 MiB/day` for every verified **Turing** (`1 Turing = 1,000,000 micro-bits` of net held-out MDL compression). Running `omega-halo earn` promotes you into the **Express Lane** (`lane=2`) and isolated **Contributor Reserve** so productive contributors stay online even if base-tier traffic saturates a seed's GCP breaker (`100 GiB/month`). Invalid submissions earn `0` Turings and trigger monotonic `176 B` `OMQT01` quarantine after 3 strikes, removing the abuser across all 6 seeds while the Owner key stays uninterrupted.
- **Four-Contract Immortal Hourglass Waist (`OM_WAIST_V1`):** Every wire frame and directory carries explicit algorithm-agile tags (`hash_alg_u16=1`, `crypto_suite_u16=1`, `carrier_id_u16=1`), declarative organ conformance (`halo.waist.tsv`), and the reserved `256 B` `OMMX01` Periodic Table Mechanism slot documented in [docs/WAIST_V1.md](docs/WAIST_V1.md) and [docs/ROADMAP.md](docs/ROADMAP.md).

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

## Formal Proofs, Binary Mutant Extinction & Live 6-Seed Verification

Every security, isolation, admission, and Turing-economics invariant is verified across three independent layers:

1. **Lean 4.36.0 Formal Proofs (`72/72` declarations total across M1 + M2 + Mandate-seam hardening):**
   - **M1 Policy, Wire & Bidirectional Metering Core ([proofs/HaloPolicyLaw.lean](proofs/HaloPolicyLaw.lean)):** Bound to canonical `OSC1IR` `artifacts/halo_policy_core.oir` (`SHA-256 f23b24b910be988b15b90514325b198117eea912a04144c73db9b8a0d2585fe8`). Verified with `lean -DwarningAsError=true proofs/HaloPolicyLaw.lean`: **`29/29` declarations (`20` core theorems + `9` broken-model negative controls refuted)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` (verbatim log in [artifacts/lean4_axioms.txt](artifacts/lean4_axioms.txt)).
   - **M2 Enrollment, Projection, Waist & Anti-Escalation Law ([proofs/HaloEnrollmentLaw.lean](proofs/HaloEnrollmentLaw.lean)):** Bound to canonical `OSC1IR` `artifacts/halo_enroll_policy.oir` (`SHA-256 0c6db1cdbfdcae793e179e3d745f597ebc807447406ce615e15f921f9394ef68`). Verified with `lean -DwarningAsError=true proofs/HaloEnrollmentLaw.lean`: **`43/43` declarations (`34` core theorems + `9` broken-model negative controls refuted)**, `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` (verbatim log in [artifacts/lean4_m2_axioms.txt](artifacts/lean4_m2_axioms.txt)).
   - Proves: agile envelope fail-closed refusal (`(1, 1, 1)` only); challenge nonce replay (including post-restart durable nonce persistence) and expiry refusal; `/24` prefix rate cap and 100 active base-lease cap; Dual-Tier Useful Science Gate (no unverified client self-escalation, Express promotion only on verified `>= 1,000,000` micro-bits, `0` Turings + `OMQT01` quarantine at `>= 3` strikes); monotonic quarantine projection (`omega-halo-syncd` never admits any quarantined non-owner peer while preserving Owner); bidirectional reconnect-safe byte metering and fail-closed unknown mux frame/CLI refusal; zero-PII status emission; SMTP `25/465/587` hard block; `192 B` `OMPR01` / `192 B` `OMHLV1` / `176 B` `OMQT01` / `176 B` `OMCR01` disjoint wire layouts.
   - `broken_model_controls` refuted (`18/18`): `neg_ctrl_01_broken_realm_admits_foreign_refuted`, `neg_ctrl_02_broken_waste_rewards_turings_refuted`, `neg_ctrl_03_broken_shared_breaker_cuts_off_contributor_refuted`, `neg_ctrl_04_broken_smtp_open_refuted`, `neg_ctrl_05_broken_waste_never_quarantines_refuted`, `neg_ctrl_06_broken_ompr01_160_overlap_refuted`, `neg_ctrl_07_broken_reconnect_reset_evades_cap_refuted`, `neg_ctrl_08_broken_download_only_misses_upload_refuted`, `neg_ctrl_09_broken_unknown_mux_frame_accepted_refuted`, `neg_ctrl_replay_bypass`, `neg_ctrl_cap_overflow`, `neg_ctrl_quarantine_leak`, `neg_ctrl_unverified_express`, `neg_ctrl_bad_suite_accept`, `neg_ctrl_pii_leak`, `neg_ctrl_client_self_escalation`, `neg_ctrl_volatile_nonce_restart_replay`, `neg_ctrl_unknown_cmd_exits_zero`.
2. **Native AArch64 Binary `OSC1IR` Mutant Colliders (`298/308` killed, `100.0%` non-equivalent killed):**
   - **M1 ([artifacts/mutants_killed.tsv](artifacts/mutants_killed.tsv)):** `142/148` (`95.9%`) killed (`6` verified equivalent clamp-boundary survivors).
   - **M2 ([artifacts/mutants_m2_killed.tsv](artifacts/mutants_m2_killed.tsv)):** `156/160` (`97.5%`) killed (`4` verified equivalent clamp-boundary survivors; `156/156 = 100.0%` non-equivalent killed).
3. **Live 6-Seed Zero-SSH Self-Enrollment & Quarantine Proof ([docs/evidence/live_m2_6seed_enroll_receipt.txt](docs/evidence/live_m2_6seed_enroll_receipt.txt), [docs/evidence/live_6vm_bazinga_omtn01_receipt.txt](docs/evidence/live_6vm_bazinga_omtn01_receipt.txt)):**
   - **Firewall Isolation (`1/6` open `:19432`):** `omega-halo-enroll` runs on `us-c :19432` ONLY (`allow-omega-halo-enroll` tag on `us-c`); `:19432` is verified `CLOSED` on the other 5 seeds (`ca`, `us-c2`, `us-e`, `us-s`, `us-v`), and `COLD_GUARDIAN` remains strictly offline.
   - **Live Stranger Join + Express Promotion (`6/6 HTTP 200`):** Brand-new unprivileged stranger Droid (`aa7781d7...`) dialed live `us-c :19432` from signed `896 B` `seeds.omsd`, solved a live LABS shard (`score_x100=313`), received signed `192 B` `OMHLV1` (`lane=1`, `5,120 MiB/day`), propagated across all 6 seeds over zero-SSH mutual-Ed25519 `OMTN01` (`zinga lattice-sync` over `omega-droid-node bazinga-tunnel`) in `~2 s`, and connected live (`6/6 HTTP 200`); `omega-halo earn` solved a Covering Array shard (`score_x100=9100`) and promoted to Express (`lane=2`, `5,376 MiB/day`, `1,000,000` micro-bits) across `6/6` seeds.
   - **Live Negative Controls (`6/6` Abuser Rejection + Uninterrupted Owner):** Replayed nonce refused (`rc=66`), `/24` anti-Sybil prefix cap refused 3rd stranger (`rc=67`), and 3-strike adversarial Droid (`0da74a8e...`) triggered `176 B` `OMQT01` quarantine (`rc=63`) and was rejected across all `6/6` live exits (`curl rc=97`) while the Owner pool remained `HTTP 200` uninterrupted.
   - **Live Zero-PII Telemetry:** `STATUS_REQ` and `status.json` emit strictly 8 aggregate counters with zero IPs and zero secret keys.
   - **Cross-Platform Build & macOS Live Check:** All 19 static Pure-OM-2 binaries (`a64linux`, `x86linux`, `a64macos`) pass `omega-inspector --strict` (0 hazards); all 5 macOS arm64 Mach-O binaries link `<= 1` dylib (`/usr/lib/libSystem.B.dylib`) and `Omega Halo.app` passes ad-hoc `codesign --verify --deep --strict` and `OMEGA_HALO_CHECK=1` live on `Darwin 25.6.0 arm64`.

---

## Verify It Yourself & Join Today

```bash
# 1. Verify LICENSE pin, 19 binary SHA-256 hashes, omega-inspector --strict, Lean 4 (59/59), ngcheck & host selftests
./scripts/verify.sh

# 2. Run both local live encrypted E2E positive & negative control gates (M1 + M2, Linux aarch64)
./tests/gate_halo_e2e.sh
./tests/gate_halo_m2_e2e.sh

# 3. Verify immutable evidence checksums from repo root (15/15 OK)
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# 4. Join the live 6-seed Omega Halo network (zero account, zero SSH) & earn Express Turings
curl -fsSLO https://interplane.io/halo/seeds.omsd
curl -fsSLO https://interplane.io/halo/hot.pub
./scripts/omega-halo-ctl join ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl earn ./seeds.omsd ./hot.pub
./scripts/omega-halo-ctl status ./seeds.omsd ./hot.pub

# 5. Rebuild all 19 native static binaries from pure .om source
./scripts/build.sh all
```

### macOS Apple Silicon (Zero Signing Fees)

```bash
(cd bin && shasum -a 256 -c SHA256SUMS.txt)
./scripts/package-macos-app.sh "$HOME/Applications/Omega Halo.app"
```

---

## What Is NOT Built Yet (Honest Scope)

- **Milestone 3 (`K-of-N` GF(256) Striping, Confluent Multi-Writer CRDT & Personal `OMWH01` Wormholes):** Milestone 2 uses `us-c :19432` as the canonical Admission Droid pushing over zero-SSH `OMTN01` to all 6 seeds (`15s` self-heal poll). Multi-writer Confluent CRDT admission removing `us-c` single-writer reliance, `K-of-N` erasure striping, `om://` zero-IP naming, and 1-command community `omega-halo host` cells are tracked for Milestone 3 (`NOT_BUILT`, see [docs/ROADMAP.md](docs/ROADMAP.md)).
- **Layer-3 `utun`/TUN (UDP / ICMP):** Omega Halo runs zero-root TCP SOCKS5 plus remote DNS. Native UDP multiplayer gaming, raw ICMP `ping`, and apps ignoring SOCKS5 proxy settings are tracked for Milestone 5 (`NOT_BUILT`).
- **Post-Quantum Hybrid (`crypto_suite=2`) & Unlinkable Zero-Knowledge Leases:** Agile envelope tags are active and fail-closed in M2 (`(1, 1, 1)` only); live post-quantum rotation (`ML-KEM-1024`/`ML-DSA-65`) and unlinkable epoch credentials are Milestone 4 (`NOT_BUILT`).
- **Native Windows `.exe` & iOS/Android mobile apps:** Windows users run `bin/omega-halo-client-x86linux` inside WSL 2; native mobile apps are `NOT_BUILT`.
- **Formal side-channel audit:** Pure-OM-2 crypto passes RFC 7748/8032/8439 test vectors and live negative controls, and has not received a third-party constant-time side-channel audit.
- **GPU execution:** `NOT_RUN` (pure CPU/network protocol workload; `XID_DELTA=0`).

## Links & License

- **Live Portal, Signed Directory & Status:** [Omega Halo Portal](https://interplane.io/halo/), [Signed Seed Directory](https://interplane.io/halo/seeds.omsd), [Zero-PII Live Status JSON](https://interplane.io/halo/status.json), [Release Checksums](https://interplane.io/halo/SHA256SUMS.txt), and [Benchmark JSON](https://interplane.io/halo/bench.json)
- **Architecture & Master Roadmap:** [OM_WAIST_V1 Specification](docs/WAIST_V1.md) and [M1 to M7 Master Roadmap](docs/ROADMAP.md)
- **Canonical Interplane Git:** [Interplane Bare Git Refs](https://interplane.io/drakestapleton/omega-halo.git/info/refs)
- **GitHub Mirror:** [drakestapleton/omega-halo](https://github.com/drakestapleton/omega-halo)
- **License:** **Apache-2.0 WITH LLVM-exception** (see [LICENSE](LICENSE) and [NOTICE](NOTICE)).
