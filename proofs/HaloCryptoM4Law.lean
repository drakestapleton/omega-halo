/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  proofs/HaloCryptoM4Law.lean

  Standalone Lean 4.36.0 formal verification of src/halo_crypto_policy.om
  (canonical OSC1IR SHA-256: 44e8207b313c20bd92a4e8c53ef0bcc1d826125b7c75e144940cae55bcced627).
  Proves all Omega Halo Milestone 4 invariants:
    1. Agile Hash & Suite Anti-Downgrade Laws (Classic -> PQ Hybrid -> PQ+ZK)
    2. OMDH01 Dual-Hash Lineage Bridge Law (SHA-256 -> SHA3-256, 192 B aligned)
    3. F_{p^2} Goldilocks ZK-STARK Soundness Floor (ext_deg >= 2, queries*blowup_log2 >= 200
       -> conjectured 128-bit cap, proven Johnson >= 100 bits)
    4. Blind Nullifier Double-Spend & Slash Refusal Law (OMZK01)
    5. Six broken-model negative controls explicitly refuted.

  Zero sorry, zero native_decide, standard core axioms only.
-/

namespace HaloCryptoM4Law

/-! ## Canonical Constants & Model-to-System Pin -/

def HKP_OSC1IR_SHA256 : String :=
  "44e8207b313c20bd92a4e8c53ef0bcc1d826125b7c75e144940cae55bcced627"

def HKP_HASH_SHA256 : Nat := 1
def HKP_HASH_SHA3_256 : Nat := 2

def HKP_SUITE_CLASSIC_V1 : Nat := 1
def HKP_SUITE_HYBRID_PQ_V2 : Nat := 2
def HKP_SUITE_BLIND_ZK_V3 : Nat := 3

def HKP_ZK_MIN_EXT_DEG : Nat := 2
def HKP_ZK_MIN_FIELD_BITS : Nat := 64
def HKP_ZK_MIN_BLOWUP_LOG2 : Nat := 3
def HKP_ZK_MAX_BLOWUP_LOG2 : Nat := 8
def HKP_ZK_MAX_QUERIES : Nat := 1024
def HKP_ZK_MIN_RAW_QUERY_BITS : Nat := 200
def HKP_ZK_MIN_CONJ_BITS : Nat := 128
def HKP_ZK_MIN_JOHNSON_BITS : Nat := 100

/-! ## Pure Functional Mirrors of src/halo_crypto_policy.om -/

/-- Exact mirror of hkp_hash_alg_ok in src/halo_crypto_policy.om -/
def hkpHashAlgOk (hashAlg : Nat) : Nat :=
  if hashAlg == HKP_HASH_SHA256 || hashAlg == HKP_HASH_SHA3_256 then 1 else 0

/-- Exact mirror of hkp_suite_ok in src/halo_crypto_policy.om -/
def hkpSuiteOk (suite : Nat) : Nat :=
  if suite >= HKP_SUITE_CLASSIC_V1 && suite <= HKP_SUITE_BLIND_ZK_V3 then 1 else 0

/-- Exact mirror of hkp_suite_upgrade_ok in src/halo_crypto_policy.om -/
def hkpSuiteUpgradeOk (oldSuite newSuite : Nat) : Nat :=
  if hkpSuiteOk oldSuite == 1 && hkpSuiteOk newSuite == 1 && newSuite >= oldSuite then 1 else 0

/-- Exact mirror of hkp_dual_hash_bridge_ok in src/halo_crypto_policy.om -/
def hkpDualHashBridgeOk (oldAlg newAlg prevMatch sigOk : Nat) : Nat :=
  if oldAlg == HKP_HASH_SHA256 && newAlg == HKP_HASH_SHA3_256 &&
     prevMatch == 1 && sigOk == 1 then 1 else 0

/-- Exact mirror of hkp_zk_soundness_ok in src/halo_crypto_policy.om -/
def hkpZkSoundnessOk (extDeg fieldBits blowupLog2 queries : Nat) : Nat :=
  if extDeg >= HKP_ZK_MIN_EXT_DEG &&
     fieldBits >= HKP_ZK_MIN_FIELD_BITS &&
     blowupLog2 >= HKP_ZK_MIN_BLOWUP_LOG2 &&
     blowupLog2 <= HKP_ZK_MAX_BLOWUP_LOG2 &&
     queries <= HKP_ZK_MAX_QUERIES &&
     queries * blowupLog2 >= HKP_ZK_MIN_RAW_QUERY_BITS then 1 else 0

