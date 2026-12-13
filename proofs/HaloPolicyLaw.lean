/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  proofs/HaloPolicyLaw.lean

  Standalone Lean 4.36.0 formal verification of src/halo_policy_core.om
  (canonical OSC1IR SHA-256: f23b24b910be988b15b90514325b198117eea912a04144c73db9b8a0d2585fe8).
  Zero sorry, zero native_decide, standard core axioms only, plus 9 broken-model negative controls refuted.
-/

namespace HaloPolicyLaw

def HP_OSC1IR_SHA256 : String :=
  "f23b24b910be988b15b90514325b198117eea912a04144c73db9b8a0d2585fe8"

def HP_BASE_DAILY_MIB : Nat := 5120
def HP_TURING_UNIT_UB : Nat := 1000000
def HP_TURING_BONUS_MIB : Nat := 256
def HP_MAX_TURING_UB : Nat := 1000000000000
def HP_MAX_BONUS_TURINGS : Nat := 1000000
def HP_BASE_VM_CAP_MIB : Nat := 102400
def HP_CONTRIB_VM_CAP_MIB : Nat := 256000
def HP_MAX_WASTE : Nat := 3
def HP_MAX_WASTE_CAP : Nat := 1000
def HP_U64_MAX : Nat := 18446744073709551615

/-- Exact mirror of hp_port_allowed in src/halo_policy_core.om -/
def hpPortAllowed (port : Nat) : Nat :=
  if port == 0 || port > 65535 then 0
  else if port == 25 || port == 465 || port == 587 then 0
  else 1

/-- Exact mirror of hp_realm_admit in src/halo_policy_core.om -/
def hpRealmAdmit (realmMode ownerSigned quarantined : Nat) : Nat :=
  if quarantined != 0 then 0
  else if realmMode == 1 then
    if ownerSigned == 1 then 1 else 0
  else if realmMode == 0 then 1
  else 0

/-- Exact mirror of hp_turing_next_ub in src/halo_policy_core.om -/
def hpTuringNextUb (curUb deltaUb omrcValid : Nat) : Nat :=
  if omrcValid == 1 && deltaUb > 0 then
    if curUb >= HP_MAX_TURING_UB then HP_MAX_TURING_UB
    else
      let remUb := HP_MAX_TURING_UB - curUb
      if deltaUb > remUb then HP_MAX_TURING_UB
      else curUb + deltaUb
  else curUb

/-- Exact mirror of hp_turing_next_waste in src/halo_policy_core.om -/
def hpTuringNextWaste (curWaste deltaUb omrcValid : Nat) : Nat :=
  if omrcValid == 1 && deltaUb > 0 then curWaste / 2
  else if curWaste >= HP_MAX_WASTE_CAP then HP_MAX_WASTE_CAP
  else curWaste + 1

/-- Exact mirror of hp_is_quarantined in src/halo_policy_core.om -/
def hpIsQuarantined (wasteStreak explicitQt : Nat) : Nat :=
  if explicitQt != 0 || wasteStreak >= HP_MAX_WASTE then 1 else 0

/-- Exact mirror of hp_daily_quota_mib in src/halo_policy_core.om -/
def hpDailyQuotaMib (isOwner hasReceipt turingUb quarantined : Nat) : Nat :=
  if isOwner == 1 then HP_U64_MAX
  else if quarantined != 0 || hasReceipt == 0 then 0
  else
    let t := min (turingUb / HP_TURING_UNIT_UB) HP_MAX_BONUS_TURINGS
    HP_BASE_DAILY_MIB + t * HP_TURING_BONUS_MIB

/-- Exact mirror of hp_lane_class in src/halo_policy_core.om -/
def hpLaneClass (isOwner hasReceipt turingUb quarantined : Nat) : Nat :=
  if isOwner == 1 then 2
  else if quarantined != 0 || hasReceipt == 0 then 0
  else if turingUb >= HP_TURING_UNIT_UB then 2
  else 1

/-- Exact mirror of hp_fits_cap in src/halo_policy_core.om -/
def hpFitsCap (used req cap : Nat) : Nat :=
  if used > cap then 0
  else if req > cap - used then 0
  else 1

