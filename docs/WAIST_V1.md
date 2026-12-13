# `OM_WAIST_V1.1`: Omega Halo Globally Aligned Immortal Hourglass Waist Specification

**Status:** Normative for Omega Halo Milestone 2 / 2.5 Global Alignment (pure Seeded Omega `OM-2`, zero C/gcc, zero Python/shell hot-path scaffolding; declarative manifest header remains `# OM_WAIST_V1` for wire/CLI backwards compatibility).  
**License:** Apache-2.0 WITH LLVM-exception (see [LICENSE](../LICENSE) and [NOTICE](../NOTICE)).  
**Canonical Policy IR:** [src/halo_enroll_policy.om](../src/halo_enroll_policy.om) -> `artifacts/halo_enroll_policy.oir` (`SHA-256 0c6db1cdbfdcae793e179e3d745f597ebc807447406ce615e15f921f9394ef68`).

## What This Unlocks

`OM_WAIST_V1.1` aligns Omega Halo's 4-contract hourglass waist directly with the global 4-layer architecture locked in `ADR 0047` (`aien-architecture-mv` `ad839a6` + Amendment `2026-12-12b`), the canonical Intelligence Compiler contracts in `omega-immortal` (`2b4b26e`), the zero-axiom deductive proof kernel in `omega-evidentia` (`f85e148`), the fail-closed `OSC1IR v2` (`version=10`) lifter in `omega-inspector` (`904ef25`), the 6-droid Science Council in `omega-droids` (`752d817`), and cross-vendor Pure-OM-2 silicon (`GB10`, `H100 sm_90`, `MI300X`/`MI325X`):

1. **Compute & Mechanism Unit (`COMPUTE_IR` / `MECHANISM_SLOT`):** Canonical portable `OSC1IR` / `OSC1IR v2` (`version=10`) + proof capsules (`OMEV01`, `OMPC01`, `OMRC01`, `OMSC01`) bound directly to `omega-immortal`'s canonical weight-free mechanism contracts (`OMUM01`, `OMPT01`, `OMIA01`, `OMCR01` + `om-kernel`, `OMGN01`), retiring the earlier M2 placeholder `OMMX01`.
2. **Confluent Memory (`CONFLUENT_MEM`):** Layer 2 `bazinga` (`495a3e5`) convergent `OMZA01` proof lattice + join-semilattice CRDT atoms (`OMHLV1`, `OMQT01`) projected atomically into live seed allowlists and leases with zero restarts.
3. **Cell Wall & Energy (`CELL_WALL`):** Layer 1 `open-humanity` constitutional root (`CONSTITUTION.md`, Personal Data Firewall) + Layer 4 `omega-halo` cryptographic `OMPR01` (192 B) personal isolation, Two-Tier Admission (`OMBN01` useful-work Base VPN onboarding vs strict `OMRC01` `T > 0` Express/GPU/`oh-infer` compute), metered `OMCR01` (176 B) consumption receipts, monotonic `OMQT01` (176 B) quarantine, and strict non-escalation boundaries.
4. **Agile Envelope (`AGILE_ENVELOPE`):** Explicit algorithm-agile prefix (`hash_alg_u16`, `crypto_suite_u16`, `carrier_id_u16`) on every directory and admission frame (`OMSD01`, `OMEN01`, `OMTN01`), replacing hardcoded algorithms and raw IPs in protocol laws.

---

## 0. Global Four-Layer Hierarchy (`ADR 0047`), Two-Tier Admission & Non-Escalation

### 0.1 ADR 0047 Four-Layer Stack

Every repository stays modular in its canonical Interplane home and composes strictly across these four layers:

| Layer | Canonical Repositories & Pins | Role in the Global Fabric |
|---|---|---|
| **Layer 1: Constitutional Root** | `open-humanity`, `aien-architecture-mv` (`ADR 0047` + Amendment `2026-12-12b`) | Thin constitutional governance root: `CONSTITUTION.md`, Personal Data Firewall, Pure `OM-2` `oh-share` & `oh-infer` capability bounds, and global Two-Tier Admission policy. |
| **Layer 2: Confluent Proof Lattice** | `bazinga` (`495a3e5`) | Convergent `OMZA01` state ledger enforcing Ed25519-verified `OMQT01` quarantine/revocation trailers in Bridge & Funnel parsers and `OMIN01` `max_cycles` budgets in `admit-atom`. |
| **Layer 3: Encrypted Mesh & Relay** | `omega-droid-net`, `omega-fleet`, `omega-telepathy`, `omega-zeroip` | Multi-continent `OMTN01` mesh & Bazinga tunnel, fleet dispatch, sub-ms LAN personal-cell fabric (`omega-telepathy`), and L2 raw Ethernet / `om://` / DTN queue (`omega-zeroip`). |
| **Layer 4: Access Perimeter & Proof Spine** | `omega-halo`, `omega-exit`, `p2126` (`omega-inspector` `904ef25`, `synapse-claims` `e3732ff`, `interplane-native`) | `OMPR01` (192 B), `OMHLV1` (192 B), `OMQT01` (176 B), `OMCR01` (176 B exit receipt), `OMSD01`, `OMEN01`; multi-VPS routers (`omega-exit`); fail-closed `OSC1IR v2` (`version=10`) lifting & `672 B` `OMSC01` (`omega-inspector`); pinned `OMFB01` with 8,192-frame rotation (`synapse-claims`); pinned `OMRC01 + OMIN01` landing (`ipl-v2`). |