/-- Exact mirror of hkp_blind_nullifier_admit in src/halo_crypto_policy.om -/
def hkpBlindNullifierAdmit
    (starkOk rootMatch notSlashed nullifierSeen epochOk : Nat) : Nat :=
  if starkOk == 1 && rootMatch == 1 && notSlashed == 1 &&
     nullifierSeen == 0 && epochOk == 1 then 1 else 0

/-! ## 0. OSC1IR Identity Pin -/

theorem hkp_omir_identity_bound :
    HKP_OSC1IR_SHA256.length = 64 := by
  rfl

/-! ## 1. Agile Hash & Suite Anti-Downgrade Laws -/

theorem hash_alg_ok_exact_iff (hashAlg : Nat) :
    hkpHashAlgOk hashAlg = 1 ↔ hashAlg = 1 ∨ hashAlg = 2 := by
  unfold hkpHashAlgOk HKP_HASH_SHA256 HKP_HASH_SHA3_256
  by_cases h1 : hashAlg = 1
  · simp [h1]
  · by_cases h2 : hashAlg = 2
    · simp [h2]
    · simp [h1, h2]

theorem suite_ok_exact_iff (suite : Nat) :
    hkpSuiteOk suite = 1 ↔ 1 ≤ suite ∧ suite ≤ 3 := by
  unfold hkpSuiteOk HKP_SUITE_CLASSIC_V1 HKP_SUITE_BLIND_ZK_V3
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      exact hCond
    · contradiction
  · rintro ⟨hL, hU⟩
    simp [hL, hU]

theorem suite_upgrade_ok_exact_iff (oldSuite newSuite : Nat) :
    hkpSuiteUpgradeOk oldSuite newSuite = 1 ↔
      hkpSuiteOk oldSuite = 1 ∧ hkpSuiteOk newSuite = 1 ∧ oldSuite ≤ newSuite := by
  unfold hkpSuiteUpgradeOk
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hCond
      exact ⟨hCond.1.1, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hO, hN, hLe⟩
    simp [hO, hN, hLe]

theorem pq_downgrade_universally_refused (oldSuite newSuite : Nat)
    (hDown : newSuite < oldSuite) :
    hkpSuiteUpgradeOk oldSuite newSuite = 0 := by
  unfold hkpSuiteUpgradeOk
  have hNotGe : ¬ newSuite ≥ oldSuite := Nat.not_le.mpr hDown
  simp [hNotGe]

theorem pq_concrete_downgrades_refused :
    hkpSuiteUpgradeOk 2 1 = 0 ∧
    hkpSuiteUpgradeOk 3 2 = 0 ∧
    hkpSuiteUpgradeOk 3 1 = 0 ∧
    hkpSuiteUpgradeOk 1 2 = 1 ∧
    hkpSuiteUpgradeOk 2 3 = 1 ∧
    hkpSuiteUpgradeOk 1 3 = 1 ∧
    hkpSuiteUpgradeOk 0 1 = 0 ∧
    hkpSuiteUpgradeOk 3 4 = 0 := by
  decide

theorem suite_upgrade_reflexive (s : Nat) (hOk : hkpSuiteOk s = 1) :
    hkpSuiteUpgradeOk s s = 1 :=
  (suite_upgrade_ok_exact_iff s s).mpr ⟨hOk, hOk, Nat.le_refl s⟩

theorem suite_upgrade_transitive (a b c : Nat)
    (hAB : hkpSuiteUpgradeOk a b = 1) (hBC : hkpSuiteUpgradeOk b c = 1) :
    hkpSuiteUpgradeOk a c = 1 := by
  have ⟨hA, _, hLe1⟩ := (suite_upgrade_ok_exact_iff a b).mp hAB
  have ⟨_, hC, hLe2⟩ := (suite_upgrade_ok_exact_iff b c).mp hBC
  exact (suite_upgrade_ok_exact_iff a c).mpr ⟨hA, hC, Nat.le_trans hLe1 hLe2⟩

/-! ## 2. Dual-Hash Lineage Bridge Law (OMDH01) -/

theorem dual_hash_bridge_ok_exact_iff (oldAlg newAlg prevMatch sigOk : Nat) :
    hkpDualHashBridgeOk oldAlg newAlg prevMatch sigOk = 1 ↔
      oldAlg = 1 ∧ newAlg = 2 ∧ prevMatch = 1 ∧ sigOk = 1 := by
  unfold hkpDualHashBridgeOk HKP_HASH_SHA256 HKP_HASH_SHA3_256
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq] at hCond
      exact ⟨hCond.1.1.1, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hO, hN, hP, hS⟩
    simp [hO, hN, hP, hS]

