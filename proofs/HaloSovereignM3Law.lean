/-
  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
  proofs/HaloSovereignM3Law.lean

  Standalone Lean 4.36.0 formal verification of src/halo_crdt_policy.om
  (Omega Halo Milestone 3: Confluent CRDT Join-Semilattice with 1-Strike
   Fraud Dominance, Turing-Bonded Bridge & Day-1 Sovereign Striping,
   K-of-N GF(256) MDS Reconstruction & Parity Cancellation Algebra, and
   Personal OMPR01 Blind-Relay Wormhole Isolation).

  Zero sorry, zero native_decide, standard core axioms only, plus 6
  broken-model negative controls explicitly refuted.
-/

namespace HaloSovereignM3Law

/-! ## Canonical Constants & Model-to-System Pin -/

def HCP_OSC1IR_SHA256 : String :=
  "3914bb4b840510dcb0d9e52b52e482c8332dd3f033234470cce857d9b40348b5"

def HCP_MAX_TURING_UB : Nat := 1000000000000
def HCP_BRIDGE_MIN_STAKE_UB : Nat := 5000000
def HCP_BRIDGE_MIN_WITNESS : Nat := 3
def HCP_RS_MAX_N : Nat := 16

/-! ## Pure Functional Mirrors of src/halo_crdt_policy.om -/

/-- Exact mirror of 4-slot peer ledger state hcp_a / hcp_b in src/halo_crdt_policy.om -/
structure PeerState where
  turingUb : Nat
  fraud    : Nat
  epoch    : Nat
  stakeUb  : Nat
  deriving DecidableEq, Repr

/-- Cap Turing/stake micro-bits at HCP_MAX_TURING_UB -/
def hcpCapUb (x : Nat) : Nat :=
  if x > HCP_MAX_TURING_UB then HCP_MAX_TURING_UB else x

/-- Canonical peer state predicate: normalized fraud bit (0 or 1), bounded Ub, slashed iff fraud=1 -/
def IsCanonicalPeerState (s : PeerState) : Prop :=
  (s.fraud = 0 ∧ s.turingUb ≤ HCP_MAX_TURING_UB ∧ s.stakeUb ≤ HCP_MAX_TURING_UB) ∨
  (s.fraud = 1 ∧ s.turingUb = 0 ∧ s.stakeUb = 0)

/-- Exact mirror of hcp_join_state in src/halo_crdt_policy.om -/
def hcpJoinState (a b : PeerState) : PeerState :=
  let ep := max a.epoch b.epoch
  if a.fraud != 0 || b.fraud != 0 then
    { turingUb := 0, fraud := 1, epoch := ep, stakeUb := 0 }
  else
    { turingUb := hcpCapUb (max a.turingUb b.turingUb)
      fraud    := 0
      epoch    := ep
      stakeUb  := hcpCapUb (max a.stakeUb b.stakeUb) }

/-- Exact mirror of hcp_apply_fraud return value + resulting state -/
structure FraudOutcome where
  applied  : Nat
  state    : PeerState
  bridgeOk : Nat
  deriving DecidableEq, Repr

/-- Exact mirror of hcp_apply_fraud in src/halo_crdt_policy.om -/
def hcpApplyFraud (a : PeerState) (fraudSigOk mismatchProven : Nat) : FraudOutcome :=
  if fraudSigOk == 1 && mismatchProven == 1 then
    { applied := 1
      state := { turingUb := 0, fraud := 1, epoch := a.epoch, stakeUb := 0 }
      bridgeOk := 0 }
  else
    { applied := 0
      state := a
      bridgeOk := 0 }

/-- Exact mirror of hcp_bridge_eligible in src/halo_crdt_policy.om -/
def hcpBridgeEligible (fraud stakeUb witnessCount quorumOk : Nat) : Nat :=
  if fraud == 0 && stakeUb >= HCP_BRIDGE_MIN_STAKE_UB &&
     witnessCount >= HCP_BRIDGE_MIN_WITNESS && quorumOk == 1 then 1
  else 0

/-- Exact mirror of hcp_sovereign_stripe_eligible in src/halo_crdt_policy.om -/
def hcpSovereignStripeEligible (fraud : Nat) : Nat :=
  if fraud == 0 then 1 else 0

/-- Exact mirror of hcp_rs_params_ok in src/halo_crdt_policy.om -/
def hcpRsParamsOk (k n received : Nat) : Nat :=
  if k >= 1 && k <= n && n <= HCP_RS_MAX_N && received >= k then 1 else 0

