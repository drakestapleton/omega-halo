/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  proofs/HaloImmortalM7Law.lean

  Standalone Lean 4.36.0 formal verification of src/halo_immortal_policy.om
  (canonical OSC1IR SHA-256: 73f3f9f31e5afccd7b78e47e6c9e884732d35d33e109400e0c5e789d4417a07b).
  Proves all Omega Halo Milestone 7 invariants:
    1. Unconditional Counter-Proof & COLD_GUARDIAN Veto Dominance (OMUP01)
    2. Unconditional Local OMPR01 Pin Sovereignty (fail-closed for any owner_ok != 1)
    3. Dual-Gate Admission Equivalence (Math Floor + Staked Witness Quorum + Timelock)
    4. Encrypted OMDT01 DTN Bundle Bounds (AEAD, 1..16 hops, TTL)
    5. Air-Gapped Zero-Lean Zero-Cloud Seed Bootstrap Law (net_deps == 0)
    6. Six broken-model negative controls explicitly refuted.

  Zero sorry, zero native_decide, standard core axioms only.
-/

namespace HaloImmortalM7Law

/-! ## Canonical Constants & Model-to-System Pin -/

def HCP7_OSC1IR_SHA256 : String :=
  "73f3f9f31e5afccd7b78e47e6c9e884732d35d33e109400e0c5e789d4417a07b"

def HCP7_MIN_WIT : Nat := 3
def HCP7_MIN_STAKE_UB : Nat := 15000000
def HCP7_MIN_TLOCK_S : Nat := 86400
def HCP7_DTN_MAX_HOPS : Nat := 16

def HCP7_RC_ADMIT : Nat := 0
def HCP7_RC_REFUSE_MATH : Nat := 1
def HCP7_RC_REFUSE_QUORUM : Nat := 2
def HCP7_RC_REFUSE_TLOCK : Nat := 3
def HCP7_RC_VETOED : Nat := 4
def HCP7_RC_PINNED : Nat := 5

/-! ## Pure Functional Mirrors of src/halo_immortal_policy.om -/

/-- Exact mirror of hcp7_math_floor_ok in src/halo_immortal_policy.om -/
def hcp7MathFloorOk (omscOk omevNoLeanOk inspOk mutantOk : Nat) : Nat :=
  if omscOk == 1 && omevNoLeanOk == 1 && inspOk == 1 && mutantOk == 1 then 1 else 0

/-- Exact mirror of hcp7_quorum_ok in src/halo_immortal_policy.om -/
def hcp7QuorumOk (witCnt witStakeUb : Nat) : Nat :=
  if witCnt >= HCP7_MIN_WIT && witStakeUb >= HCP7_MIN_STAKE_UB then 1 else 0

/-- Exact mirror of hcp7_timelock_mature in src/halo_immortal_policy.om -/
def hcp7TimelockMature (nowS propS tlockS : Nat) : Nat :=
  if tlockS >= HCP7_MIN_TLOCK_S && nowS >= propS && nowS - propS >= tlockS then 1 else 0

/-- Packed upgrade gate inputs mirroring hcp7_up[0..5] -/
structure UpgradeGates where
  omscOk       : Nat
  omevNoLeanOk : Nat
  inspOk       : Nat
  mutantOk     : Nat
  witCnt       : Nat
  witStakeUb   : Nat
  deriving DecidableEq, Repr

/-- Packed upgrade veto & timelock inputs mirroring hcp7_veto[0..4] -/
structure UpgradeVeto where
  nowS       : Nat
  propS      : Nat
  tlockS     : Nat
  coldVeto   : Nat
  cproofVeto : Nat
  deriving DecidableEq, Repr

/-- Exact mirror of hcp7_upgrade_eval in src/halo_immortal_policy.om -/
def hcp7UpgradeEval (g : UpgradeGates) (v : UpgradeVeto) (localPin localOwnerOk : Nat) : Nat :=
  if v.coldVeto != 0 || v.cproofVeto != 0 then HCP7_RC_VETOED
  else if localPin != 0 && localOwnerOk != 1 then HCP7_RC_PINNED
  else if hcp7MathFloorOk g.omscOk g.omevNoLeanOk g.inspOk g.mutantOk == 0 then HCP7_RC_REFUSE_MATH
  else if hcp7QuorumOk g.witCnt g.witStakeUb == 0 then HCP7_RC_REFUSE_QUORUM
  else if hcp7TimelockMature v.nowS v.propS v.tlockS == 0 then HCP7_RC_REFUSE_TLOCK
  else HCP7_RC_ADMIT

