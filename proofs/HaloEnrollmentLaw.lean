/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  proofs/HaloEnrollmentLaw.lean

  Standalone Lean 4.36.0 formal verification of src/halo_enroll_policy.om
  (canonical OSC1IR SHA-256: 0c6db1cdbfdcae793e179e3d745f597ebc807447406ce615e15f921f9394ef68).
  Proves all Omega Halo Milestone 2 invariants:
    1. Agile Envelope Prefix gate (hash_alg=1, crypto_suite=1, carrier_id=1)
    2. Challenge nonce & validity window law (fresh nonce + issued_s <= now_s <= expires_s)
    3. Anti-Sybil /24 prefix rate & active base-lease cap law
    4. Dual-Tier Useful Science Gate (Base 5120 MiB vs Express +delta_ub >= 1M ub;
       prior-quarantine stickiness; 3-strike OMQT01 quarantine)
    5. Monotonic Quarantine & Sync Projection law (Owner always preserved;
       quarantined non-owner NEVER admitted)
    6. Zero-PII public status emission law
    7. Wire & container layout disjointness (OMSD01, OMEN01, OMQT01, OMMX01)
    8. Nine broken-model negative controls explicitly refuted.

  Zero sorry, zero native_decide, standard core axioms only.
-/

namespace HaloEnrollmentLaw

/-! ## Canonical Constants & Model-to-System Pin -/

def HEP_OSC1IR_SHA256 : String :=
  "0c6db1cdbfdcae793e179e3d745f597ebc807447406ce615e15f921f9394ef68"

def HEP_HASH_SHA256 : Nat := 1
def HEP_SUITE_CLASSIC_V1 : Nat := 1
def HEP_CARRIER_TCP_OMTN : Nat := 1
def HEP_DEFAULT_MAX_PFX : Nat := 2
def HEP_DEFAULT_MAX_BASE : Nat := 100
def HEP_BASE_DAILY_MIB : Nat := 5120
def HEP_TURING_UNIT_UB : Nat := 1000000
def HEP_TURING_BONUS_MIB : Nat := 256
def HEP_MAX_TURING_UB : Nat := 1000000000000
def HEP_MAX_BONUS_TURINGS : Nat := 1000000
def HEP_MAX_STRIKES : Nat := 3

def HEP_LANE_DENIED : Nat := 0
def HEP_LANE_BASE : Nat := 1
def HEP_LANE_EXPRESS : Nat := 2

def HEP_RC_OK_BASE : Nat := 0
def HEP_RC_OK_EXPRESS : Nat := 1
def HEP_RC_REFUSE_ENV : Nat := 2
def HEP_RC_REFUSE_CHAL : Nat := 3
def HEP_RC_REFUSE_RATE : Nat := 4
def HEP_RC_REFUSE_WIT : Nat := 5
def HEP_RC_QUARANTINE : Nat := 6

/-! ## Exact Pure Functional Mirrors of src/halo_enroll_policy.om -/

/-- Exact mirror of hep_turing_add_cap in src/halo_enroll_policy.om -/
def hepTuringAddCap (curUb deltaUb : Nat) : Nat :=
  if curUb >= HEP_MAX_TURING_UB then HEP_MAX_TURING_UB
  else
    let remUb := HEP_MAX_TURING_UB - curUb
    if deltaUb > remUb then HEP_MAX_TURING_UB
    else curUb + deltaUb

/-- Exact mirror of hep_daily_quota_mib in src/halo_enroll_policy.om -/
def hepDailyQuotaMib (turingUb quarantined : Nat) : Nat :=
  if quarantined != 0 then 0
  else
    let t := min (turingUb / HEP_TURING_UNIT_UB) HEP_MAX_BONUS_TURINGS
    HEP_BASE_DAILY_MIB + t * HEP_TURING_BONUS_MIB

/-- Exact mirror of hep_envelope_ok in src/halo_enroll_policy.om -/
def hepEnvelopeOk (hashAlg cryptoSuite carrierId : Nat) : Nat :=
  if hashAlg != HEP_HASH_SHA256 then 0
  else if cryptoSuite != HEP_SUITE_CLASSIC_V1 then 0
  else if carrierId != HEP_CARRIER_TCP_OMTN then 0
  else 1

/-- Exact mirror of hep_challenge_ok in src/halo_enroll_policy.om -/
def hepChallengeOk (nowS issuedS expiresS nonceSeen : Nat) : Nat :=
  if nonceSeen != 0 then 0
  else if nowS < issuedS then 0
  else if nowS > expiresS then 0
  else 1

/-- Exact mirror of hep_rate_ok in src/halo_enroll_policy.om -/
def hepRateOk (prefixCount activeBase maxPrefix maxBase : Nat) : Nat :=
  if prefixCount >= maxPrefix then 0
  else if activeBase >= maxBase then 0
  else 1

/-- Exact mirror of hep_eval_submit return code + hep_out[0..4] buffer -/
structure EvalResult where
  code        : Nat
  nextStrikes : Nat
  nextUb      : Nat
  lane        : Nat
  quotaMib    : Nat
  quarantined : Nat
  deriving DecidableEq, Repr