theorem dual_hash_bridge_rejects_invalid
    (oldAlg newAlg prevMatch sigOk : Nat)
    (hBad : oldAlg ≠ 1 ∨ newAlg ≠ 2 ∨ prevMatch ≠ 1 ∨ sigOk ≠ 1) :
    hkpDualHashBridgeOk oldAlg newAlg prevMatch sigOk = 0 := by
  unfold hkpDualHashBridgeOk HKP_HASH_SHA256 HKP_HASH_SHA3_256
  rcases hBad with hO | hN | hP | hS
  · simp [hO]
  · simp [hN]
  · simp [hP]
  · simp [hS]

theorem omdh01_192_layout_aligned :
    6 + 2 + 2 + 2 + 4 + 32 + 32 + 8 + 32 + 8 = 128 ∧
    128 + 64 = 192 ∧
    128 % 8 = 0 ∧ 192 % 8 = 0 := by
  decide

/-! ## 3. F_{p^2} Goldilocks ZK-STARK Soundness Floor Laws (2026-11-28 Audit Standard) -/

theorem zk_soundness_ok_exact_iff (extDeg fieldBits blowupLog2 queries : Nat) :
    hkpZkSoundnessOk extDeg fieldBits blowupLog2 queries = 1 ↔
      extDeg ≥ 2 ∧
      fieldBits ≥ 64 ∧
      blowupLog2 ≥ 3 ∧
      blowupLog2 ≤ 8 ∧
      queries ≤ 1024 ∧
      queries * blowupLog2 ≥ 200 := by
  unfold hkpZkSoundnessOk HKP_ZK_MIN_EXT_DEG HKP_ZK_MIN_FIELD_BITS
    HKP_ZK_MIN_BLOWUP_LOG2 HKP_ZK_MAX_BLOWUP_LOG2 HKP_ZK_MAX_QUERIES HKP_ZK_MIN_RAW_QUERY_BITS
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      exact ⟨hCond.1.1.1.1.1, hCond.1.1.1.1.2, hCond.1.1.1.2, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hE, hF, hB1, hB2, hQ1, hQ2⟩
    simp [hE, hF, hB1, hB2, hQ1, hQ2]

theorem zk_soundness_ok_implies_both_soundness_bounds
    (extDeg fieldBits blowupLog2 queries : Nat)
    (hOk : hkpZkSoundnessOk extDeg fieldBits blowupLog2 queries = 1) :
    extDeg ≥ 2 ∧
    fieldBits ≥ 64 ∧
    blowupLog2 ≥ 3 ∧
    queries * blowupLog2 ≥ 200 ∧
    min (extDeg * fieldBits) (queries * blowupLog2) ≥ 128 ∧
    (queries * blowupLog2) / 2 ≥ 100 := by
  have ⟨hE, hF, hB1, _, _, hRaw⟩ :=
    (zk_soundness_ok_exact_iff extDeg fieldBits blowupLog2 queries).mp hOk
  have hCap : extDeg * fieldBits ≥ 128 := by
    have h1 : 2 * 64 ≤ extDeg * fieldBits := Nat.mul_le_mul hE hF
    omega
  refine ⟨hE, hF, hB1, hRaw, ?_, ?_⟩
  · omega
  · omega

theorem prime_field_ext_1_always_refused (fieldBits blowupLog2 queries : Nat) :
    hkpZkSoundnessOk 1 fieldBits blowupLog2 queries = 0 := by
  unfold hkpZkSoundnessOk HKP_ZK_MIN_EXT_DEG
  simp

theorem weak_ext_or_weak_queries_always_refused
    (extDeg fieldBits blowupLog2 queries : Nat)
    (hWeak : extDeg < 2 ∨ fieldBits < 64 ∨ blowupLog2 < 3 ∨ queries * blowupLog2 < 200) :
    hkpZkSoundnessOk extDeg fieldBits blowupLog2 queries = 0 := by
  unfold hkpZkSoundnessOk HKP_ZK_MIN_EXT_DEG HKP_ZK_MIN_FIELD_BITS
    HKP_ZK_MIN_BLOWUP_LOG2 HKP_ZK_MIN_RAW_QUERY_BITS
  rcases hWeak with hE | hF | hB | hQ
  · have h : ¬ extDeg ≥ 2 := Nat.not_le.mpr hE
    simp [h]
  · have h : ¬ fieldBits ≥ 64 := Nat.not_le.mpr hF
    simp [h]
  · have h : ¬ blowupLog2 ≥ 3 := Nat.not_le.mpr hB
    simp [h]
  · have h : ¬ queries * blowupLog2 ≥ 200 := Nat.not_le.mpr hQ
    simp [h]