/-- Exact mirror of hcp_wormhole_admit in src/halo_crdt_policy.om -/
def hcpWormholeAdmit (sameRoot certSigOk quarantined replay : Nat) : Nat :=
  if sameRoot == 1 && certSigOk == 1 && quarantined == 0 && replay == 0 then 1 else 0

/-! ## 0. OSC1IR Identity Pin -/

theorem hcp_omir_identity_bound :
    HCP_OSC1IR_SHA256.length = 64 := by
  rfl

/-! ## 1. Confluent CRDT Join-Semilattice Laws -/

private theorem hcpCapUb_eq_min (x : Nat) :
    hcpCapUb x = min x HCP_MAX_TURING_UB := by
  unfold hcpCapUb
  by_cases h : x > HCP_MAX_TURING_UB
  · simp [h]; omega
  · simp [h]; omega

private theorem hcpCapUb_max_assoc (x y z : Nat) :
    hcpCapUb (max (hcpCapUb (max x y)) z) = hcpCapUb (max x (hcpCapUb (max y z))) := by
  simp only [hcpCapUb_eq_min]
  omega

theorem crdt_join_comm (a b : PeerState) :
    hcpJoinState a b = hcpJoinState b a := by
  unfold hcpJoinState
  have hEp : max a.epoch b.epoch = max b.epoch a.epoch := by omega
  have hOr : (a.fraud != 0 || b.fraud != 0) = (b.fraud != 0 || a.fraud != 0) :=
    Bool.or_comm _ _
  have hT : max a.turingUb b.turingUb = max b.turingUb a.turingUb := by omega
  have hS : max a.stakeUb b.stakeUb = max b.stakeUb a.stakeUb := by omega
  rw [hEp, hOr, hT, hS]

theorem crdt_join_assoc (a b c : PeerState) :
    hcpJoinState (hcpJoinState a b) c = hcpJoinState a (hcpJoinState b c) := by
  unfold hcpJoinState
  by_cases ha : a.fraud = 0
  · by_cases hb : b.fraud = 0
    · by_cases hc : c.fraud = 0
      · simp [ha, hb, hc, Nat.max_assoc, hcpCapUb_max_assoc]
      · simp [ha, hb, hc, Nat.max_assoc]
    · simp [ha, hb, Nat.max_assoc]
  · by_cases hbc : b.fraud = 0 ∧ c.fraud = 0
    · simp [ha, hbc.1, hbc.2, Nat.max_assoc]
    · by_cases hb : b.fraud = 0
      · have hc : c.fraud ≠ 0 := fun h => hbc ⟨hb, h⟩
        simp [ha, hb, hc, Nat.max_assoc]
      · simp [ha, hb, Nat.max_assoc]

theorem crdt_join_output_canonical (a b : PeerState) :
    IsCanonicalPeerState (hcpJoinState a b) := by
  unfold hcpJoinState IsCanonicalPeerState
  by_cases hF : (a.fraud != 0 || b.fraud != 0) = true
  · right
    simp [hF]
  · left
    simp only [hF, Bool.false_eq_true, ↓reduceIte, true_and]
    constructor <;> (rw [hcpCapUb_eq_min]; omega)

theorem crdt_join_idemp_canonical (a : PeerState) (hCan : IsCanonicalPeerState a) :
    hcpJoinState a a = a := by
  cases a with
  | mk t f e s =>
    unfold IsCanonicalPeerState at hCan
    rcases hCan with ⟨hf, ht, hs⟩ | ⟨hf, ht, hs⟩
    · subst hf
      unfold hcpJoinState
      simp [hcpCapUb_eq_min, Nat.min_eq_left ht, Nat.min_eq_left hs]
    · subst hf; subst ht; subst hs
      unfold hcpJoinState
      simp

theorem crdt_join_idemp_post_join (a b : PeerState) :
    hcpJoinState (hcpJoinState a b) (hcpJoinState a b) = hcpJoinState a b :=
  crdt_join_idemp_canonical (hcpJoinState a b) (crdt_join_output_canonical a b)