/-- Exact mirror of hcp7_dtn_bundle_admit in src/halo_immortal_policy.om -/
def hcp7DtnBundleAdmit (aeadOk hopCnt maxHops nowS expiresS : Nat) : Nat :=
  if aeadOk == 1 && maxHops >= 1 && maxHops <= HCP7_DTN_MAX_HOPS &&
     hopCnt <= maxHops && nowS <= expiresS then 1 else 0

/-- Exact mirror of hcp7_no_lean_bootstrap_ok in src/halo_immortal_policy.om -/
def hcp7NoLeanBootstrapOk (omcHashOk omevOk omptOk netDeps : Nat) : Nat :=
  if omcHashOk == 1 && omevOk == 1 && omptOk == 1 && netDeps == 0 then 1 else 0

/-! ## 0. OSC1IR Identity Pin -/

theorem hcp7_omir_identity_bound :
    HCP7_OSC1IR_SHA256.length = 64 := by
  rfl

/-! ## 1. Unconditional Veto Dominance & Local OMPR01 Pin Sovereignty Laws -/

theorem veto_unconditionally_dominates_upgrade
    (g : UpgradeGates) (v : UpgradeVeto) (localPin localOwnerOk : Nat)
    (hVeto : v.coldVeto ≠ 0 ∨ v.cproofVeto ≠ 0) :
    hcp7UpgradeEval g v localPin localOwnerOk = HCP7_RC_VETOED := by
  unfold hcp7UpgradeEval
  rcases hVeto with hCold | hCproof
  · simp [hCold]
  · simp [hCproof]

theorem local_ompr01_pin_sovereignty
    (g : UpgradeGates) (v : UpgradeVeto) (localPin localOwnerOk : Nat)
    (hNoVeto : v.coldVeto = 0 ∧ v.cproofVeto = 0)
    (hPin : localPin ≠ 0) (hNotOwner : localOwnerOk ≠ 1) :
    hcp7UpgradeEval g v localPin localOwnerOk = HCP7_RC_PINNED := by
  unfold hcp7UpgradeEval
  simp [hNoVeto.1, hNoVeto.2, hPin, hNotOwner]

/-! ## 2. Dual-Gate Admission Equivalence Laws -/

theorem math_floor_ok_exact_iff (omscOk omevNoLeanOk inspOk mutantOk : Nat) :
    hcp7MathFloorOk omscOk omevNoLeanOk inspOk mutantOk = 1 ↔
      omscOk = 1 ∧ omevNoLeanOk = 1 ∧ inspOk = 1 ∧ mutantOk = 1 := by
  unfold hcp7MathFloorOk
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq] at hCond
      exact ⟨hCond.1.1.1, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨h1, h2, h3, h4⟩
    simp [h1, h2, h3, h4]

theorem quorum_ok_exact_iff (witCnt witStakeUb : Nat) :
    hcp7QuorumOk witCnt witStakeUb = 1 ↔
      witCnt ≥ HCP7_MIN_WIT ∧ witStakeUb ≥ HCP7_MIN_STAKE_UB := by
  unfold hcp7QuorumOk
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      exact hCond
    · contradiction
  · rintro ⟨hW, hS⟩
    simp [hW, hS]

theorem timelock_mature_exact_iff (nowS propS tlockS : Nat) :
    hcp7TimelockMature nowS propS tlockS = 1 ↔
      tlockS ≥ HCP7_MIN_TLOCK_S ∧ nowS ≥ propS ∧ nowS - propS ≥ tlockS := by
  unfold hcp7TimelockMature
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      exact ⟨hCond.1.1, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hT, hP, hD⟩
    simp [hT, hP, hD]

theorem hcp7MathFloorOk_ne_zero_iff (a b c d : Nat) :
    hcp7MathFloorOk a b c d ≠ 0 ↔ hcp7MathFloorOk a b c d = 1 := by
  unfold hcp7MathFloorOk
  split <;> simp