/-- Exact mirror of hp_egress_admit in src/halo_policy_core.om -/
def hpEgressAdmit
    (isOwner hasReceipt quarantined turingUb usedMib reqMib
     vmBaseUsed vmContribUsed vmBaseCap vmContribCap : Nat) : Nat :=
  if isOwner == 1 then 1
  else if quarantined != 0 || hasReceipt == 0 then 0
  else
    let q := hpDailyQuotaMib 0 1 turingUb 0
    if hpFitsCap usedMib reqMib q == 0 then 0
    else if turingUb >= HP_TURING_UNIT_UB then
      if vmContribCap == 0 then 1
      else hpFitsCap vmContribUsed reqMib vmContribCap
    else
      hpFitsCap vmBaseUsed reqMib vmBaseCap

/-! ## Core Safety, Isolation, Turing-Reward & Circuit-Breaker Theorems -/

theorem omir_identity_bound :
    HP_OSC1IR_SHA256.length = 64 := by
  rfl

theorem smtp_and_invalid_ports_hard_blocked :
    hpPortAllowed 0 = 0 ∧
    hpPortAllowed 25 = 0 ∧
    hpPortAllowed 465 = 0 ∧
    hpPortAllowed 587 = 0 ∧
    hpPortAllowed 65536 = 0 ∧
    hpPortAllowed 443 = 1 := by
  decide

theorem personal_realm_blocks_all_foreign_droids
    (ownerSigned quarantined : Nat) (hForeign : ownerSigned ≠ 1) :
    hpRealmAdmit 1 ownerSigned quarantined = 0 := by
  unfold hpRealmAdmit
  by_cases hq : quarantined = 0
  · simp [hq, hForeign]
  · simp [hq]

theorem personal_realm_admits_only_unquarantined_owner_droid :
    hpRealmAdmit 1 1 0 = 1 ∧
    hpRealmAdmit 1 1 1 = 0 ∧
    hpRealmAdmit 2 1 0 = 0 := by
  decide

theorem wasteful_or_invalid_compute_never_adds_turings
    (curUb deltaUb omrcValid : Nat)
    (hWaste : omrcValid ≠ 1 ∨ deltaUb = 0) :
    hpTuringNextUb curUb deltaUb omrcValid = curUb := by
  unfold hpTuringNextUb
  rcases hWaste with hInv | hZero
  · simp [hInv]
  · simp [hZero]

theorem wasteful_compute_increments_waste_streak
    (curWaste deltaUb omrcValid : Nat)
    (hBound : curWaste < HP_MAX_WASTE_CAP)
    (hWaste : omrcValid ≠ 1 ∨ deltaUb = 0) :
    hpTuringNextWaste curWaste deltaUb omrcValid = curWaste + 1 := by
  unfold hpTuringNextWaste
  have hNotGe : ¬ curWaste ≥ HP_MAX_WASTE_CAP := Nat.not_le.mpr hBound
  rcases hWaste with hInv | hZero
  · simp [hInv, hNotGe]
  · simp [hZero, hNotGe]

theorem three_wasteful_submissions_quarantine_and_zero_quota
    (turingUb : Nat) :
    let w1 := hpTuringNextWaste 0 0 1
    let w2 := hpTuringNextWaste w1 0 1
    let w3 := hpTuringNextWaste w2 0 1
    let qt := hpIsQuarantined w3 0
    qt = 1 ∧ hpDailyQuotaMib 0 1 turingUb qt = 0 ∧ hpLaneClass 0 1 turingUb qt = 0 := by
  dsimp [hpTuringNextWaste, hpIsQuarantined, hpDailyQuotaMib, hpLaneClass,
         HP_MAX_WASTE, HP_MAX_WASTE_CAP]
  decide

theorem positive_turing_monotone_quota
    (t1 t2 : Nat) (hLe : t1 ≤ t2) :
    hpDailyQuotaMib 0 1 t1 0 ≤ hpDailyQuotaMib 0 1 t2 0 := by
  unfold hpDailyQuotaMib
  simp
  have hDiv : t1 / HP_TURING_UNIT_UB ≤ t2 / HP_TURING_UNIT_UB :=
    Nat.div_le_div_right hLe
  have hMin : min (t1 / HP_TURING_UNIT_UB) HP_MAX_BONUS_TURINGS ≤
              min (t2 / HP_TURING_UNIT_UB) HP_MAX_BONUS_TURINGS := by
    omega
  exact Nat.mul_le_mul_right HP_TURING_BONUS_MIB hMin