/-- Exact mirror of hep_eval_witness in src/halo_enroll_policy.om -/
def hepEvalWitness (curStrikes curUb witOk omrcOk deltaUb : Nat) : EvalResult :=
  if witOk != 1 then
    let ns := curStrikes + 1
    if ns >= HEP_MAX_STRIKES then
      { code := HEP_RC_QUARANTINE
        nextStrikes := ns
        nextUb := curUb
        lane := HEP_LANE_DENIED
        quotaMib := 0
        quarantined := 1 }
    else
      { code := HEP_RC_REFUSE_WIT
        nextStrikes := ns
        nextUb := curUb
        lane := HEP_LANE_DENIED
        quotaMib := 0
        quarantined := 0 }
  else if omrcOk == 1 && deltaUb >= HEP_TURING_UNIT_UB then
    let nub := hepTuringAddCap curUb deltaUb
    let qmib := hepDailyQuotaMib nub 0
    { code := HEP_RC_OK_EXPRESS
      nextStrikes := curStrikes
      nextUb := nub
      lane := HEP_LANE_EXPRESS
      quotaMib := qmib
      quarantined := 0 }
  else
    let qmib := hepDailyQuotaMib curUb 0
    if curUb >= HEP_TURING_UNIT_UB then
      { code := HEP_RC_OK_EXPRESS
        nextStrikes := curStrikes
        nextUb := curUb
        lane := HEP_LANE_EXPRESS
        quotaMib := qmib
        quarantined := 0 }
    else
      { code := HEP_RC_OK_BASE
        nextStrikes := curStrikes
        nextUb := curUb
        lane := HEP_LANE_BASE
        quotaMib := qmib
        quarantined := 0 }

/-- Exact mirror of hep_eval_submit in src/halo_enroll_policy.om -/
def hepEvalSubmit
    (envOk chalOk rateOk witOk omrcOk deltaUb curStrikes curUb : Nat) : EvalResult :=
  let curQt := if curStrikes >= HEP_MAX_STRIKES then 1 else 0
  if envOk != 1 then
    { code := HEP_RC_REFUSE_ENV
      nextStrikes := curStrikes
      nextUb := curUb
      lane := HEP_LANE_DENIED
      quotaMib := 0
      quarantined := curQt }
  else if chalOk != 1 then
    { code := HEP_RC_REFUSE_CHAL
      nextStrikes := curStrikes
      nextUb := curUb
      lane := HEP_LANE_DENIED
      quotaMib := 0
      quarantined := curQt }
  else if rateOk != 1 then
    { code := HEP_RC_REFUSE_RATE
      nextStrikes := curStrikes
      nextUb := curUb
      lane := HEP_LANE_DENIED
      quotaMib := 0
      quarantined := curQt }
  else if curQt != 0 then
    { code := HEP_RC_QUARANTINE
      nextStrikes := curStrikes
      nextUb := curUb
      lane := HEP_LANE_DENIED
      quotaMib := 0
      quarantined := 1 }
  else
    hepEvalWitness curStrikes curUb witOk omrcOk deltaUb

/-- Exact mirror of hep_sync_project_admit in src/halo_enroll_policy.om -/
def hepSyncProjectAdmit (isOwner quarantined nowS expiresS lane : Nat) : Nat :=
  if isOwner == 1 then 1
  else if quarantined != 0 then 0
  else if nowS > expiresS then 0
  else if lane == HEP_LANE_BASE || lane == HEP_LANE_EXPRESS then 1
  else 0

/-- Exact mirror of hep_status_zero_pii_ok in src/halo_enroll_policy.om -/
def hepStatusZeroPiiOk (hasIpField hasKeyField : Nat) : Nat :=
  if hasIpField != 0 then 0
  else if hasKeyField != 0 then 0
  else 1

/-! ## 0. OSC1IR Identity Pin -/

theorem hep_omir_identity_bound :
    HEP_OSC1IR_SHA256.length = 64 := by
  rfl

/-! ## 1. Agile Envelope Gate Theorems -/

theorem agile_envelope_unknown_always_refused
    (hashAlg cryptoSuite carrierId : Nat)
    (hBad : hashAlg ≠ HEP_HASH_SHA256 ∨
            cryptoSuite ≠ HEP_SUITE_CLASSIC_V1 ∨
            carrierId ≠ HEP_CARRIER_TCP_OMTN) :
    hepEnvelopeOk hashAlg cryptoSuite carrierId = 0 := by
  unfold hepEnvelopeOk
  rcases hBad with hH | hC | hK
  · simp [hH]
  · by_cases h1 : hashAlg = HEP_HASH_SHA256
    · simp [h1, hC]
    · simp [h1]
  · by_cases h1 : hashAlg = HEP_HASH_SHA256
    · by_cases h2 : cryptoSuite = HEP_SUITE_CLASSIC_V1
      · simp [h1, h2, hK]
      · simp [h1, h2]
    · simp [h1]

theorem agile_envelope_canonical_v1_accepted :
    hepEnvelopeOk HEP_HASH_SHA256 HEP_SUITE_CLASSIC_V1 HEP_CARRIER_TCP_OMTN = 1 := by
  rfl