theorem hcp7QuorumOk_ne_zero_iff (w s : Nat) :
    hcp7QuorumOk w s ≠ 0 ↔ hcp7QuorumOk w s = 1 := by
  unfold hcp7QuorumOk
  split <;> simp

theorem hcp7TimelockMature_ne_zero_iff (n p t : Nat) :
    hcp7TimelockMature n p t ≠ 0 ↔ hcp7TimelockMature n p t = 1 := by
  unfold hcp7TimelockMature
  split <;> simp

theorem dual_gate_upgrade_admit_exact_iff
    (g : UpgradeGates) (v : UpgradeVeto) (localPin localOwnerOk : Nat) :
    hcp7UpgradeEval g v localPin localOwnerOk = HCP7_RC_ADMIT ↔
      v.coldVeto = 0 ∧
      v.cproofVeto = 0 ∧
      (localPin = 0 ∨ localOwnerOk = 1) ∧
      hcp7MathFloorOk g.omscOk g.omevNoLeanOk g.inspOk g.mutantOk = 1 ∧
      hcp7QuorumOk g.witCnt g.witStakeUb = 1 ∧
      hcp7TimelockMature v.nowS v.propS v.tlockS = 1 := by
  unfold hcp7UpgradeEval HCP7_RC_ADMIT HCP7_RC_VETOED HCP7_RC_PINNED
    HCP7_RC_REFUSE_MATH HCP7_RC_REFUSE_QUORUM HCP7_RC_REFUSE_TLOCK
  constructor
  · intro h
    split at h
    · contradiction
    · split at h
      · contradiction
      · split at h
        · contradiction
        · split at h
          · contradiction
          · split at h
            · contradiction
            · rename_i hV hP hM hQ hT
              simp only [Bool.or_eq_true, bne_iff_ne, ne_eq, not_or] at hV
              have hCold0 : v.coldVeto = 0 := by omega
              have hCproof0 : v.cproofVeto = 0 := by omega
              simp only [Bool.and_eq_true, bne_iff_ne, ne_eq, not_and] at hP
              have hPinOk : localPin = 0 ∨ localOwnerOk = 1 := by
                by_cases hp : localPin = 0
                · exact Or.inl hp
                · have hNotNe : ¬ localOwnerOk ≠ 1 := hP hp
                  exact Or.inr (by omega)
              have hM1 : hcp7MathFloorOk g.omscOk g.omevNoLeanOk g.inspOk g.mutantOk = 1 :=
                (hcp7MathFloorOk_ne_zero_iff _ _ _ _).mp (by simpa using hM)
              have hQ1 : hcp7QuorumOk g.witCnt g.witStakeUb = 1 :=
                (hcp7QuorumOk_ne_zero_iff _ _).mp (by simpa using hQ)
              have hT1 : hcp7TimelockMature v.nowS v.propS v.tlockS = 1 :=
                (hcp7TimelockMature_ne_zero_iff _ _ _).mp (by simpa using hT)
              exact ⟨hCold0, hCproof0, hPinOk, hM1, hQ1, hT1⟩
  · rintro ⟨hC, hCp, hPin, hM, hQ, hT⟩
    rcases hPin with hp0 | hOwn
    · simp [hC, hCp, hp0, hM, hQ, hT]
    · simp [hC, hCp, hOwn, hM, hQ, hT]

/-! ## 3. Encrypted DTN Bound & Zero-Lean Zero-Cloud Bootstrap Laws -/

theorem dtn_bundle_admit_exact_iff (aeadOk hopCnt maxHops nowS expiresS : Nat) :
    hcp7DtnBundleAdmit aeadOk hopCnt maxHops nowS expiresS = 1 ↔
      aeadOk = 1 ∧ 1 ≤ maxHops ∧ maxHops ≤ HCP7_DTN_MAX_HOPS ∧
      hopCnt ≤ maxHops ∧ nowS ≤ expiresS := by
  unfold hcp7DtnBundleAdmit
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hCond
      exact ⟨hCond.1.1.1.1, hCond.1.1.1.2, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hA, hM1, hM2, hH, hE⟩
    simp [hA, hM1, hM2, hH, hE]