theorem goldilocks_fp2_canonical_params_verified :
    hkpZkSoundnessOk 2 64 3 68 = 1 ∧
    min (2 * 64) (68 * 3) = 128 ∧
    min (2 * 64) (68 * 3) ≥ HKP_ZK_MIN_CONJ_BITS ∧
    (68 * 3) / 2 = 102 ∧
    (68 * 3) / 2 ≥ HKP_ZK_MIN_JOHNSON_BITS ∧
    2 ^ 64 - 2 ^ 32 + 1 = 18446744069414584321 := by
  decide

/-! ## 4. Blind Nullifier Double-Spend & Slash Refusal Laws -/

theorem blind_nullifier_admit_exact_iff
    (starkOk rootMatch notSlashed nullifierSeen epochOk : Nat) :
    hkpBlindNullifierAdmit starkOk rootMatch notSlashed nullifierSeen epochOk = 1 ↔
      starkOk = 1 ∧ rootMatch = 1 ∧ notSlashed = 1 ∧ nullifierSeen = 0 ∧ epochOk = 1 := by
  unfold hkpBlindNullifierAdmit
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq] at hCond
      exact ⟨hCond.1.1.1.1, hCond.1.1.1.2, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hS, hR, hN, hSeen, hE⟩
    simp [hS, hR, hN, hSeen, hE]

theorem replayed_nullifier_always_refused
    (starkOk rootMatch notSlashed nullifierSeen epochOk : Nat)
    (hSeen : nullifierSeen ≠ 0) :
    hkpBlindNullifierAdmit starkOk rootMatch notSlashed nullifierSeen epochOk = 0 := by
  unfold hkpBlindNullifierAdmit
  simp [hSeen]

theorem slashed_key_blind_proof_always_refused
    (starkOk rootMatch notSlashed nullifierSeen epochOk : Nat)
    (hSlashed : notSlashed ≠ 1) :
    hkpBlindNullifierAdmit starkOk rootMatch notSlashed nullifierSeen epochOk = 0 := by
  unfold hkpBlindNullifierAdmit
  simp [hSlashed]

theorem invalid_stark_root_or_epoch_always_refused
    (starkOk rootMatch notSlashed nullifierSeen epochOk : Nat)
    (hBad : starkOk ≠ 1 ∨ rootMatch ≠ 1 ∨ epochOk ≠ 1) :
    hkpBlindNullifierAdmit starkOk rootMatch notSlashed nullifierSeen epochOk = 0 := by
  unfold hkpBlindNullifierAdmit
  rcases hBad with hS | hR | hE
  · simp [hS]
  · simp [hR]
  · simp [hE]

/-! ## 5. Broken-Model Negative Controls (Explicitly Refuted, Non-Vacuity Proof) -/

/-- Broken Model 1: permits PQ-to-classic suite downgrade (2 -> 1, 3 -> 1) -/
def brokenPqDowngrade (oldSuite newSuite : Nat) : Nat :=
  if hkpSuiteOk oldSuite == 1 && hkpSuiteOk newSuite == 1 then 1 else 0

theorem neg_ctrl_pq_downgrade :
    brokenPqDowngrade 2 1 ≠ 0 ∧
    brokenPqDowngrade 3 1 ≠ 0 ∧
    hkpSuiteUpgradeOk 2 1 = 0 ∧
    hkpSuiteUpgradeOk 3 2 = 0 ∧
    hkpSuiteUpgradeOk 3 1 = 0 := by
  decide

/-- Broken Model 2: accepts prime-field ext_deg=1 STARK (violates F_{p^2}+ audit floor) -/
def brokenPrimeFieldStark (_extDeg fieldBits blowupLog2 queries : Nat) : Nat :=
  if fieldBits >= 64 && blowupLog2 >= 3 && queries * blowupLog2 >= 200 then 1 else 0

theorem neg_ctrl_prime_field_stark :
    brokenPrimeFieldStark 1 64 3 68 ≠ 0 ∧
    hkpZkSoundnessOk 1 64 3 68 = 0 := by
  decide

/-- Broken Model 3: omits nullifier_seen==0 double-spend check -/
def brokenDoubleSpendNullifier
    (starkOk rootMatch notSlashed _nullifierSeen epochOk : Nat) : Nat :=
  if starkOk == 1 && rootMatch == 1 && notSlashed == 1 && epochOk == 1 then 1 else 0