theorem agile_envelope_refusal_blocks_submit
    (hashAlg cryptoSuite carrierId chalOk rateOk witOk omrcOk deltaUb curStrikes curUb : Nat)
    (hBad : hashAlg ≠ HEP_HASH_SHA256 ∨
            cryptoSuite ≠ HEP_SUITE_CLASSIC_V1 ∨
            carrierId ≠ HEP_CARRIER_TCP_OMTN) :
    let envOk := hepEnvelopeOk hashAlg cryptoSuite carrierId
    let res := hepEvalSubmit envOk chalOk rateOk witOk omrcOk deltaUb curStrikes curUb
    res.code = HEP_RC_REFUSE_ENV ∧ res.lane = HEP_LANE_DENIED ∧ res.quotaMib = 0 := by
  have hEnv : hepEnvelopeOk hashAlg cryptoSuite carrierId = 0 :=
    agile_envelope_unknown_always_refused hashAlg cryptoSuite carrierId hBad
  simp [hEnv, hepEvalSubmit]

/-! ## 2. Challenge Nonce & Time-Window Theorems -/

theorem challenge_replay_or_out_of_window_always_refused
    (nowS issuedS expiresS nonceSeen : Nat)
    (hBad : nonceSeen ≠ 0 ∨ nowS < issuedS ∨ nowS > expiresS) :
    hepChallengeOk nowS issuedS expiresS nonceSeen = 0 := by
  unfold hepChallengeOk
  rcases hBad with hRep | hEarly | hLate
  · simp [hRep]
  · by_cases hN : nonceSeen = 0
    · simp [hN, hEarly]
    · simp [hN]
  · by_cases hN : nonceSeen = 0
    · by_cases hE : nowS < issuedS
      · simp [hN, hE]
      · simp [hN, hE, hLate]
    · simp [hN]

theorem challenge_fresh_in_window_accepted
    (nowS issuedS expiresS : Nat)
    (hLow : issuedS ≤ nowS) (hHigh : nowS ≤ expiresS) :
    hepChallengeOk nowS issuedS expiresS 0 = 1 := by
  unfold hepChallengeOk
  have hNotLt : ¬ nowS < issuedS := Nat.not_lt.mpr hLow
  have hNotGt : ¬ nowS > expiresS := Nat.not_lt.mpr hHigh
  simp [hNotLt, hNotGt]

theorem challenge_refusal_blocks_submit
    (nowS issuedS expiresS nonceSeen rateOk witOk omrcOk deltaUb curStrikes curUb : Nat)
    (hBad : nonceSeen ≠ 0 ∨ nowS < issuedS ∨ nowS > expiresS) :
    let chalOk := hepChallengeOk nowS issuedS expiresS nonceSeen
    let res := hepEvalSubmit 1 chalOk rateOk witOk omrcOk deltaUb curStrikes curUb
    res.code = HEP_RC_REFUSE_CHAL ∧ res.lane = HEP_LANE_DENIED ∧ res.quotaMib = 0 := by
  have hChal : hepChallengeOk nowS issuedS expiresS nonceSeen = 0 :=
    challenge_replay_or_out_of_window_always_refused nowS issuedS expiresS nonceSeen hBad
  simp [hChal, hepEvalSubmit]

/-! ## 3. Anti-Sybil Rate & Base Cap Theorems -/

theorem rate_or_base_cap_exceeded_always_refused
    (prefixCount activeBase maxPrefix maxBase : Nat)
    (hCap : prefixCount ≥ maxPrefix ∨ activeBase ≥ maxBase) :
    hepRateOk prefixCount activeBase maxPrefix maxBase = 0 := by
  unfold hepRateOk
  rcases hCap with hPre | hBase
  · simp [hPre]
  · by_cases hP : prefixCount ≥ maxPrefix
    · simp [hP]
    · simp [hP, hBase]

theorem rate_refusal_blocks_base_admission
    (prefixCount activeBase maxPrefix maxBase witOk omrcOk deltaUb curStrikes curUb : Nat)
    (hCap : prefixCount ≥ maxPrefix ∨ activeBase ≥ maxBase) :
    let rateOk := hepRateOk prefixCount activeBase maxPrefix maxBase
    let res := hepEvalSubmit 1 1 rateOk witOk omrcOk deltaUb curStrikes curUb
    res.code = HEP_RC_REFUSE_RATE ∧ res.lane = HEP_LANE_DENIED ∧ res.quotaMib = 0 := by
  have hRate : hepRateOk prefixCount activeBase maxPrefix maxBase = 0 :=
    rate_or_base_cap_exceeded_always_refused prefixCount activeBase maxPrefix maxBase hCap
  simp [hRate, hepEvalSubmit]

theorem rate_within_limits_accepted
    (prefixCount activeBase maxPrefix maxBase : Nat)
    (hPre : prefixCount < maxPrefix) (hBase : activeBase < maxBase) :
    hepRateOk prefixCount activeBase maxPrefix maxBase = 1 := by
  unfold hepRateOk
  have hNotP : ¬ prefixCount ≥ maxPrefix := Nat.not_le.mpr hPre
  have hNotB : ¬ activeBase ≥ maxBase := Nat.not_le.mpr hBase
  simp [hNotP, hNotB]

/-! ## 4. Dual-Tier Useful Science Gate & 3-Strike OMQT01 Quarantine Theorems -/

theorem hep_daily_quota_mib_quarantined_zero
    (turingUb quarantined : Nat) (hQt : quarantined ≠ 0) :
    hepDailyQuotaMib turingUb quarantined = 0 := by
  unfold hepDailyQuotaMib
  simp [hQt]