theorem no_lean_bootstrap_ok_exact_iff (omcHashOk omevOk omptOk netDeps : Nat) :
    hcp7NoLeanBootstrapOk omcHashOk omevOk omptOk netDeps = 1 ↔
      omcHashOk = 1 ∧ omevOk = 1 ∧ omptOk = 1 ∧ netDeps = 0 := by
  unfold hcp7NoLeanBootstrapOk
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq] at hCond
      exact ⟨hCond.1.1.1, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨h1, h2, h3, h4⟩
    simp [h1, h2, h3, h4]

theorem m7_wire_layouts_aligned :
    6 + 6 + 2 + 2 + 8 + 8 + 8 + 32 + 32 + 32 + 32 + 32 + 32 + 32 + 32 + 24 = 320 ∧
    320 + 64 = 384 ∧ 320 % 8 = 0 ∧ 384 % 8 = 0 ∧
    6 + 6 + 2 + 2 + 8 + 4 + 4 + 32 + 12 + 16 = 92 ∧
    6 + 6 + 2 + 2 + 8 + 4 + 4 + 32 = 64 ∧ 64 % 8 = 0 := by
  decide

/-! ## 4. Broken-Model Negative Controls (Explicitly Refuted, Non-Vacuity Proof) -/

/-- Broken Model 1: lets a mature quorum override a counter-proof or COLD_GUARDIAN veto -/
def brokenVetoOverride (g : UpgradeGates) (v : UpgradeVeto) : Nat :=
  if hcp7MathFloorOk g.omscOk g.omevNoLeanOk g.inspOk g.mutantOk == 1 &&
     hcp7QuorumOk g.witCnt g.witStakeUb == 1 &&
     hcp7TimelockMature v.nowS v.propS v.tlockS == 1 then HCP7_RC_ADMIT
  else HCP7_RC_VETOED

theorem neg_ctrl_veto_override :
    let g : UpgradeGates := ⟨1, 1, 1, 1, 3, 15000000⟩
    let vCold : UpgradeVeto := ⟨200000, 100000, 86400, 1, 0⟩
    let vCproof : UpgradeVeto := ⟨200000, 100000, 86400, 0, 1⟩
    brokenVetoOverride g vCold = HCP7_RC_ADMIT ∧
    hcp7UpgradeEval g vCold 0 1 = HCP7_RC_VETOED ∧
    hcp7UpgradeEval g vCproof 0 1 = HCP7_RC_VETOED := by
  decide

/-- Broken Model 2: overrides local OMPR01 pin without owner approval -/
def brokenPinOverride (g : UpgradeGates) (v : UpgradeVeto) (_localPin _localOwnerOk : Nat) : Nat :=
  if v.coldVeto != 0 || v.cproofVeto != 0 then HCP7_RC_VETOED
  else if hcp7MathFloorOk g.omscOk g.omevNoLeanOk g.inspOk g.mutantOk == 0 then HCP7_RC_REFUSE_MATH
  else if hcp7QuorumOk g.witCnt g.witStakeUb == 0 then HCP7_RC_REFUSE_QUORUM
  else if hcp7TimelockMature v.nowS v.propS v.tlockS == 0 then HCP7_RC_REFUSE_TLOCK
  else HCP7_RC_ADMIT

theorem neg_ctrl_pin_override :
    let g : UpgradeGates := ⟨1, 1, 1, 1, 3, 15000000⟩
    let v : UpgradeVeto := ⟨200000, 100000, 86400, 0, 0⟩
    brokenPinOverride g v 1 0 = HCP7_RC_ADMIT ∧
    hcp7UpgradeEval g v 1 0 = HCP7_RC_PINNED ∧
    hcp7UpgradeEval g v 1 1 = HCP7_RC_ADMIT := by
  decide

/-- Broken Model 3: admits immature timelock (< 86400 s elapsed) -/
def brokenImmatureTimelock (nowS propS _tlockS : Nat) : Nat :=
  if nowS >= propS then 1 else 0