### 0.2 Clarified Two-Tier Admission Policy (Reconciling ADR 0047 & `omega-halo`)

Zero free rides exist anywhere (`quota = 0` for unverified peers). Admission separates low-risk Base VPN onboarding from scarce Express and GPU compute quotas:

| Tier | Entry Proof Required | Granted Resource & Hard Ceilings |
|---|---|---|
| **Unverified / Quarantined** | None, invalid witness, or `>= 3` strikes (`OMQT01`) | **`quota = 0`** across all VPN exits, Express lanes, and compute queues. Read-only `OMBN01` pull and proof submission stay permissionless. |
| **Tier 1: Base VPN Onboarding (`lane = 1`)** | Nonce-bound ~10s verified `OMBN01` useful scientific/mirroring work (LABS / Covering Array via `src/halo_science_shard.om`; server-verified, zero client self-declaration) | Bounded `5 GiB/day` (`5120 MiB/day`) Base VPN egress on public seeds, hard-capped by the per-VM `100 GiB/month` GCP base breaker, `max_base = 100` active base leases, and volatile RAM-only `/24` anti-Sybil bucket (`max_prefix = 2`). |
| **Tier 2: Express Lane, Contributor Reserve & All Compute (`lane = 2`)** | Server-verified **`OMRC01`-proven positive Turing breakthrough ($\Delta\mathcal{T} > 0$, `>= 1,000,000 ub`)** or verified Sovereign Seed operation | Unlocks Express Lane (`+256 MiB/day` per verified Turing), isolated Contributor Reserve (immune to Base breaker saturation), and **all GPU / `oh-infer` / `OMSW01` compute quotas** (strictly `quota = 0` until first `OMRC01`-proven `T > 0`). |

### 0.3 Separate Evidence for Issued Leases vs Verified Route/Consumption

Protocol receipts and operational audits MUST never conflate admission issuance with actual routed consumption:

- **Issued Lease Evidence (`OMHLV1`, 192 B, `OMHLV1-LEASE-V1`):** Proves only that `HOT_ROOT` admitted `droid_pub` to `lane` (`1` or `2`) with a daily `quota_mib` ceiling and non-quarantined status during `[issued_u64, expires_u64]`. Holding an `OMHLV1` lease is **not** evidence that any exit node routed traffic or metered bytes.
- **Verified Route & Consumption Evidence (`OMCR01`, 176 B, `OMCR01-RCPT-V1`):** Exit nodes running `omega-halo-exit` enforce strict signed `OMHLV1` verification (`--issuer-pub` + `--lease-dir`, fail-closed without issuer), meter bidirectional bytes atomically under a single `flock` across mux and non-mux reconnects (`bytes_in + bytes_out == total_peer_bytes <= quota_bytes`), and emit Ed25519-signed `176 B` `OMCR01` consumption receipts verified offline via `omega-halo receipt-verify`.

### 0.4 Strict Non-Escalation Boundary & Private-Pilot Separation

- **Zero Privilege Escalation:** A valid Halo `OMPR01` certificate, `OMHLV1` lease, `OMSD01` directory, or `OMCR01` exit receipt grants **zero** vault, account, signing, governance, or payment authority outside bounded Halo exit egress and Personal Realm cell isolation.
- **Strict Separation from `omega-mandate`:** `omega-mandate` remains strictly private and completely separate from `omega-halo`; no `omega-mandate` vault, credential, or payment boundary is shared with or reachable from any Halo wire frame or lease.

---

## 1. Agile Envelope Prefix & Encoding Rules

Every `OM_WAIST_V1.1` directory (`OMSD01`), admission frame (`OMEN01`), and future upgrade capsule carries explicit 16-bit algorithm and carrier identifiers.

### 1.1 Endianness & Signature Domain Separation

- **Integer byte order:** All multi-byte integers (`u16`, `u64`) are unsigned **little-endian (LE)**, with the sole exception of `ipv4_be_u32` (4-byte network byte order / big-endian) inside `OMSD01` entries.
- **Ed25519 signature pre-image:** Matching `hc_prep_msg` in `src/halo_ctl.om`, every Ed25519 signature signs the exact NUL-delimited byte string:
  ```text
  preimage = ASCII_DOMAIN_TAG || 0x00 || SIGNED_PAYLOAD_BYTES
  ```