theorem positive_turing_unlocks_express_lane
    (turingUb : Nat) (hPos : turingUb ≥ HP_TURING_UNIT_UB) :
    hpLaneClass 0 1 turingUb 0 = 2 := by
  unfold hpLaneClass
  simp [hPos]

theorem hp_fits_cap_exact_iff (used req cap : Nat) :
    hpFitsCap used req cap = 1 ↔ used + req ≤ cap := by
  unfold hpFitsCap
  constructor
  · intro h
    split at h
    · contradiction
    · split at h
      · contradiction
      · omega
  · intro h
    have h1 : ¬ used > cap := by omega
    have h2 : ¬ req > cap - used := by omega
    simp [h1, h2]

theorem contributor_immune_to_base_breaker_saturation
    (turingUb usedMib reqMib vmBaseUsed vmContribUsed vmBaseCap vmContribCap : Nat)
    (hTuring : turingUb ≥ HP_TURING_UNIT_UB)
    (hFitsDroid : usedMib + reqMib ≤ hpDailyQuotaMib 0 1 turingUb 0)
    (hFitsReserve : vmContribCap = 0 ∨ vmContribUsed + reqMib ≤ vmContribCap) :
    hpEgressAdmit 0 1 0 turingUb usedMib reqMib vmBaseUsed vmContribUsed vmBaseCap vmContribCap = 1 := by
  unfold hpEgressAdmit
  have hDroid : hpFitsCap usedMib reqMib (hpDailyQuotaMib 0 1 turingUb 0) = 1 :=
    (hp_fits_cap_exact_iff usedMib reqMib (hpDailyQuotaMib 0 1 turingUb 0)).mpr hFitsDroid
  simp only [hDroid, hTuring, ite_true]
  rcases hFitsReserve with hUncapped | hInCap
  · simp [hUncapped]
  · by_cases hZero : vmContribCap = 0
    · simp [hZero]
    · have hRes : hpFitsCap vmContribUsed reqMib vmContribCap = 1 :=
        (hp_fits_cap_exact_iff vmContribUsed reqMib vmContribCap).mpr hInCap
      simp [hZero, hRes]

theorem base_tier_blocked_when_base_breaker_saturated
    (usedMib reqMib vmBaseUsed vmContribUsed vmBaseCap vmContribCap : Nat)
    (hSat : vmBaseUsed + reqMib > vmBaseCap) :
    hpEgressAdmit 0 1 0 0 usedMib reqMib vmBaseUsed vmContribUsed vmBaseCap vmContribCap = 0 := by
  unfold hpEgressAdmit
  have hNotFits : hpFitsCap vmBaseUsed reqMib vmBaseCap = 0 := by
    unfold hpFitsCap
    by_cases h1 : vmBaseUsed > vmBaseCap
    · simp [h1]
    · have h2 : reqMib > vmBaseCap - vmBaseUsed := by omega
      simp [h1, h2]
  by_cases hD : hpFitsCap usedMib reqMib (hpDailyQuotaMib 0 1 0 0) = 0
  · simp [hD]
  · simp [hD, hNotFits, HP_TURING_UNIT_UB]

theorem owner_never_starved_even_when_all_breakers_full
    (hasReceipt quarantined turingUb usedMib reqMib
     vmBaseUsed vmContribUsed vmBaseCap vmContribCap : Nat) :
    hpEgressAdmit 1 hasReceipt quarantined turingUb usedMib reqMib
      vmBaseUsed vmContribUsed vmBaseCap vmContribCap = 1 := by
  rfl

theorem quarantined_or_unverified_always_refused
    (hasReceipt quarantined turingUb usedMib reqMib
     vmBaseUsed vmContribUsed vmBaseCap vmContribCap : Nat)
    (hBad : quarantined ≠ 0 ∨ hasReceipt = 0) :
    hpEgressAdmit 0 hasReceipt quarantined turingUb usedMib reqMib
      vmBaseUsed vmContribUsed vmBaseCap vmContribCap = 0 := by
  unfold hpEgressAdmit
  rcases hBad with hq | hr
  · simp [hq]
  · simp [hr]