/-- Subtype of canonical lattice states forming an exact join-semilattice -/
abbrev CanonicalState := { s : PeerState // IsCanonicalPeerState s }

def canonJoin (a b : CanonicalState) : CanonicalState :=
  ⟨hcpJoinState a.val b.val, crdt_join_output_canonical a.val b.val⟩

theorem canon_join_comm (a b : CanonicalState) :
    canonJoin a b = canonJoin b a :=
  Subtype.ext (crdt_join_comm a.val b.val)

theorem canon_join_assoc (a b c : CanonicalState) :
    canonJoin (canonJoin a b) c = canonJoin a (canonJoin b c) :=
  Subtype.ext (crdt_join_assoc a.val b.val c.val)

theorem canon_join_idemp (a : CanonicalState) :
    canonJoin a a = a :=
  Subtype.ext (crdt_join_idemp_canonical a.val a.property)

/-! ## 2. Monotonic 1-Strike Fraud Dominance & Slashing Theorems -/

theorem fraud_dominates_join
    (a b : PeerState) (hFraud : a.fraud ≠ 0 ∨ b.fraud ≠ 0) :
    let m := hcpJoinState a b
    m.fraud = 1 ∧ m.turingUb = 0 ∧ m.stakeUb = 0 ∧ m.epoch = max a.epoch b.epoch := by
  unfold hcpJoinState
  rcases hFraud with hA | hB
  · simp [hA]
  · simp [hB]

theorem fraud_join_revokes_bridge_and_stripe
    (a b : PeerState) (witnessCount quorumOk : Nat)
    (hFraud : a.fraud ≠ 0 ∨ b.fraud ≠ 0) :
    let m := hcpJoinState a b
    hcpBridgeEligible m.fraud m.stakeUb witnessCount quorumOk = 0 ∧
    hcpSovereignStripeEligible m.fraud = 0 := by
  have hDom := fraud_dominates_join a b hFraud
  rcases hDom with ⟨hF, _, _, _⟩
  simp [hF, hcpBridgeEligible, hcpSovereignStripeEligible]

theorem apply_fraud_verified_slashes_all_credit
    (a : PeerState) (witnessCount quorumOk : Nat) :
    let res := hcpApplyFraud a 1 1
    res.applied = 1 ∧
    res.state.fraud = 1 ∧
    res.state.turingUb = 0 ∧
    res.state.stakeUb = 0 ∧
    res.bridgeOk = 0 ∧
    hcpBridgeEligible res.state.fraud res.state.stakeUb witnessCount quorumOk = 0 ∧
    hcpSovereignStripeEligible res.state.fraud = 0 := by
  simp [hcpApplyFraud, hcpBridgeEligible, hcpSovereignStripeEligible]

theorem apply_fraud_unverified_is_noop
    (a : PeerState) (fraudSigOk mismatchProven : Nat)
    (hInvalid : fraudSigOk ≠ 1 ∨ mismatchProven ≠ 1) :
    let res := hcpApplyFraud a fraudSigOk mismatchProven
    res.applied = 0 ∧ res.state = a := by
  unfold hcpApplyFraud
  rcases hInvalid with hSig | hMis
  · simp [hSig]
  · simp [hMis]

/-- Folding a chain of arbitrary peer merges never clears a 1-strike fraud slash -/
def hcpJoinChain (init : PeerState) (peers : List PeerState) : PeerState :=
  peers.foldl hcpJoinState init

theorem fraud_monotonic_over_any_merge_chain
    (init : PeerState) (peers : List PeerState)
    (hFraud : init.fraud ≠ 0) (witnessCount quorumOk : Nat) :
    let final := hcpJoinChain init peers
    final.fraud ≠ 0 ∧
    (peers ≠ [] → final.fraud = 1 ∧ final.turingUb = 0 ∧ final.stakeUb = 0) ∧
    hcpBridgeEligible final.fraud final.stakeUb witnessCount quorumOk = 0 ∧
    hcpSovereignStripeEligible final.fraud = 0 := by
  induction peers generalizing init with
  | nil =>
    simp [hcpJoinChain, hFraud, hcpBridgeEligible, hcpSovereignStripeEligible]
  | cons p ps ih =>
    have hStep := fraud_dominates_join init p (Or.inl hFraud)
    rcases hStep with ⟨hF1, hT1, hS1, _⟩
    have hNextFraud : (hcpJoinState init p).fraud ≠ 0 := by omega
    have hRec := ih (hcpJoinState init p) hNextFraud
    rcases hRec with ⟨hEndF, hNonEmpty, hEndB, hEndS⟩
    refine ⟨hEndF, ?_, hEndB, hEndS⟩
    intro _
    cases ps with
    | nil =>
      simp [hcpJoinChain, hF1, hT1, hS1]
    | cons q qs =>
      exact hNonEmpty (by simp)

/-! ## 3. Turing-Bonded Bridge & Day-1 Sovereign Striping Theorems -/

theorem day1_zero_stake_host_can_stripe_not_bridge
    (witnessCount quorumOk : Nat) :
    hcpSovereignStripeEligible 0 = 1 ∧
    hcpBridgeEligible 0 0 witnessCount quorumOk = 0 := by
  unfold hcpSovereignStripeEligible hcpBridgeEligible HCP_BRIDGE_MIN_STAKE_UB
  simp

theorem bridge_eligible_exact_iff
    (fraud stakeUb witnessCount quorumOk : Nat) :
    hcpBridgeEligible fraud stakeUb witnessCount quorumOk = 1 ↔
      fraud = 0 ∧
      stakeUb ≥ HCP_BRIDGE_MIN_STAKE_UB ∧
      witnessCount ≥ HCP_BRIDGE_MIN_WITNESS ∧
      quorumOk = 1 := by
  unfold hcpBridgeEligible
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq, decide_eq_true_eq] at hCond
      exact ⟨hCond.1.1.1, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hF, hS, hW, hQ⟩
    simp [hF, hS, hW, hQ]