- **Registered Halo Wire Domain Tags:**
  | Atom / Frame | Domain Tag (`ASCII_DOMAIN_TAG`) | Signed Bytes |
  |---|---|---|
  | `OMPR01` (192 B) | `OMPR01-REALM-V1` | `cert[0..128)` |
  | `OMHLV1` (192 B) | `OMHLV1-LEASE-V1` | `lease[0..128)` |
  | `OMQT01` (176 B) | `OMQT01-QUAR-V1` | `quar[0..112)` |
  | `OMCR01` (176 B, Halo Exit Receipt) | `OMCR01-RCPT-V1` | `rcpt[0..112)` |
  | `OMSD01` (`64 + 128*N + 64` B) | `OMSD01-DIR-V1` | `hdr[0..64) || entries[0..128*N)` |
  | `OMEN01` `CHALLENGE_RESP` | `OMEN01-CHAL-V1` | `droid_pub[0..32) || chal_payload[0..38)` |
  | `OMEN01` `SUBMIT_REQ` | `OMEN01-SUB-V1` | `sub_payload[0..66+wit_len)` |

  *(External mechanism & proof contracts such as `omega-immortal`'s `OMUM01`/`OMPT01`/`OMIA01`/`OMCR01`+`om-kernel`/`OMGN01` and `omega-evidentia`'s `OMEV01` retain their own canonical binary layouts and domain tags in their owning repositories; see Section 5.)*

### 1.2 Agile Algorithm & Carrier Registry

| Field | Value | Meaning | Status in M2/M2.5 |
|---|---:|---|---|
| `hash_alg_u16` | `1` | `SHA-256` (FIPS 180-4) | **ACTIVE** |
| `hash_alg_u16` | `2` | `SHA3-256` (FIPS 202, dual-hash bridge) | Reserved (M4) |
| `crypto_suite_u16` | `1` | `X25519 + Ed25519 + ChaCha20-Poly1305` (RFC 7748/8032/8439) | **ACTIVE** |
| `crypto_suite_u16` | `2` | Hybrid PQ `ML-KEM-1024+X25519 / ML-DSA-65+Ed25519` | Reserved (M4) |
| `carrier_id_u16` | `1` | `TCP / OMTN01` framed transport | **ACTIVE** |
| `carrier_id_u16` | `2` | `UDP / QUIC / OML301` Layer-3 carrier | Reserved (M5) |
| `carrier_id_u16` | `3` | `K-of-N` GF(256) `OMST01` striped carrier | Reserved (M3) |
| `carrier_id_u16` | `4` | LAN `omega-telepathy` sub-ms fabric | Reserved (M3) |
| `carrier_id_u16` | `5` | `omega-zeroip` L2 raw Ethernet / `OMDT01` DTN queue | Reserved (M5/M7) |

**Fail-Closed Gate (`hep_envelope_ok`):** In M2/M2.5, `hep_envelope_ok(hash_alg, crypto_suite, carrier_id)` returns `1` if and only if `(1, 1, 1)`. Any other value is rejected immediately with `HEP_RC_REFUSE_ENV = 2` (or CLI exit code `64`).

---

## 2. `OMSD01`: Signed Binary Seed Directory

`OMSD01` distributes authenticated Sovereign Seed descriptors (public keys, regions, roles, Turing stakes, and carrier endpoints) so clients never hardcode raw IP addresses in source code or public prose.

**Total Size:** `64 + (count_u16 * 128) + 64` bytes.

### 2.1 Header Layout (64 Bytes)

| Offset | Size | Field | Type / Value |
|---:|---:|---|---|
| `0` | `6` | `magic` | ASCII `"OMSD01"` |
| `6` | `2` | `hash_alg_u16` | `u16 LE` (`1` = SHA-256) |
| `8` | `2` | `crypto_suite_u16` | `u16 LE` (`1` = Classic V1) |
| `10` | `2` | `carrier_id_u16` | `u16 LE` (`1` = TCP/OMTN01) |
| `12` | `2` | `count_u16` | `u16 LE` (number of 128 B seed entries) |
| `14` | `2` | `rsv_u16` | `u16 LE` (MUST be `0`) |
| `16` | `8` | `issued_u64` | `u64 LE` (Unix epoch seconds) |
| `24` | `8` | `expires_u64` | `u64 LE` (Unix epoch seconds; valid while `issued_u64 <= now_s <= expires_u64`) |
| `32` | `32` | `issuer_pub` | 32-byte Ed25519 `HOT_ROOT` public key |

### 2.2 Seed Entry Layout (128 Bytes Each, Repeated `count_u16` Times)

| Offset | Size | Field | Type / Value |
|---:|---:|---|---|
| `0` | `32` | `seed_pub` | 32-byte Sovereign Seed Ed25519 public key |
| `32` | `8` | `region` | 8-byte ASCII region tag, NUL-padded (e.g. `"us-c\0\0\0\0"`) |
| `40` | `8` | `roles_mask_u64` | `u64 LE` capability bitmask (see table below) |
| `48` | `8` | `turing_stake_ub_u64` | `u64 LE` staked Turings in micro-bits (`1 T = 1,000,000 ub`) |
| `56` | `8` | `rep_q32_u64` | `u64 LE` Q32.32 reputation score |
| `64` | `4` | `ipv4_be_u32` | `u32 BE` IPv4 address (`0` when non-IPv4 carrier in M5+) |
| `68` | `2` | `exit_port_u16` | `u16 LE` `omega-halo-exit` port (default `19430`) |
| `70` | `2` | `enroll_port_u16` | `u16 LE` `omega-halo-enroll` port (default `19432`, `0` if not an enroll seed) |
| `72` | `2` | `droid_port_u16` | `u16 LE` `omega-droid-node` port (default `19431`) |
| `74` | `2` | `forge_port_u16` | `u16 LE` `omega-forge-mirror` port (default `8080`) |
| `76` | `32` | `exit_server_pub` | 32-byte exit server identity public key |
| `108` | `20` | `rsv` | 20 reserved bytes (MUST be `0`) |