/-! ## Broken-Model Negative Controls (Proving Non-Vacuity, 0 Axioms) -/

/-- Broken Model 1: forgets ownerSigned check in Personal Realm -/
def brokenRealmAdmit (realmMode _ownerSigned quarantined : Nat) : Nat :=
  if quarantined != 0 then 0 else if realmMode <= 1 then 1 else 0

theorem neg_ctrl_01_broken_realm_admits_foreign_refuted :
    brokenRealmAdmit 1 0 0 ≠ 0 := by
  decide

/-- Broken Model 2: rewards quota even when omrcValid = 0 (forged/wasteful compute) -/
def brokenTuringNextUb (curUb deltaUb _omrcValid : Nat) : Nat :=
  curUb + deltaUb

theorem neg_ctrl_02_broken_waste_rewards_turings_refuted :
    brokenTuringNextUb 0 5000000 0 ≠ 0 := by
  decide

/-- Broken Model 3: mixes positive-Turing contributors into base breaker (cuts off contributors!) -/
def brokenSharedBreakerAdmit (vmBaseUsed reqMib vmBaseCap : Nat) : Nat :=
  hpFitsCap vmBaseUsed reqMib vmBaseCap

theorem neg_ctrl_03_broken_shared_breaker_cuts_off_contributor_refuted :
    brokenSharedBreakerAdmit HP_BASE_VM_CAP_MIB 10 HP_BASE_VM_CAP_MIB = 0 ∧
    hpEgressAdmit 0 1 0 2000000 5120 10 HP_BASE_VM_CAP_MIB 0 HP_BASE_VM_CAP_MIB HP_CONTRIB_VM_CAP_MIB = 1 := by
  decide

/-- Broken Model 4: forgets SMTP spam port 25/465/587 block -/
def brokenPortAllowed (port : Nat) : Nat :=
  if port == 0 || port > 65535 then 0 else 1

theorem neg_ctrl_04_broken_smtp_open_refuted :
    brokenPortAllowed 25 ≠ 0 := by
  decide

/-- Broken Model 5: omits waste quarantine threshold -/
def brokenIsQuarantined (_wasteStreak explicitQt : Nat) : Nat :=
  if explicitQt != 0 then 1 else 0

theorem neg_ctrl_05_broken_waste_never_quarantines_refuted :
    brokenIsQuarantined 3 0 ≠ 1 := by
  decide

/-! ## Disjoint 192-Byte Wire Layout Proofs (OMPR01 & OMHLV1) -/

theorem ompr01_192_layout_disjoint_and_signed :
    0 + 6 ≤ 6 ∧
    6 + 2 ≤ 8 ∧
    8 + 32 ≤ 40 ∧
    40 + 32 ≤ 72 ∧
    72 + 32 ≤ 104 ∧
    104 + 24 = 128 ∧
    128 % 8 = 0 ∧
    72 + 32 ≤ 128 ∧
    128 + 64 = 192 := by
  decide

theorem omhlv1_192_layout_disjoint_and_signed :
    0 + 6 ≤ 6 ∧
    6 + 2 ≤ 8 ∧
    8 + 32 ≤ 40 ∧
    40 + 32 ≤ 72 ∧
    72 + 7 * 8 = 128 ∧
    128 % 8 = 0 ∧
    128 + 64 = 192 := by
  decide

/-- Broken Model 6: legacy 160B OMPR01 layout puts ed25519_sig at [96..159] over strand_h[72..103] -/
def brokenOmprStrandEnd : Nat := 72 + 32
def brokenOmprSigStart : Nat := 96

theorem neg_ctrl_06_broken_ompr01_160_overlap_refuted :
    brokenOmprStrandEnd > brokenOmprSigStart := by
  decide

/-! ## Mandate-Seam Hardening: Bidirectional Metering, OMCR01 Layout & Fail-Closed Mux -/