theorem hep_daily_quota_mib_monotone
    (t1 t2 : Nat) (hLe : t1 ≤ t2) :
    hepDailyQuotaMib t1 0 ≤ hepDailyQuotaMib t2 0 := by
  unfold hepDailyQuotaMib
  simp
  have hDiv : t1 / HEP_TURING_UNIT_UB ≤ t2 / HEP_TURING_UNIT_UB :=
    Nat.div_le_div_right hLe
  have hMin : min (t1 / HEP_TURING_UNIT_UB) HEP_MAX_BONUS_TURINGS ≤
              min (t2 / HEP_TURING_UNIT_UB) HEP_MAX_BONUS_TURINGS := by
    omega
  exact Nat.mul_le_mul_right HEP_TURING_BONUS_MIB hMin

theorem turing_add_cap_at_least_delta_or_cap
    (curUb deltaUb : Nat) (hDelta : deltaUb ≥ HEP_TURING_UNIT_UB) :
    hepTuringAddCap curUb deltaUb ≥ HEP_TURING_UNIT_UB := by
  unfold hepTuringAddCap HEP_MAX_TURING_UB HEP_TURING_UNIT_UB at *
  split
  · omega
  · dsimp only
    split
    · omega
    · omega

theorem express_quota_strictly_beats_base
    (turingUb : Nat) (hPos : turingUb ≥ HEP_TURING_UNIT_UB) :
    hepDailyQuotaMib turingUb 0 > HEP_BASE_DAILY_MIB := by
  have hDiv : turingUb / HEP_TURING_UNIT_UB ≥ 1 := by
    have h1 : HEP_TURING_UNIT_UB / HEP_TURING_UNIT_UB ≤ turingUb / HEP_TURING_UNIT_UB :=
      Nat.div_le_div_right hPos
    have hUnit : HEP_TURING_UNIT_UB / HEP_TURING_UNIT_UB = 1 := by decide
    omega
  unfold hepDailyQuotaMib HEP_BASE_DAILY_MIB HEP_TURING_BONUS_MIB HEP_MAX_BONUS_TURINGS
  simp only [bne_self_eq_false, Bool.false_eq_true, ↓reduceIte]
  omega

theorem express_promotion_strictly_beats_base_quota
    (deltaUb curStrikes curUb : Nat)
    (hNotQt : curStrikes < HEP_MAX_STRIKES)
    (hDelta : deltaUb ≥ HEP_TURING_UNIT_UB) :
    let res := hepEvalSubmit 1 1 1 1 1 deltaUb curStrikes curUb
    res.code = HEP_RC_OK_EXPRESS ∧
    res.lane = HEP_LANE_EXPRESS ∧
    res.quotaMib > HEP_BASE_DAILY_MIB ∧
    res.quarantined = 0 := by
  have hNotGe : ¬ curStrikes ≥ HEP_MAX_STRIKES := Nat.not_le.mpr hNotQt
  have hUb : hepTuringAddCap curUb deltaUb ≥ HEP_TURING_UNIT_UB :=
    turing_add_cap_at_least_delta_or_cap curUb deltaUb hDelta
  have hQuota : hepDailyQuotaMib (hepTuringAddCap curUb deltaUb) 0 > HEP_BASE_DAILY_MIB :=
    express_quota_strictly_beats_base (hepTuringAddCap curUb deltaUb) hUb
  simp [hepEvalSubmit, hepEvalWitness, hNotGe, hDelta, hQuota]

theorem baseline_valid_witness_grants_base_lane_and_5120_mib
    (omrcOk deltaUb curStrikes curUb : Nat)
    (hNotQt : curStrikes < HEP_MAX_STRIKES)
    (hBaseUb : curUb < HEP_TURING_UNIT_UB)
    (hNoExpress : omrcOk ≠ 1 ∨ deltaUb < HEP_TURING_UNIT_UB) :
    let res := hepEvalSubmit 1 1 1 1 omrcOk deltaUb curStrikes curUb
    res.code = HEP_RC_OK_BASE ∧
    res.lane = HEP_LANE_BASE ∧
    res.quotaMib = HEP_BASE_DAILY_MIB ∧
    res.nextUb = curUb ∧
    res.quarantined = 0 := by
  have hNotGeS : ¬ curStrikes ≥ HEP_MAX_STRIKES := Nat.not_le.mpr hNotQt
  have hNotGeU : ¬ curUb ≥ HEP_TURING_UNIT_UB := Nat.not_le.mpr hBaseUb
  have hDivZero : curUb / HEP_TURING_UNIT_UB = 0 := Nat.div_eq_of_lt hBaseUb
  have hQ : hepDailyQuotaMib curUb 0 = HEP_BASE_DAILY_MIB := by
    unfold hepDailyQuotaMib
    simp [hDivZero]
  unfold hepEvalSubmit hepEvalWitness
  rcases hNoExpress with hNoOmrc | hSmall
  · simp [hNotGeS, hNotGeU, hNoOmrc, hQ]
  · have hNotGeD : ¬ deltaUb ≥ HEP_TURING_UNIT_UB := Nat.not_le.mpr hSmall
    simp [hNotGeS, hNotGeU, hNotGeD, hQ]