**`roles_mask_u64` Bit Assignment:**
- Bit `0` (`0x01`): `ROLE_EXIT` (`omega-halo-exit` OMTN01-MUX relay)
- Bit `1` (`0x02`): `ROLE_ENROLL` (`omega-halo-enroll` OMEN01 Admission Droid)
- Bit `2` (`0x04`): `ROLE_DROID` (`omega-droid-node` OMTN01 / Bazinga sync)
- Bit `3` (`0x08`): `ROLE_FORGE` (`omega-forge-mirror` Interplane Git mirror)
- Bit `4` (`0x10`): `ROLE_WITNESS` (Reserved M3+ Peer Witness Quorum)
- Bit `5` (`0x20`): `ROLE_COMPUTE` (Reserved M6+ Verifiable Compute / `OMUM01`+`OMPT01` blind replication & `oh-infer` cross-vendor GPU nodes)
- Bits `6..63`: Reserved (`0`).

### 2.3 Signature Trailer (64 Bytes) & Verification Codes

- Trailer at byte offset `64 + count_u16 * 128`: 64-byte Ed25519 signature by `issuer_pub` over `"OMSD01-DIR-V1" || 0x00 || hdr[0..64) || entries[0..count_u16*128)`.
- **Verifier exit codes (fail-closed, enforced against wall-clock `now_s` on `join`/`earn`/`status`):**
  - `0`: Valid directory; CLI prints seed count, Sovereign Seed IDs, regions, and role masks (NEVER prints raw IPs).
  - `61`: Magic mismatch, size mismatch, non-zero reserved bytes, issuer mismatch, or Ed25519 signature failure.
  - `62`: Directory expired (`now_s > expires_u64`) or not yet valid (`now_s < issued_u64`).
  - `64`: Unsupported agile prefix (`hep_envelope_ok != 1`).

---

## 3. `OMEN01`: Framed TCP `:19432` Enrollment Wire Protocol

`OMEN01` runs over TCP on the Admission Droid port (`:19432`) and enforces nonce-bound science challenges, Dual-Tier Turing admission, volatile RAM-only anti-Sybil rate limits, durable nonce replay journaling, and zero-PII aggregate status queries.

### 3.1 Common Frame Header (16 Bytes)

| Offset | Size | Field | Type / Value |
|---:|---:|---|---|
| `0` | `6` | `magic` | ASCII `"OMEN01"` |
| `6` | `2` | `hash_alg_u16` | `u16 LE` (`1`) |
| `8` | `2` | `crypto_suite_u16` | `u16 LE` (`1`) |
| `10` | `2` | `carrier_id_u16` | `u16 LE` (`1`) |
| `12` | `2` | `msg_type_u16` | `u16 LE` (`1..6`) |
| `14` | `2` | `payload_len_u16` | `u16 LE` (exact payload byte length) |
| `16` | `payload_len` | `payload` | Message body |

### 3.2 Message Payloads (`msg_type_u16 = 1..6`)

1. **`1 = CHALLENGE_REQ` (32 B):**
   - `[0..32)` `droid_pub` (32-byte Ed25519 public key of the enrolling Droid).

2. **`2 = CHALLENGE_RESP` (102 B):**
   - `[0..16)` `nonce` (16-byte CSPRNG challenge nonce)
   - `[16..18)` `kind` (`u16 LE`: `1` = LABS merit factor, `2` = Covering Array `CA(rows; 2, k, 2)`)
   - `[18..20)` `param_a` (`u16 LE`: LABS length `N` or CA column count `k`)
   - `[20..22)` `param_b` (`u16 LE`: LABS minimum `merit_x100` floor or CA row count)
   - `[22..30)` `issued_u64` (`u64 LE`)
   - `[30..38)` `expires_u64` (`u64 LE`)
   - `[38..102)` `sig` (64-byte Ed25519 signature by Admission `HOT_ROOT` over `"OMEN01-CHAL-V1" || 0x00 || droid_pub[0..32) || payload[0..38)`).

3. **`3 = SUBMIT_REQ` (`130 + wit_len` B, `wit_len <= 2048`):**
   - `[0..32)` `droid_pub` (32 B)
   - `[32..48)` `nonce` (16 B, echoed from `CHALLENGE_RESP`)
   - `[48..50)` `kind` (`u16 LE`)
   - `[50..52)` `param_a` (`u16 LE`)
   - `[52..54)` `param_b` (`u16 LE`)
   - `[54..62)` `delta_ub` (`u64 LE`: requested Turing credit in micro-bits; server-verified, client self-declared escalation without server-verified proof is refused fail-closed)
   - `[62..64)` `omrc_flag` (`u16 LE`: `0` baseline shard, `1` Express submission verified server-side)
   - `[64..66)` `wit_len` (`u16 LE`, `<= 2048`)
   - `[66..66+wit_len)` `wit` (nonce-bound witness bytes `nonce[16] || witness_body` verified by `hs_verify_shard`)
   - `[66+wit_len..130+wit_len)` `droid_sig` (64-byte Ed25519 signature by `droid_pub` over `"OMEN01-SUB-V1" || 0x00 || payload[0..66+wit_len)`).