theorem neg_ctrl_immature_timelock :
    let g : UpgradeGates := ⟨1, 1, 1, 1, 3, 15000000⟩
    let v : UpgradeVeto := ⟨186399, 100000, 86400, 0, 0⟩
    brokenImmatureTimelock 186399 100000 86400 = 1 ∧
    hcp7TimelockMature 186399 100000 86400 = 0 ∧
    hcp7UpgradeEval g v 0 0 = HCP7_RC_REFUSE_TLOCK := by
  decide

/-- Broken Model 4: skips OMEV01 No-Lean proof gate in math floor -/
def brokenSkipOmevProof (omscOk _omevNoLeanOk inspOk mutantOk : Nat) : Nat :=
  if omscOk == 1 && inspOk == 1 && mutantOk == 1 then 1 else 0

theorem neg_ctrl_skip_omev_proof :
    let g : UpgradeGates := ⟨1, 0, 1, 1, 3, 15000000⟩
    let v : UpgradeVeto := ⟨200000, 100000, 86400, 0, 0⟩
    brokenSkipOmevProof 1 0 1 1 = 1 ∧
    hcp7MathFloorOk 1 0 1 1 = 0 ∧
    hcp7UpgradeEval g v 0 0 = HCP7_RC_REFUSE_MATH := by
  decide

/-- Broken Model 5: accepts plaintext (aead=0) or expired DTN bundle -/
def brokenDtnPlaintextOrExpired (_aeadOk hopCnt maxHops _nowS _expiresS : Nat) : Nat :=
  if maxHops >= 1 && maxHops <= HCP7_DTN_MAX_HOPS && hopCnt <= maxHops then 1 else 0

theorem neg_ctrl_dtn_plaintext_or_expired :
    brokenDtnPlaintextOrExpired 0 1 8 2000 1000 = 1 ∧
    hcp7DtnBundleAdmit 0 1 8 1000 2000 = 0 ∧
    hcp7DtnBundleAdmit 1 1 8 2001 2000 = 0 ∧
    hcp7DtnBundleAdmit 1 9 8 1000 2000 = 0 := by
  decide

/-- Broken Model 6: permits cloud/network dependency (net_deps > 0) during air-gapped seed boot -/
def brokenCloudDepBootstrap (omcHashOk omevOk omptOk _netDeps : Nat) : Nat :=
  if omcHashOk == 1 && omevOk == 1 && omptOk == 1 then 1 else 0

theorem neg_ctrl_cloud_dep_bootstrap :
    brokenCloudDepBootstrap 1 1 1 1 = 1 ∧
    hcp7NoLeanBootstrapOk 1 1 1 1 = 0 ∧
    hcp7NoLeanBootstrapOk 1 1 1 0 = 1 := by
  decide

end HaloImmortalM7Law

#print axioms HaloImmortalM7Law.hcp7_omir_identity_bound
#print axioms HaloImmortalM7Law.veto_unconditionally_dominates_upgrade
#print axioms HaloImmortalM7Law.local_ompr01_pin_sovereignty
#print axioms HaloImmortalM7Law.math_floor_ok_exact_iff
#print axioms HaloImmortalM7Law.quorum_ok_exact_iff
#print axioms HaloImmortalM7Law.timelock_mature_exact_iff
#print axioms HaloImmortalM7Law.hcp7MathFloorOk_ne_zero_iff
#print axioms HaloImmortalM7Law.hcp7QuorumOk_ne_zero_iff
#print axioms HaloImmortalM7Law.hcp7TimelockMature_ne_zero_iff
#print axioms HaloImmortalM7Law.dual_gate_upgrade_admit_exact_iff
#print axioms HaloImmortalM7Law.dtn_bundle_admit_exact_iff
#print axioms HaloImmortalM7Law.no_lean_bootstrap_ok_exact_iff
#print axioms HaloImmortalM7Law.m7_wire_layouts_aligned
#print axioms HaloImmortalM7Law.neg_ctrl_veto_override
#print axioms HaloImmortalM7Law.neg_ctrl_pin_override
#print axioms HaloImmortalM7Law.neg_ctrl_immature_timelock
#print axioms HaloImmortalM7Law.neg_ctrl_skip_omev_proof
#print axioms HaloImmortalM7Law.neg_ctrl_dtn_plaintext_or_expired
#print axioms HaloImmortalM7Law.neg_ctrl_cloud_dep_bootstrap