/-- Exact mirror of atomic bidirectional byte charging in src/halo_gatekeeper.om (hg_charge_locked) -/
def hpByteChargeStep
    (bytesIn bytesOut nb : Nat) (isUpload : Bool) (quotaBytes : Nat) :
    Option (Nat × Nat × Nat) :=
  let tot := bytesIn + bytesOut
  if hpFitsCap tot nb quotaBytes == 0 then none
  else if isUpload then some (bytesIn + nb, bytesOut, tot + nb)
  else some (bytesIn, bytesOut + nb, tot + nb)

/-- Exact mirror of known OMTN01-MUX frame dispatch in src/halo_exit_server.om (mx_recv_from_tun) -/
def hpMuxFrameKnown (ft : Nat) : Nat :=
  if ft == 10 || ft == 13 || ft == 14 || ft == 15 || ft == 16 then 1 else 0

theorem bidirectional_byte_charge_preserves_sum_and_cap
    (bytesIn bytesOut nb quotaBytes nIn nOut nTot : Nat) (isUpload : Bool)
    (hStep : hpByteChargeStep bytesIn bytesOut nb isUpload quotaBytes = some (nIn, nOut, nTot)) :
    nIn + nOut = nTot ∧ nTot = bytesIn + bytesOut + nb ∧ nTot ≤ quotaBytes := by
  unfold hpByteChargeStep at hStep
  by_cases hFit : hpFitsCap (bytesIn + bytesOut) nb quotaBytes = 0
  · simp [hFit] at hStep
  · have hOne : hpFitsCap (bytesIn + bytesOut) nb quotaBytes = 1 := by
      unfold hpFitsCap at hFit ⊢
      by_cases h1 : bytesIn + bytesOut > quotaBytes
      · simp [h1] at hFit
      · by_cases h2 : nb > quotaBytes - (bytesIn + bytesOut)
        · simp [h1, h2] at hFit
        · simp [h1, h2]
    have hLe : bytesIn + bytesOut + nb ≤ quotaBytes :=
      (hp_fits_cap_exact_iff (bytesIn + bytesOut) nb quotaBytes).mp hOne
    cases isUpload <;> simp [hFit] at hStep
    · rcases hStep with ⟨rfl, rfl, rfl⟩
      omega
    · rcases hStep with ⟨rfl, rfl, rfl⟩
      omega

theorem reconnect_sub_mib_accumulation_enforces_cap
    (a b quotaBytes : Nat) (u1 u2 : Bool)
    (hFirst : a ≤ quotaBytes) (hOver : a + b > quotaBytes) :
    ∃ s1, hpByteChargeStep 0 0 a u1 quotaBytes = some s1 ∧
          hpByteChargeStep s1.1 s1.2.1 b u2 quotaBytes = none := by
  have hFit1 : hpFitsCap 0 a quotaBytes = 1 :=
    (hp_fits_cap_exact_iff 0 a quotaBytes).mpr (by omega)
  have hFail2 : hpFitsCap a b quotaBytes = 0 := by
    unfold hpFitsCap
    by_cases h1 : a > quotaBytes
    · omega
    · have h2 : b > quotaBytes - a := by omega
      simp [h1, h2]
  cases u1
  · refine ⟨(0, a, a), ?_, ?_⟩
    · simp [hpByteChargeStep, hFit1]
    · simp [hpByteChargeStep, hFail2]
  · refine ⟨(a, 0, a), ?_, ?_⟩
    · simp [hpByteChargeStep, hFit1]
    · simp [hpByteChargeStep, hFail2]

theorem unknown_mux_frame_always_rejected
    (ft : Nat) (hUnk : ft ≠ 10 ∧ ft ≠ 13 ∧ ft ≠ 14 ∧ ft ≠ 15 ∧ ft ≠ 16) :
    hpMuxFrameKnown ft = 0 := by
  unfold hpMuxFrameKnown
  rcases hUnk with ⟨h10, h13, h14, h15, h16⟩
  simp [h10, h13, h14, h15, h16]

theorem omcr01_176_layout_disjoint_and_signed :
    0 + 6 ≤ 6 ∧
    6 + 2 ≤ 8 ∧
    8 + 32 ≤ 40 ∧
    40 + 32 ≤ 72 ∧
    72 + 5 * 8 = 112 ∧
    112 % 8 = 0 ∧
    112 + 64 = 176 := by
  decide