4. **`4 = SUBMIT_RESP` (`24 B` + optional signed capsule):**
   - `[0..2)` `status` (`u16 LE`):
     - `0 = OK_BASE` (Base lane `1`, `5120 MiB/day`, followed by 192 B `OMHLV1`)
     - `1 = OK_EXPRESS` (Express lane `2`, `>= 5376 MiB/day`, followed by 192 B `OMHLV1`)
     - `2 = REFUSE_ENV` (bad agile envelope prefix; 0 B trailer)
     - `3 = REFUSE_CHAL` (replayed, unknown, or expired nonce; 0 B trailer)
     - `4 = REFUSE_RATE` (`/24` prefix limit `>= 2` or active base cap `>= 100`; 0 B trailer)
     - `5 = REFUSE_WIT_STRIKE` (invalid science witness, strike incremented `< 3`, 0 Turings; 0 B trailer)
     - `6 = QUARANTINE_OMQT01` (3 strikes reached or peer already quarantined; followed by 176 B signed `OMQT01`)
     - `7 = REFUSE_SIG` (outer TCP `droid_sig` or framing verification failed before policy evaluation; 0 B trailer)
   - `[2..4)` `strikes` (`u16 LE`)
   - `[4..6)` `lane` (`u16 LE`: `0` = Denied, `1` = Base, `2` = Express)
   - `[6..8)` `rsv` (`u16 LE`, `0`)
   - `[8..16)` `quota_mib` (`u64 LE`)
   - `[16..24)` `turing_ub` (`u64 LE`)
   - `[24..216)` 192-byte signed `OMHLV1` lease (present iff `status` in `{0, 1}`), OR `[24..200)` 176-byte signed `OMQT01` quarantine atom (present iff `status == 6`).

5. **`5 = STATUS_REQ` (0 B):** Empty payload requesting aggregate zero-PII health counters.

6. **`6 = STATUS_RESP` (64 B, Zero-PII Aggregate Counters, 8x `u64 LE`):**
   - `[0..8)` `active_base`
   - `[8..16)` `active_express`
   - `[16..24)` `shards_ok`
   - `[24..32)` `turings_ub`
   - `[32..40)` `quarantined`
   - `[40..48)` `base_cap_max` (default `100`)
   - `[48..56)` `sync_push_ok`
   - `[56..64)` `uptime_s`
   - **Zero-PII Law (`hep_status_zero_pii_ok`):** Public status wire responses and JSON exports MUST carry zero IP addresses and zero secret key material (`has_ip_field == 0 && has_key_field == 0`).

### 3.3 Layered Zero-Log Abuse Shield

- **Volatile RAM-Only `/24` Rate Bucket:** Source `/24` prefix counters live strictly in process RAM with a 24-hour rolling window (`max_prefix = 2` base joins per `/24`) and are NEVER written to disk, logs, state TSVs, or status JSON.
- **Active Base Cap & Peer Table Bound:** New base enrollments are bounded by `max_base = 100` (`hep_rate_ok`), isolating GCP egress costs while preserving the Owner and Express Contributor Reserve; peer table capacity fails closed at `EN_PEER_CAP`.
- **Durable 1-Time Nonce Replay Journal:** Issued challenge nonces are single-use and persisted in `<state>.nonces` (131 KiB) across daemon restarts; any replay (`nonce_seen != 0`) or out-of-window timestamp (`now_s < issued_s || now_s > expires_s`) is refused fail-closed (`HEP_RC_REFUSE_CHAL = 3`).

---

## 4. `OMPR01`, `OMHLV1`, `OMQT01`, and `OMCR01`: CRDT-Ready Atoms & Metered Receipts

All four Halo atoms align `droid_pub` at `[8..40)` and `issuer_pub` / `root_pub` / `exit_pub` at `[40..72)` with 8-byte-aligned 64-byte Ed25519 signatures at the tail.

### 4.1 `OMPR01` Personal Realm Certificate (192 Bytes, Shipped M1 / Track A `d187a5b`)

| Offset | Size | Field |
|---:|---:|---|
| `0` | `6` | `magic = "OMPR01"` |
| `6` | `2` | `version_u8 = 1`, `flags_u8 = 0` |
| `8` | `32` | `droid_pub` |
| `40` | `32` | `root_pub` |
| `72` | `32` | `strand_sha256` |
| `104` | `24` | `rsv` (MUST be `0`) |
| `128` | `64` | `ed25519_sig` over `"OMPR01-REALM-V1" || 0x00 || cert[0..128)` |

### 4.2 `OMHLV1` Turing-Rewarded Halo Lease (192 Bytes, Shipped M1 / Track A `d187a5b`)