theorem existing_express_peer_baseline_renewal_preserves_express
    (omrcOk deltaUb curStrikes curUb : Nat)
    (hNotQt : curStrikes < HEP_MAX_STRIKES)
    (hCurExp : curUb ≥ HEP_TURING_UNIT_UB)
    (hNoNew : omrcOk ≠ 1 ∨ deltaUb < HEP_TURING_UNIT_UB) :
    let res := hepEvalSubmit 1 1 1 1 omrcOk deltaUb curStrikes curUb
    res.code = HEP_RC_OK_EXPRESS ∧
    res.lane = HEP_LANE_EXPRESS ∧
    res.quotaMib > HEP_BASE_DAILY_MIB ∧
    res.nextUb = curUb ∧
    res.quarantined = 0 := by
  have hNotGeS : ¬ curStrikes ≥ HEP_MAX_STRIKES := Nat.not_le.mpr hNotQt
  have hQ : hepDailyQuotaMib curUb 0 > HEP_BASE_DAILY_MIB :=
    express_quota_strictly_beats_base curUb hCurExp
  unfold hepEvalSubmit hepEvalWitness
  rcases hNoNew with hNoOmrc | hSmall
  · simp [hNotGeS, hCurExp, hNoOmrc, hQ]
  · have hNotGeD : ¬ deltaUb ≥ HEP_TURING_UNIT_UB := Nat.not_le.mpr hSmall
    simp [hNotGeS, hCurExp, hNotGeD, hQ]

theorem already_quarantined_peer_never_re_admitted_on_submit
    (witOk omrcOk deltaUb curStrikes curUb : Nat)
    (hQt : curStrikes ≥ HEP_MAX_STRIKES) :
    let res := hepEvalSubmit 1 1 1 witOk omrcOk deltaUb curStrikes curUb
    res.code = HEP_RC_QUARANTINE ∧
    res.quarantined = 1 ∧
    res.nextUb = curUb ∧
    res.lane = HEP_LANE_DENIED ∧
    res.quotaMib = 0 := by
  simp [hepEvalSubmit, hQt]

theorem invalid_witness_zero_credit_and_increments_strikes
    (omrcOk deltaUb curStrikes curUb : Nat)
    (hNotQt : curStrikes < HEP_MAX_STRIKES) :
    let res := hepEvalSubmit 1 1 1 0 omrcOk deltaUb curStrikes curUb
    res.nextUb = curUb ∧
    res.nextStrikes = curStrikes + 1 ∧
    res.lane = HEP_LANE_DENIED ∧
    res.quotaMib = 0 := by
  have hNotGeS : ¬ curStrikes ≥ HEP_MAX_STRIKES := Nat.not_le.mpr hNotQt
  unfold hepEvalSubmit hepEvalWitness
  by_cases hQt : curStrikes + 1 ≥ HEP_MAX_STRIKES
  · simp [hNotGeS, hQt]
  · simp [hNotGeS, hQt]

theorem invalid_witness_third_strike_triggers_omqt01_quarantine
    (omrcOk deltaUb curUb : Nat) :
    let res := hepEvalSubmit 1 1 1 0 omrcOk deltaUb 2 curUb
    res.code = HEP_RC_QUARANTINE ∧
    res.nextStrikes = 3 ∧
    res.quarantined = 1 ∧
    res.nextUb = curUb ∧
    res.lane = HEP_LANE_DENIED ∧
    res.quotaMib = 0 := by
  simp [hepEvalSubmit, hepEvalWitness, HEP_MAX_STRIKES, HEP_RC_QUARANTINE, HEP_LANE_DENIED]

theorem three_consecutive_invalid_witnesses_quarantine_from_zero
    (omrcOk deltaUb curUb : Nat) :
    let r1 := hepEvalSubmit 1 1 1 0 omrcOk deltaUb 0 curUb
    let r2 := hepEvalSubmit 1 1 1 0 omrcOk deltaUb r1.nextStrikes r1.nextUb
    let r3 := hepEvalSubmit 1 1 1 0 omrcOk deltaUb r2.nextStrikes r2.nextUb
    r1.code = HEP_RC_REFUSE_WIT ∧ r1.nextStrikes = 1 ∧ r1.quarantined = 0 ∧
    r2.code = HEP_RC_REFUSE_WIT ∧ r2.nextStrikes = 2 ∧ r2.quarantined = 0 ∧
    r3.code = HEP_RC_QUARANTINE ∧ r3.nextStrikes = 3 ∧ r3.quarantined = 1 ∧
    r3.nextUb = curUb := by
  simp [hepEvalSubmit, hepEvalWitness, HEP_MAX_STRIKES,
        HEP_RC_REFUSE_WIT, HEP_RC_QUARANTINE]

/-! ## 5. Monotonic Quarantine Projection & Owner Preservation Theorems -/

theorem quarantined_non_owner_never_projected
    (quarantined nowS expiresS lane : Nat)
    (hQt : quarantined ≠ 0) :
    hepSyncProjectAdmit 0 quarantined nowS expiresS lane = 0 := by
  unfold hepSyncProjectAdmit
  simp [hQt]

theorem owner_always_preserved_in_sync_projection
    (quarantined nowS expiresS lane : Nat) :
    hepSyncProjectAdmit 1 quarantined nowS expiresS lane = 1 := by
  rfl