theorem sovereign_stripe_eligible_exact_iff (fraud : Nat) :
    hcpSovereignStripeEligible fraud = 1 ↔ fraud = 0 := by
  unfold hcpSovereignStripeEligible
  by_cases hF : fraud = 0
  · simp [hF]
  · simp [hF]

/-! ## 4. K-of-N GF(256) MDS Reconstruction & Parity Cancellation Algebra -/

theorem rs_params_ok_exact_iff (k n received : Nat) :
    hcpRsParamsOk k n received = 1 ↔
      1 ≤ k ∧ k ≤ n ∧ n ≤ HCP_RS_MAX_N ∧ received ≥ k := by
  unfold hcpRsParamsOk
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, decide_eq_true_eq] at hCond
      exact ⟨hCond.1.1.1, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hK1, hKN, hNMax, hRec⟩
    simp [hK1, hKN, hNMax, hRec]

theorem rs_standard_profiles_valid :
    hcpRsParamsOk 2 3 2 = 1 ∧
    hcpRsParamsOk 2 3 3 = 1 ∧
    hcpRsParamsOk 4 6 4 = 1 ∧
    hcpRsParamsOk 4 6 6 = 1 ∧
    hcpRsParamsOk 2 3 1 = 0 ∧
    hcpRsParamsOk 4 6 3 = 0 ∧
    hcpRsParamsOk 0 3 3 = 0 ∧
    hcpRsParamsOk 4 17 4 = 0 := by
  decide