| Offset | Size | Field |
|---:|---:|---|
| `0` | `6` | `magic = "OMHLV1"` |
| `6` | `2` | `version_u8 = 1`, `flags_u8 = 0` |
| `8` | `32` | `droid_pub` |
| `40` | `32` | `issuer_pub` |
| `72` | `8` | `issued_u64` (`u64 LE`) |
| `80` | `8` | `expires_u64` (`u64 LE`) |
| `88` | `8` | `turing_ub_u64` (`u64 LE`) |
| `96` | `8` | `quota_mib_u64` (`u64 LE`, MUST equal `5120 + 256 * min(turing_ub/1e6, 1e6)` when active) |
| `104` | `8` | `lane_u64` (`u64 LE`: `1` = Base, `2` = Express) |
| `112` | `8` | `strikes_or_waste_u64` (`u64 LE`) |
| `120` | `8` | `quarantined_u64` (`u64 LE`: `0` or `1`) |
| `128` | `64` | `ed25519_sig` over `"OMHLV1-LEASE-V1" || 0x00 || lease[0..128)` |

### 4.3 `OMQT01` Monotonic Quarantine Atom (176 Bytes, Shipped M2)

| Offset | Size | Field |
|---:|---:|---|
| `0` | `6` | `magic = "OMQT01"` |
| `6` | `1` | `version_u8 = 1` |
| `7` | `1` | `reason_u8` (`1` = 3-strike bad witness, `2` = cryptographic fraud 1-strike slash M3+) |
| `8` | `32` | `droid_pub` |
| `40` | `32` | `issuer_pub` |
| `72` | `8` | `issued_u64` (`u64 LE`) |
| `80` | `32` | `evidence_sha256` (32-byte SHA-256 of offending transcript/witness; zero-filled if N/A) |
| `112` | `64` | `ed25519_sig` over `"OMQT01-QUAR-V1" || 0x00 || quar[0..112)` |

### 4.4 `OMCR01` Signed Halo Consumption Receipt (176 Bytes, Hardening `9859e1b`)

| Offset | Size | Field |
|---:|---:|---|
| `0` | `6` | `magic = "OMCR01"` |
| `6` | `2` | `version_u8 = 1`, `flags_u8 = 0` |
| `8` | `32` | `droid_pub` |
| `40` | `32` | `exit_pub` |
| `72` | `8` | `bytes_in` (`u64 LE`, client -> upstream bytes metered) |
| `80` | `8` | `bytes_out` (`u64 LE`, upstream -> client bytes metered) |
| `88` | `8` | `total_peer_bytes` (`u64 LE`, MUST equal `bytes_in + bytes_out` and `<= quota_bytes`) |
| `96` | `8` | `quota_bytes` (`u64 LE`, effective peer byte ceiling) |
| `104` | `8` | `ts` (`u64 LE`, Unix epoch seconds) |
| `112` | `64` | `ed25519_sig` over `"OMCR01-RCPT-V1" || 0x00 || rcpt[0..112)` |

Verified offline via `omega-halo receipt-verify <exit.pub|hex> <receipt.omcr> [droid.pub|hex]` (exit `0` pass, `61` tamper/invariant failure). Distinct from `omega-immortal`'s `OMCR01` + `om-kernel` logical kernel contract (Section 5.1).

### 4.5 Confluent CRDT Join Semantics & Sync Projection Law

Each `droid_pub` maps to a lattice state `(strikes, turing_ub, lane, issued_s, expires_s, quarantined)` replicated across seeds via hardened Layer 2 `bazinga` (`495a3e5`) `OMZA01` over `OMTN01` and projected atomically into `allow_peers.pub` and `leases.tsv` by `omega-halo-syncd`:

- **Join Semilattice (`join`):**
  - `quarantined_join = max(q_a, q_b)` (`OMQT01` is the top element `⊤` for non-owners; quarantine strictly dominates any lease).
  - `strikes_join = max(strikes_a, strikes_b)` (monotonic non-decreasing).
  - `turing_ub_join = max(ub_a, ub_b)` (capped at `1,000,000,000,000` ub).
  - `join` is commutative, associative, and idempotent, preparing direct multi-master convergence in M3.
- **Sync Projection Law (`hep_sync_project_admit`):**
  - `is_owner == 1` -> ALWAYS admitted (`1`), unconditionally preserving Owner access.
  - `is_owner != 1 && quarantined != 0` -> ALWAYS refused (`0`), regardless of `expires_s` or `lane`.
  - Otherwise admitted (`1`) iff `now_s <= expires_s && (lane == 1 || lane == 2)`.

---

## 5. Canonical Intelligence, Deductive Proof, Science Council & Cross-Vendor Silicon Bindings

`OM_WAIST_V1.1` retires the earlier M2 placeholder `OMMX01` completely and binds directly to the canonical, shipped Pure-OM-2 contracts across the global ecosystem.

### 5.1 `omega-immortal` (`2b4b26e`) & Read-Only `astra-cortex` MCP