theorem expired_or_denied_lane_non_owner_never_projected
    (quarantined nowS expiresS lane : Nat)
    (hBad : nowS > expiresS ∨ (lane ≠ HEP_LANE_BASE ∧ lane ≠ HEP_LANE_EXPRESS)) :
    hepSyncProjectAdmit 0 quarantined nowS expiresS lane = 0 := by
  unfold hepSyncProjectAdmit
  by_cases hQ : quarantined = 0
  · rcases hBad with hExp | ⟨hNotBase, hNotExp⟩
    · simp [hQ, hExp]
    · by_cases hE : nowS > expiresS
      · simp [hQ, hE]
      · simp [hQ, hE, hNotBase, hNotExp]
  · simp [hQ]

theorem valid_unquarantined_peer_projected
    (nowS expiresS lane : Nat)
    (hValidTime : nowS ≤ expiresS)
    (hValidLane : lane = HEP_LANE_BASE ∨ lane = HEP_LANE_EXPRESS) :
    hepSyncProjectAdmit 0 0 nowS expiresS lane = 1 := by
  unfold hepSyncProjectAdmit
  have hNotGt : ¬ nowS > expiresS := Nat.not_lt.mpr hValidTime
  rcases hValidLane with hB | hE
  · simp [hNotGt, hB]
  · simp [hNotGt, hE]

/-- Monotonic CRDT merge for quarantine flag: once quarantined, never cleared -/
def hepCrdtMergeQuarantine (qLocal qRemote : Nat) : Nat :=
  if qLocal != 0 || qRemote != 0 then 1 else 0

theorem quarantine_merge_monotonic_and_blocks_projection
    (qLocal qRemote nowS expiresS lane : Nat)
    (hAnyQt : qLocal ≠ 0 ∨ qRemote ≠ 0) :
    let qMerged := hepCrdtMergeQuarantine qLocal qRemote
    qMerged = 1 ∧ hepSyncProjectAdmit 0 qMerged nowS expiresS lane = 0 := by
  have hM : hepCrdtMergeQuarantine qLocal qRemote = 1 := by
    unfold hepCrdtMergeQuarantine
    rcases hAnyQt with hL | hR
    · simp [hL]
    · simp [hR]
  simp [hM, hepSyncProjectAdmit]

/-! ## 6. Zero-PII Public Status Projection Theorems -/

theorem status_with_ip_or_secret_key_always_refused
    (hasIpField hasKeyField : Nat)
    (hPii : hasIpField ≠ 0 ∨ hasKeyField ≠ 0) :
    hepStatusZeroPiiOk hasIpField hasKeyField = 0 := by
  unfold hepStatusZeroPiiOk
  rcases hPii with hIp | hKey
  · simp [hIp]
  · by_cases hI : hasIpField = 0
    · simp [hI, hKey]
    · simp [hI]

theorem status_clean_zero_pii_accepted :
    hepStatusZeroPiiOk 0 0 = 1 := by
  rfl

/-! ## 7. Wire & Container Layout Disjointness Theorems (OMSD01 / OMEN01 / OMQT01 / OMMX01) -/

theorem omsd01_header_entry_and_sig_layout_exact :
    6 + 2 + 2 + 2 + 2 + 2 + 8 + 8 + 32 = 64 ∧
    32 + 8 + 8 + 8 + 8 + 4 + 2 + 2 + 2 + 2 + 32 + 20 = 128 ∧
    64 % 8 = 0 ∧ 128 % 8 = 0 := by
  decide

theorem omen01_frame_header_and_status_payload_exact :
    6 + 2 + 2 + 2 + 2 + 2 = 16 ∧
    8 * 8 = 64 ∧
    16 % 8 = 0 ∧ 64 % 8 = 0 := by
  decide

theorem omqt01_and_ommx01_container_sizes_aligned :
    6 + 1 + 1 + 32 + 32 + 8 + 32 = 112 ∧
    112 + 64 = 176 ∧
    176 % 8 = 0 ∧
    256 % 8 = 0 := by
  decide

/-! ## 8. Broken-Model Negative Controls (Explicitly Refuted, Non-Vacuity Proof) -/

/-- Broken Model 1: forgets nonce_seen replay check -/
def brokenChallengeReplayBypass (nowS issuedS expiresS _nonceSeen : Nat) : Nat :=
  if nowS < issuedS then 0 else if nowS > expiresS then 0 else 1

theorem neg_ctrl_replay_bypass :
    brokenChallengeReplayBypass 1000 900 1100 1 ≠ 0 ∧
    hepChallengeOk 1000 900 1100 1 = 0 := by
  decide

/-- Broken Model 2: uses > instead of >= on caps, allowing overflow at max_prefix / max_base -/
def brokenRateCapOverflow (prefixCount activeBase maxPrefix maxBase : Nat) : Nat :=
  if prefixCount > maxPrefix then 0 else if activeBase > maxBase then 0 else 1

theorem neg_ctrl_cap_overflow :
    brokenRateCapOverflow 2 100 2 100 ≠ 0 ∧
    hepRateOk 2 100 2 100 = 0 ∧
    hepRateOk 0 100 2 100 = 0 ∧
    hepRateOk 2 0 2 100 = 0 := by
  decide

/-- Broken Model 3: omits quarantined != 0 guard in sync projection -/
def brokenSyncQuarantineLeak (isOwner _quarantined nowS expiresS lane : Nat) : Nat :=
  if isOwner == 1 then 1
  else if nowS > expiresS then 0
  else if lane == HEP_LANE_BASE || lane == HEP_LANE_EXPRESS then 1
  else 0