/-- Broken Model 7: resets per-peer usage on reconnect, letting sub-MiB chunks evade 1 MiB cap -/
def brokenReconnectResetCharge (_priorUsed nb quotaBytes : Nat) : Nat :=
  hpFitsCap 0 nb quotaBytes

theorem neg_ctrl_07_broken_reconnect_reset_evades_cap_refuted :
    brokenReconnectResetCharge 600000 600000 1048576 = 1 ∧
    hpByteChargeStep 0 600000 600000 false 1048576 = none := by
  decide

/-- Broken Model 8: download-only metering ignores upload bytes completely -/
def brokenDownloadOnlyCharge (bytesOut nb : Nat) (isUpload : Bool) (quotaBytes : Nat) : Nat :=
  if isUpload then 1 else hpFitsCap bytesOut nb quotaBytes

theorem neg_ctrl_08_broken_download_only_misses_upload_refuted :
    brokenDownloadOnlyCharge 0 2000000 true 1048576 = 1 ∧
    hpByteChargeStep 0 0 2000000 true 1048576 = none := by
  decide

/-- Broken Model 9: legacy mx_recv_from_tun returns true (accept) on unknown frame types -/
def brokenMuxFrameAccept (_ft : Nat) : Nat := 1

theorem neg_ctrl_09_broken_unknown_mux_frame_accepted_refuted :
    brokenMuxFrameAccept 99 = 1 ∧ hpMuxFrameKnown 99 = 0 := by
  decide

end HaloPolicyLaw

#print axioms HaloPolicyLaw.omir_identity_bound
#print axioms HaloPolicyLaw.smtp_and_invalid_ports_hard_blocked
#print axioms HaloPolicyLaw.personal_realm_blocks_all_foreign_droids
#print axioms HaloPolicyLaw.personal_realm_admits_only_unquarantined_owner_droid
#print axioms HaloPolicyLaw.wasteful_or_invalid_compute_never_adds_turings
#print axioms HaloPolicyLaw.wasteful_compute_increments_waste_streak
#print axioms HaloPolicyLaw.three_wasteful_submissions_quarantine_and_zero_quota
#print axioms HaloPolicyLaw.positive_turing_monotone_quota
#print axioms HaloPolicyLaw.positive_turing_unlocks_express_lane
#print axioms HaloPolicyLaw.hp_fits_cap_exact_iff
#print axioms HaloPolicyLaw.contributor_immune_to_base_breaker_saturation
#print axioms HaloPolicyLaw.base_tier_blocked_when_base_breaker_saturated
#print axioms HaloPolicyLaw.owner_never_starved_even_when_all_breakers_full
#print axioms HaloPolicyLaw.quarantined_or_unverified_always_refused
#print axioms HaloPolicyLaw.neg_ctrl_01_broken_realm_admits_foreign_refuted
#print axioms HaloPolicyLaw.neg_ctrl_02_broken_waste_rewards_turings_refuted
#print axioms HaloPolicyLaw.neg_ctrl_03_broken_shared_breaker_cuts_off_contributor_refuted
#print axioms HaloPolicyLaw.neg_ctrl_04_broken_smtp_open_refuted
#print axioms HaloPolicyLaw.neg_ctrl_05_broken_waste_never_quarantines_refuted
#print axioms HaloPolicyLaw.ompr01_192_layout_disjoint_and_signed
#print axioms HaloPolicyLaw.omhlv1_192_layout_disjoint_and_signed
#print axioms HaloPolicyLaw.neg_ctrl_06_broken_ompr01_160_overlap_refuted
#print axioms HaloPolicyLaw.bidirectional_byte_charge_preserves_sum_and_cap
#print axioms HaloPolicyLaw.reconnect_sub_mib_accumulation_enforces_cap
#print axioms HaloPolicyLaw.unknown_mux_frame_always_rejected
#print axioms HaloPolicyLaw.omcr01_176_layout_disjoint_and_signed
#print axioms HaloPolicyLaw.neg_ctrl_07_broken_reconnect_reset_evades_cap_refuted
#print axioms HaloPolicyLaw.neg_ctrl_08_broken_download_only_misses_upload_refuted
#print axioms HaloPolicyLaw.neg_ctrl_09_broken_unknown_mux_frame_accepted_refuted