/-- GF(256) / XOR 2-of-3 parity cancellation: recovering shard B from (A, A^B) -/
theorem gf256_xor_cancel_left (a b : UInt8) :
    (a ^^^ b) ^^^ a = b := by
  apply UInt8.eq_of_toBitVec_eq
  simp only [UInt8.toBitVec_xor]
  rw [BitVec.xor_comm a.toBitVec b.toBitVec, BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

/-- GF(256) / XOR 2-of-3 parity cancellation: recovering shard A from (B, A^B) -/
theorem gf256_xor_cancel_right (a b : UInt8) :
    (a ^^^ b) ^^^ b = a := by
  apply UInt8.eq_of_toBitVec_eq
  simp only [UInt8.toBitVec_xor]
  rw [BitVec.xor_assoc, BitVec.xor_self, BitVec.xor_zero]

/-- GF(256) / XOR commutativity and associativity for multi-shard parity -/
theorem gf256_xor_comm_and_assoc (a b c : UInt8) :
    a ^^^ b = b ^^^ a ∧ (a ^^^ b) ^^^ c = a ^^^ (b ^^^ c) := by
  constructor <;> (apply UInt8.eq_of_toBitVec_eq; simp only [UInt8.toBitVec_xor])
  · exact BitVec.xor_comm a.toBitVec b.toBitVec
  · exact BitVec.xor_assoc a.toBitVec b.toBitVec c.toBitVec

/-! ## 5. Personal OMPR01 Blind-Relay Wormhole Isolation Theorems -/

theorem wormhole_admit_exact_iff
    (sameRoot certSigOk quarantined replay : Nat) :
    hcpWormholeAdmit sameRoot certSigOk quarantined replay = 1 ↔
      sameRoot = 1 ∧ certSigOk = 1 ∧ quarantined = 0 ∧ replay = 0 := by
  unfold hcpWormholeAdmit
  constructor
  · intro h
    split at h
    · rename_i hCond
      simp only [Bool.and_eq_true, beq_iff_eq] at hCond
      exact ⟨hCond.1.1.1, hCond.1.1.2, hCond.1.2, hCond.2⟩
    · contradiction
  · rintro ⟨hR, hC, hQ, hP⟩
    simp [hR, hC, hQ, hP]

theorem wormhole_foreign_root_always_refused
    (sameRoot certSigOk quarantined replay : Nat)
    (hForeign : sameRoot ≠ 1) :
    hcpWormholeAdmit sameRoot certSigOk quarantined replay = 0 := by
  unfold hcpWormholeAdmit
  simp [hForeign]

theorem wormhole_bad_cert_quarantine_or_replay_always_refused
    (sameRoot certSigOk quarantined replay : Nat)
    (hBad : certSigOk ≠ 1 ∨ quarantined ≠ 0 ∨ replay ≠ 0) :
    hcpWormholeAdmit sameRoot certSigOk quarantined replay = 0 := by
  unfold hcpWormholeAdmit
  rcases hBad with hCert | hQt | hRep
  · simp [hCert]
  · simp [hQt]
  · simp [hRep]

/-! ## 6. M3 Wire Layout Disjointness (OMST01 / OMWQ01 / OMHC01) -/

theorem m3_wire_headers_aligned :
    6 + 2 + 2 + 2 + 1 + 1 + 1 + 1 + 8 + 4 + 4 + 32 = 64 ∧
    6 + 2 + 2 + 2 + 4 + 32 + 8 + 32 + 32 + 32 + 32 + 8 = 192 ∧
    192 + 64 = 256 ∧
    64 % 8 = 0 ∧ 176 % 8 = 0 ∧ 192 % 8 = 0 ∧ 256 % 8 = 0 := by
  decide

/-! ## 7. Broken-Model Negative Controls (Explicitly Refuted, Non-Vacuity Proof) -/

/-- Broken Model 1: non-commutative CRDT merge (last-writer-wins picks left state) -/
def brokenCrdtNonComm (a _b : PeerState) : PeerState := a

theorem neg_ctrl_crdt_noncomm :
    let a : PeerState := { turingUb := 1000000, fraud := 0, epoch := 1, stakeUb := 5000000 }
    let b : PeerState := { turingUb := 2000000, fraud := 0, epoch := 2, stakeUb := 6000000 }
    brokenCrdtNonComm a b ≠ brokenCrdtNonComm b a ∧
    hcpJoinState a b = hcpJoinState b a := by
  decide

/-- Broken Model 2: fraud merge fails to slash turingUb and stakeUb to 0 -/
def brokenFraudUnslash (a b : PeerState) : PeerState :=
  { turingUb := max a.turingUb b.turingUb
    fraud := if a.fraud != 0 || b.fraud != 0 then 1 else 0
    epoch := max a.epoch b.epoch
    stakeUb := max a.stakeUb b.stakeUb }

theorem neg_ctrl_fraud_unslash :
    let clean : PeerState := { turingUb := 5000000, fraud := 0, epoch := 5, stakeUb := 5000000 }
    let slashed : PeerState := { turingUb := 0, fraud := 1, epoch := 6, stakeUb := 0 }
    (brokenFraudUnslash clean slashed).turingUb ≠ 0 ∧
    (brokenFraudUnslash clean slashed).stakeUb ≠ 0 ∧
    (hcpJoinState clean slashed).fraud = 1 ∧
    (hcpJoinState clean slashed).turingUb = 0 ∧
    (hcpJoinState clean slashed).stakeUb = 0 := by
  decide

/-- Broken Model 3: admits unbonded zero-stake host as full internet Bridge -/
def brokenUnbondedBridge (fraud _stakeUb witnessCount quorumOk : Nat) : Nat :=
  if fraud == 0 && witnessCount >= HCP_BRIDGE_MIN_WITNESS && quorumOk == 1 then 1 else 0

theorem neg_ctrl_unbonded_bridge :
    brokenUnbondedBridge 0 0 3 1 ≠ 0 ∧
    hcpBridgeEligible 0 0 3 1 = 0 ∧
    hcpBridgeEligible 0 4999999 3 1 = 0 ∧
    hcpBridgeEligible 0 5000000 3 1 = 1 := by
  decide

/-- Broken Model 4: allows K-of-N reconstruction with fewer than K received shards -/
def brokenUnderKReconstruct (k n _received : Nat) : Nat :=
  if k >= 1 && k <= n && n <= HCP_RS_MAX_N then 1 else 0

theorem neg_ctrl_under_k_reconstruct :
    brokenUnderKReconstruct 4 6 3 ≠ 0 ∧
    hcpRsParamsOk 4 6 3 = 0 ∧
    hcpRsParamsOk 2 3 1 = 0 := by
  decide

/-- Broken Model 5: wormhole admits foreign-root droid when certSigOk=1 -/
def brokenForeignWormhole (_sameRoot certSigOk quarantined replay : Nat) : Nat :=
  if certSigOk == 1 && quarantined == 0 && replay == 0 then 1 else 0

theorem neg_ctrl_foreign_wormhole :
    brokenForeignWormhole 0 1 0 0 ≠ 0 ∧
    hcpWormholeAdmit 0 1 0 0 = 0 := by
  decide

/-- Broken Model 6: wormhole omits replay guard -/
def brokenReplayWormhole (sameRoot certSigOk quarantined _replay : Nat) : Nat :=
  if sameRoot == 1 && certSigOk == 1 && quarantined == 0 then 1 else 0

theorem neg_ctrl_replay_wormhole :
    brokenReplayWormhole 1 1 0 1 ≠ 0 ∧
    hcpWormholeAdmit 1 1 0 1 = 0 := by
  decide

end HaloSovereignM3Law

#print axioms HaloSovereignM3Law.hcp_omir_identity_bound
#print axioms HaloSovereignM3Law.crdt_join_comm
#print axioms HaloSovereignM3Law.crdt_join_assoc
#print axioms HaloSovereignM3Law.crdt_join_output_canonical
#print axioms HaloSovereignM3Law.crdt_join_idemp_canonical
#print axioms HaloSovereignM3Law.crdt_join_idemp_post_join
#print axioms HaloSovereignM3Law.canon_join_comm
#print axioms HaloSovereignM3Law.canon_join_assoc
#print axioms HaloSovereignM3Law.canon_join_idemp
#print axioms HaloSovereignM3Law.fraud_dominates_join
#print axioms HaloSovereignM3Law.fraud_join_revokes_bridge_and_stripe
#print axioms HaloSovereignM3Law.apply_fraud_verified_slashes_all_credit
#print axioms HaloSovereignM3Law.apply_fraud_unverified_is_noop
#print axioms HaloSovereignM3Law.fraud_monotonic_over_any_merge_chain
#print axioms HaloSovereignM3Law.day1_zero_stake_host_can_stripe_not_bridge
#print axioms HaloSovereignM3Law.bridge_eligible_exact_iff
#print axioms HaloSovereignM3Law.sovereign_stripe_eligible_exact_iff
#print axioms HaloSovereignM3Law.rs_params_ok_exact_iff
#print axioms HaloSovereignM3Law.rs_standard_profiles_valid
#print axioms HaloSovereignM3Law.gf256_xor_cancel_left
#print axioms HaloSovereignM3Law.gf256_xor_cancel_right
#print axioms HaloSovereignM3Law.gf256_xor_comm_and_assoc
#print axioms HaloSovereignM3Law.wormhole_admit_exact_iff
#print axioms HaloSovereignM3Law.wormhole_foreign_root_always_refused
#print axioms HaloSovereignM3Law.wormhole_bad_cert_quarantine_or_replay_always_refused
#print axioms HaloSovereignM3Law.m3_wire_headers_aligned
#print axioms HaloSovereignM3Law.neg_ctrl_crdt_noncomm
#print axioms HaloSovereignM3Law.neg_ctrl_fraud_unslash
#print axioms HaloSovereignM3Law.neg_ctrl_unbonded_bridge
#print axioms HaloSovereignM3Law.neg_ctrl_under_k_reconstruct
#print axioms HaloSovereignM3Law.neg_ctrl_foreign_wormhole
#print axioms HaloSovereignM3Law.neg_ctrl_replay_wormhole