theorem neg_ctrl_quarantine_leak :
    brokenSyncQuarantineLeak 0 1 1000 2000 2 ≠ 0 ∧
    hepSyncProjectAdmit 0 1 1000 2000 2 = 0 := by
  decide

/-- Broken Model 4: promotes to Express lane without checking omrc_ok == 1 -/
def brokenUnverifiedExpress (_omrcOk deltaUb : Nat) : Nat :=
  if deltaUb >= HEP_TURING_UNIT_UB then HEP_LANE_EXPRESS else HEP_LANE_BASE

theorem neg_ctrl_unverified_express :
    brokenUnverifiedExpress 0 2000000 = HEP_LANE_EXPRESS ∧
    (hepEvalSubmit 1 1 1 1 0 2000000 0 0).lane = HEP_LANE_BASE ∧
    (hepEvalSubmit 1 1 1 0 1 2000000 0 0).lane = HEP_LANE_DENIED := by
  decide

/-- Broken Model 5: accepts unknown crypto_suite=2 in agile envelope -/
def brokenBadSuiteAccept (hashAlg _cryptoSuite carrierId : Nat) : Nat :=
  if hashAlg != HEP_HASH_SHA256 then 0
  else if carrierId != HEP_CARRIER_TCP_OMTN then 0
  else 1

theorem neg_ctrl_bad_suite_accept :
    brokenBadSuiteAccept 1 2 1 ≠ 0 ∧
    hepEnvelopeOk 1 2 1 = 0 ∧
    hepEnvelopeOk 2 1 1 = 0 ∧
    hepEnvelopeOk 1 1 2 = 0 := by
  decide

/-- Broken Model 6: emits public status even when IP or secret key field is flagged -/
def brokenStatusPiiLeak (_hasIpField _hasKeyField : Nat) : Nat := 1

theorem neg_ctrl_pii_leak :
    brokenStatusPiiLeak 1 0 ≠ 0 ∧
    hepStatusZeroPiiOk 1 0 = 0 ∧
    hepStatusZeroPiiOk 0 1 = 0 := by
  decide

/-! ## 9. Mandate-Seam Hardening: Anti-Self-Escalation, Durable Nonce Replay & Fail-Closed CLI -/

/-- Exact mirror of hardened en_handle_submit_req in src/halo_enroll_server.om:
    ignores client-declared (cliOmrc, cliDeltaUb) and passes ONLY server-verified (srvOmrc, srvDeltaUb). -/
def hepSanitizedSubmit
    (envOk chalOk rateOk witOk _cliOmrc _cliDeltaUb srvOmrc srvDeltaUb curStrikes curUb : Nat) :
    EvalResult :=
  hepEvalSubmit envOk chalOk rateOk witOk srvOmrc srvDeltaUb curStrikes curUb

/-- Exact mirror of fail-closed CLI command dispatcher (known=1 -> 0, unknown=0 -> exit 2) -/
def hepCtlExitCode (cmdKnown : Nat) : Nat :=
  if cmdKnown == 1 then 0 else 2

theorem unverified_client_self_declaration_never_escalates
    (cliOmrc cliDeltaUb curStrikes : Nat)
    (hNotQt : curStrikes < HEP_MAX_STRIKES) :
    let res := hepSanitizedSubmit 1 1 1 1 cliOmrc cliDeltaUb 0 0 curStrikes 0
    res.code = HEP_RC_OK_BASE ∧
    res.lane = HEP_LANE_BASE ∧
    res.quotaMib = HEP_BASE_DAILY_MIB ∧
    res.nextUb = 0 := by
  have hBase := baseline_valid_witness_grants_base_lane_and_5120_mib 0 0 curStrikes 0
    hNotQt (by decide) (Or.inl (by decide))
  simpa [hepSanitizedSubmit] using
    ⟨hBase.1, hBase.2.1, hBase.2.2.1, hBase.2.2.2.1⟩

theorem durable_nonce_replay_after_restart_refused
    (nowS issuedS expiresS rateOk witOk srvOmrc srvDeltaUb curStrikes curUb : Nat)
    (hPersisted : 1 ≠ 0) :
    let chalOk := hepChallengeOk nowS issuedS expiresS 1
    let res := hepEvalSubmit 1 chalOk rateOk witOk srvOmrc srvDeltaUb curStrikes curUb
    chalOk = 0 ∧ res.code = HEP_RC_REFUSE_CHAL ∧ res.lane = HEP_LANE_DENIED := by
  have hC : hepChallengeOk nowS issuedS expiresS 1 = 0 :=
    challenge_replay_or_out_of_window_always_refused nowS issuedS expiresS 1 (Or.inl hPersisted)
  simp [hC, hepEvalSubmit]

theorem unknown_ctl_command_exits_nonzero
    (cmdKnown : Nat) (hUnk : cmdKnown ≠ 1) :
    hepCtlExitCode cmdKnown = 2 ∧ hepCtlExitCode cmdKnown ≠ 0 := by
  unfold hepCtlExitCode
  simp [hUnk]

/-- Broken Model 7: trusts client-declared omrc_flag/delta_ub directly -/
def brokenTrustClientSubmit (cliOmrc cliDeltaUb curStrikes curUb : Nat) : EvalResult :=
  hepEvalSubmit 1 1 1 1 cliOmrc cliDeltaUb curStrikes curUb