theorem neg_ctrl_double_spend_nullifier :
    brokenDoubleSpendNullifier 1 1 1 1 1 ≠ 0 ∧
    hkpBlindNullifierAdmit 1 1 1 1 1 = 0 := by
  decide

/-- Broken Model 4: omits not_slashed==1 check, admitting slashed fraud keys -/
def brokenSlashedBlindPass
    (starkOk rootMatch _notSlashed nullifierSeen epochOk : Nat) : Nat :=
  if starkOk == 1 && rootMatch == 1 && nullifierSeen == 0 && epochOk == 1 then 1 else 0

theorem neg_ctrl_slashed_blind_pass :
    brokenSlashedBlindPass 1 1 0 0 1 ≠ 0 ∧
    hkpBlindNullifierAdmit 1 1 0 0 1 = 0 := by
  decide

/-- Broken Model 5: omits sig_ok==1 check on OMDH01 dual-hash bridge -/
def brokenUnsignedHashBridge (oldAlg newAlg prevMatch _sigOk : Nat) : Nat :=
  if oldAlg == 1 && newAlg == 2 && prevMatch == 1 then 1 else 0

theorem neg_ctrl_unsigned_hash_bridge :
    brokenUnsignedHashBridge 1 2 1 0 ≠ 0 ∧
    hkpDualHashBridgeOk 1 2 1 0 = 0 := by
  decide

/-- Broken Model 6: accepts weak query count (44 * 3 = 132 -> Johnson 66 < 100 bits) -/
def brokenWeakQueries (extDeg fieldBits blowupLog2 queries : Nat) : Nat :=
  if extDeg >= 2 && fieldBits >= 64 && blowupLog2 >= 3 && queries * blowupLog2 >= 128 then 1 else 0

theorem neg_ctrl_weak_queries :
    brokenWeakQueries 2 64 3 44 ≠ 0 ∧
    hkpZkSoundnessOk 2 64 3 44 = 0 ∧
    hkpZkSoundnessOk 2 64 3 66 = 0 ∧
    hkpZkSoundnessOk 2 64 3 67 = 1 ∧
    hkpZkSoundnessOk 2 64 3 68 = 1 := by
  decide

end HaloCryptoM4Law

#print axioms HaloCryptoM4Law.hkp_omir_identity_bound
#print axioms HaloCryptoM4Law.hash_alg_ok_exact_iff
#print axioms HaloCryptoM4Law.suite_ok_exact_iff
#print axioms HaloCryptoM4Law.suite_upgrade_ok_exact_iff
#print axioms HaloCryptoM4Law.pq_downgrade_universally_refused
#print axioms HaloCryptoM4Law.pq_concrete_downgrades_refused
#print axioms HaloCryptoM4Law.suite_upgrade_reflexive
#print axioms HaloCryptoM4Law.suite_upgrade_transitive
#print axioms HaloCryptoM4Law.dual_hash_bridge_ok_exact_iff
#print axioms HaloCryptoM4Law.dual_hash_bridge_rejects_invalid
#print axioms HaloCryptoM4Law.omdh01_192_layout_aligned
#print axioms HaloCryptoM4Law.zk_soundness_ok_exact_iff
#print axioms HaloCryptoM4Law.zk_soundness_ok_implies_both_soundness_bounds
#print axioms HaloCryptoM4Law.prime_field_ext_1_always_refused
#print axioms HaloCryptoM4Law.weak_ext_or_weak_queries_always_refused
#print axioms HaloCryptoM4Law.goldilocks_fp2_canonical_params_verified
#print axioms HaloCryptoM4Law.blind_nullifier_admit_exact_iff
#print axioms HaloCryptoM4Law.replayed_nullifier_always_refused
#print axioms HaloCryptoM4Law.slashed_key_blind_proof_always_refused
#print axioms HaloCryptoM4Law.invalid_stark_root_or_epoch_always_refused
#print axioms HaloCryptoM4Law.neg_ctrl_pq_downgrade
#print axioms HaloCryptoM4Law.neg_ctrl_prime_field_stark
#print axioms HaloCryptoM4Law.neg_ctrl_double_spend_nullifier
#print axioms HaloCryptoM4Law.neg_ctrl_slashed_blind_pass
#print axioms HaloCryptoM4Law.neg_ctrl_unsigned_hash_bridge
#print axioms HaloCryptoM4Law.neg_ctrl_weak_queries