| Canonical Contract | Owning Repo / Pin | Role Bound to `OM_WAIST_V1.1` | Status in Halo |
|---|---|---|---|
| **`OMUM01` + `CXNEUR01`** | `omega-immortal` (`2b4b26e`) | Weight-free Universal Mechanism IR: behavioral-equivalence semantic IDs, near-neighbor `distinguishing_witness` counterexamples, 3-arm Meaning-vs-Operator-vs-Syntax factorial probes, and `CXNEUR01` neuron bindings. | Referenced via `MECHANISM_SLOT` (`RESERVED`, wired M3/M6-M7) |
| **`OMPT01`** | `omega-immortal` (`2b4b26e`) | Periodic Table Pattern Capsule covering classes `1..8` (`Recognition`, `Association`, `Binding`, `Memory`, `Reasoning`, `Abstraction`, `Composition`, `Verification`). | Referenced via `MECHANISM_SLOT` (`RESERVED`, wired M3/M6-M7) |
| **`OMIA01`** | `omega-immortal` (`2b4b26e`) | 7-dimension cumulative interference atlas recording successes, partials, nulls, and failures to prevent collateral regression. | Upstream reference (wired M6-M7) |
| **`OMCR01` + `om-kernel`** | `omega-immortal` (`2b4b26e`) | Tiny frozen `< 1,500 LOC` static-arena logical kernel verifying `.omb` proof certificates and `SOUNDNESS_CERT` crumb-ledger bindings (distinct from Halo's `OMCR01-RCPT-V1` exit byte receipt in Section 4.4). | Upstream reference (wired M6-M7) |
| **`OMGN01`** | `omega-immortal` (`2b4b26e`) | Tamper-evident zero-regression promotion ratchet for non-destructive `Omega 1..6` checkpoints. | Upstream reference (wired M6-M7) |
| **`astra-cortex` MCP** | `~/.local/bin/astra-cortex-mcp` (`b9c8673`) | Strictly read-only Pure Seeded `OM-2` query interface over Cortex semantic IDs, distinguishing witnesses, Lean proof hashes, `CXNEUR01` neuron bindings, and manifest integrity. | Read-only custody bridge |

**Strict Custody & Scientific Honesty Boundary:** Raw model weights, private task panels, and live Astra 6.3 workspaces stay strictly private and untouched inside the owner's `OMPR01` Personal Cell. Only explicitly promoted weight-free `OMUM01` / `OMPT01` mechanisms and blinded replication shards enter the global lattice. Cross-architecture synthesis scaling to complex reasoning remains explicitly labeled an open scientific hypothesis until demonstrated by independent Cortex-disconnected replication on unseen problems.

### 5.2 Zero-Axiom Deductive Proofs, `OSC1IR v2`, Science Council & Cross-Vendor GPUs

- **Zero-Lean Deductive Proof Path (`omega-evidentia` v1.0.0 `f85e148`):** Pure-OM-2 `OMEV01` zero-axiom deductive kernel (`evidentia_kernel`, strict positivity, large-elimination guards, zero dataset/network I/O) + 3-axis empirical certificate engine (`evidentia_cert`) + `LEAN_SEVERANCE`. Halo dual-verifies policy and lattice invariants with `OMEV01` + Lean 4.36.0 in M3-M5 and targets zero-Lean self-verification (`PATH=/usr/bin:/bin`) in M7.
- **Fail-Closed `OSC1IR v2` (`omega-inspector` `904ef25`):** Targets `OSC1IR v2` (`version=10`) with 28-byte contract lifting, fail-closed `PR_ERR_IR = 4` refusal on unhandled opcodes, `@pure` Lean proofs, and `672 B` `OMSC01` capsules (`32 + 10 * 64`).
- **6-Droid Science Council (`omega-droids` `752d817`):** Autonomous Pure-OM-2 science council (`sci_bio`, `sci_evidentia`, `sci_adversary`, and sibling droids) emitting verifiable `OMBN01` / `OMSW01` work shards in M2+/M6.
- **Cross-Vendor Pure-OM-2 GPU Fabric (`omega-mv` `fc2ce4982`, `18bb4b14f`):** M3 personal `OMPR01` inference wormholes and M6 `OMRC01`-gated `oh-infer` / `OMSW01` compute dispatch target Zero-CUDA Pure-OM-2 silicon across **NVIDIA Blackwell GB10** (`q36-35b`), **NVIDIA Hopper H100 `sm_90`** (`Qwen3.8-27B-FP8`, `omega-serve-nv`), **AMD Instinct MI300X / MI325X** (`omega-serve-amd`), Apple Silicon, and `Omega 1..6` checkpoints (GPU execution in Halo M1-M2.5: `verdict: NOT_RUN`, `XID_DELTA=0`).

---

## 6. `halo.waist.tsv`: Declarative Organ Manifest Format

Any Omega or AIEN repository attaches to `OM_WAIST_V1` / `OM_WAIST_V1.1` without rewriting its internals by placing a declarative `halo.waist.tsv` manifest at its repository root.

### 6.1 Exact Grammar & Validation Contract (`omega-halo waist-check`)

1. **Line 1 Magic Header:** MUST equal `# OM_WAIST_V1` (retained for deterministic `omega-halo waist-check` compatibility).
2. **Comments & Blank Lines:** Additional lines beginning with `#` or empty lines are skipped.
3. **Column Header Row:** The first non-comment, non-blank line MUST be the exact 9 tab-separated columns:
   ```text
   organ_id	contract_kind	role	hash_alg	crypto_suite	carrier_id	source_path	ir_or_bin_path	status
   ```
4. **Data Rows (at least 1 required, including at least 1 `MECHANISM_SLOT` row):** Every subsequent non-comment, non-blank line MUST contain exactly 9 non-empty tab-separated fields:
   - `organ_id`: unique dotted organ identifier (e.g. `halo.enroll_policy`, `halo.mechanism_omum01`, `halo.mechanism_ompt01`).
   - `contract_kind`: one of `COMPUTE_IR`, `CONFLUENT_MEM`, `CELL_WALL`, `AGILE_ENVELOPE`, `MECHANISM_SLOT`.
   - `role`: lowercase role slug.
   - `hash_alg`, `crypto_suite`, `carrier_id`: decimal `u16` values satisfying `hep_envelope_ok(hash_alg, crypto_suite, carrier_id) == 1` (`1`, `1`, `1` in M2/M2.5).
   - `source_path`: repo-relative source or spec path.
   - `ir_or_bin_path`: repo-relative canonical `.oir` artifact, compiled binary path, external canonical contract reference (e.g. `omega-immortal:OMUM01`), or `RESERVED`.
   - `status`: `ACTIVE` or `RESERVED`.
5. **Zero-PII / Zero-IP Hygiene:** `halo.waist.tsv` MUST NOT contain raw IPv4 quads or private key material.

---

## 7. Canonical Policy Core (`src/halo_enroll_policy.om`), OSC1IR Binding & Audit Floor

`src/halo_enroll_policy.om` implements all M2 admission, anti-Sybil, Dual-Tier Turing promotion, monotonic quarantine projection, and zero-PII gates in pure Seeded OM-2 with `<= 6` parameters per function and `0` `omega-inspector --strict` hazards (`max_regs = 9`, `reg_warn = 0`):

- **Globals:**
  - `global hep_peer ulong 2`: `[0]=cur_strikes`, `[1]=cur_ub`
  - `global hep_out ulong 5`: `[0]=next_strikes`, `[1]=next_ub`, `[2]=lane`, `[3]=quota_mib`, `[4]=quarantined`
- **Functions (11 total, `fn 0..10` in canonical `OSC1IR`):**
  - `fn 0`: `hep_peer_set(cur_strikes: ulong, cur_ub: ulong) -> void`
  - `fn 1`: `hep_write_out(next_strikes: ulong, next_ub: ulong, lane: ulong, quota_mib: ulong, quarantined: ulong) -> void`
  - `fn 2`: `hep_turing_add_cap(cur_ub: ulong, delta_ub: ulong) -> ulong`
  - `fn 3`: `hep_daily_quota_mib(turing_ub: ulong, quarantined: ulong) -> ulong`
  - `fn 4`: `hep_envelope_ok(hash_alg: ulong, crypto_suite: ulong, carrier_id: ulong) -> ulong`
  - `fn 5`: `hep_challenge_ok(now_s: ulong, issued_s: ulong, expires_s: ulong, nonce_seen: ulong) -> ulong`
  - `fn 6`: `hep_rate_ok(prefix_count: ulong, active_base: ulong, max_prefix: ulong, max_base: ulong) -> ulong`
  - `fn 7`: `hep_eval_witness(cur_strikes: ulong, cur_ub: ulong, wit_ok: ulong, omrc_ok: ulong, delta_ub: ulong) -> ulong`
  - `fn 8`: `hep_eval_submit(env_ok: ulong, chal_ok: ulong, rate_ok: ulong, wit_ok: ulong, omrc_ok: ulong, delta_ub: ulong) -> ulong`
  - `fn 9`: `hep_sync_project_admit(is_owner: ulong, quarantined: ulong, now_s: ulong, expires_s: ulong, lane: ulong) -> ulong`
  - `fn 10`: `hep_status_zero_pii_ok(has_ip_field: ulong, has_key_field: ulong) -> ulong`
- **Verified Canonical `OSC1IR` Artifacts (`ng front-ir` + `ngcheck ACCEPT`):**
  - `artifacts/halo_enroll_policy.oir`: `SHA-256 0c6db1cdbfdcae793e179e3d745f597ebc807447406ce615e15f921f9394ef68` (`fns=12 blocks=96 ops=279`)
  - `artifacts/halo_enroll_oracle.oir`: `SHA-256 e618b54c7bf7b20255c3c4f49a477c78a6a06698228d1011c4c0caa9bc0c9b03` (`fns=20 blocks=398 ops=1427`, `156/160` binary IR mutants killed; remaining `4` are mathematically equivalent clamp/boundary mutations).
- **Mandatory Formal Proof & Hardware Audit Floor (`proofs/HaloPolicyLaw.lean` + `proofs/HaloEnrollmentLaw.lean`):**
  - Verified in Lean 4.36.0 (`-DwarningAsError=true`): `72/72` declarations (`29/29` in `HaloPolicyLaw.lean` + `43/43` in `HaloEnrollmentLaw.lean`), `sorry_count: 0`, `native_decide_count: 0`, `#print axioms`: `axioms: [propext, Classical.choice, Quot.sound]` (or `[]`), and `broken_model_controls` (`18/18` refuted including replay bypass, base-cap overflow, quarantine projection leak, unverified Express promotion, unsupported agile suite acceptance, and consumption metering violations).
  - Cross-vendor GPU inference/compute hooks (`GB10`, `H100 sm_90`, `MI300X`/`MI325X`) are spec bindings only in M2/M2.5 (`verdict: NOT_RUN`, `XID_DELTA=0`).