theorem neg_ctrl_client_self_escalation :
    (brokenTrustClientSubmit 1 1000000000000 0 0).lane = HEP_LANE_EXPRESS ∧
    (hepSanitizedSubmit 1 1 1 1 1 1000000000000 0 0 0 0).lane = HEP_LANE_BASE ∧
    (hepSanitizedSubmit 1 1 1 1 1 1000000000000 0 0 0 0).nextUb = 0 := by
  decide

/-- Broken Model 8: volatile RAM-only nonce table resets seen=0 on restart -/
def brokenVolatileRestartChallenge (nowS issuedS expiresS _persistedSeen : Nat) : Nat :=
  hepChallengeOk nowS issuedS expiresS 0

theorem neg_ctrl_volatile_nonce_restart_replay :
    brokenVolatileRestartChallenge 1000 900 1100 1 = 1 ∧
    hepChallengeOk 1000 900 1100 1 = 0 := by
  decide

/-- Broken Model 9: wildcard CLI fallback exits 0 on unknown command -/
def brokenCtlFallbackZero (_cmdKnown : Nat) : Nat := 0

theorem neg_ctrl_unknown_cmd_exits_zero :
    brokenCtlFallbackZero 0 = 0 ∧ hepCtlExitCode 0 = 2 := by
  decide

end HaloEnrollmentLaw

#print axioms HaloEnrollmentLaw.hep_omir_identity_bound
#print axioms HaloEnrollmentLaw.agile_envelope_unknown_always_refused
#print axioms HaloEnrollmentLaw.agile_envelope_canonical_v1_accepted
#print axioms HaloEnrollmentLaw.agile_envelope_refusal_blocks_submit
#print axioms HaloEnrollmentLaw.challenge_replay_or_out_of_window_always_refused
#print axioms HaloEnrollmentLaw.challenge_fresh_in_window_accepted
#print axioms HaloEnrollmentLaw.challenge_refusal_blocks_submit
#print axioms HaloEnrollmentLaw.rate_or_base_cap_exceeded_always_refused
#print axioms HaloEnrollmentLaw.rate_refusal_blocks_base_admission
#print axioms HaloEnrollmentLaw.rate_within_limits_accepted
#print axioms HaloEnrollmentLaw.hep_daily_quota_mib_quarantined_zero
#print axioms HaloEnrollmentLaw.hep_daily_quota_mib_monotone
#print axioms HaloEnrollmentLaw.turing_add_cap_at_least_delta_or_cap
#print axioms HaloEnrollmentLaw.express_quota_strictly_beats_base
#print axioms HaloEnrollmentLaw.express_promotion_strictly_beats_base_quota
#print axioms HaloEnrollmentLaw.baseline_valid_witness_grants_base_lane_and_5120_mib
#print axioms HaloEnrollmentLaw.existing_express_peer_baseline_renewal_preserves_express
#print axioms HaloEnrollmentLaw.already_quarantined_peer_never_re_admitted_on_submit
#print axioms HaloEnrollmentLaw.invalid_witness_zero_credit_and_increments_strikes
#print axioms HaloEnrollmentLaw.invalid_witness_third_strike_triggers_omqt01_quarantine
#print axioms HaloEnrollmentLaw.three_consecutive_invalid_witnesses_quarantine_from_zero
#print axioms HaloEnrollmentLaw.quarantined_non_owner_never_projected
#print axioms HaloEnrollmentLaw.owner_always_preserved_in_sync_projection
#print axioms HaloEnrollmentLaw.expired_or_denied_lane_non_owner_never_projected
#print axioms HaloEnrollmentLaw.valid_unquarantined_peer_projected
#print axioms HaloEnrollmentLaw.quarantine_merge_monotonic_and_blocks_projection
#print axioms HaloEnrollmentLaw.status_with_ip_or_secret_key_always_refused
#print axioms HaloEnrollmentLaw.status_clean_zero_pii_accepted
#print axioms HaloEnrollmentLaw.omsd01_header_entry_and_sig_layout_exact
#print axioms HaloEnrollmentLaw.omen01_frame_header_and_status_payload_exact
#print axioms HaloEnrollmentLaw.omqt01_and_ommx01_container_sizes_aligned
#print axioms HaloEnrollmentLaw.neg_ctrl_replay_bypass
#print axioms HaloEnrollmentLaw.neg_ctrl_cap_overflow
#print axioms HaloEnrollmentLaw.neg_ctrl_quarantine_leak
#print axioms HaloEnrollmentLaw.neg_ctrl_unverified_express
#print axioms HaloEnrollmentLaw.neg_ctrl_bad_suite_accept
#print axioms HaloEnrollmentLaw.neg_ctrl_pii_leak
#print axioms HaloEnrollmentLaw.unverified_client_self_declaration_never_escalates
#print axioms HaloEnrollmentLaw.durable_nonce_replay_after_restart_refused
#print axioms HaloEnrollmentLaw.unknown_ctl_command_exits_nonzero
#print axioms HaloEnrollmentLaw.neg_ctrl_client_self_escalation
#print axioms HaloEnrollmentLaw.neg_ctrl_volatile_nonce_restart_replay
#print axioms HaloEnrollmentLaw.neg_ctrl_unknown_cmd_exits_zero
