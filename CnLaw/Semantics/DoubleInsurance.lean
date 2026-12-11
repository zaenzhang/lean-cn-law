import Std

/-! Insurance Law (2015 edition), Article 56(2), (4). All monetary inputs are in fen. -/
namespace CnLaw.Semantics.DoubleInsurance

/-- Established legal identities for one candidate group of separately concluded contracts. -/
structure Risk where
  policyholder : Nat
  subjectMatter : Nat
  interest : Nat
  insuredEvent : Nat
  deriving DecidableEq, Repr

/-- One established, positive effective sum insured per distinct insurer in the candidate group.
    Consolidate the same insurer's cover for the same risk before submitting the ledger. -/
structure Cover where
  insurer : Nat
  risk : Risk
  sumInsuredFen : Nat
  deriving Repr

structure Portfolio where
  rows : List Cover
  valueFen : Nat
  deriving Repr

def totalInsured (rows : List Cover) : Nat := (rows.map Cover.sumInsuredFen).sum

def validLedger (p : Portfolio) : Bool :=
  decide (p.rows.map Cover.insurer).Nodup && p.rows.all (fun r => 0 < r.sumInsuredFen) &&
    (p.rows.isEmpty || 0 < p.valueFen)

def sameRisk : List Cover → Bool
  | [] => true
  | r :: rs => rs.all (fun s => decide (s.risk = r.risk))

/-- Paragraph 4's definition, evaluated on the complete group under ordinary property insurance. -/
def Qualifies (p : Portfolio) : Prop :=
  validLedger p = true ∧ 2 ≤ p.rows.length ∧ sameRisk p.rows = true ∧
  p.valueFen < totalInsured p.rows

instance (p : Portfolio) : Decidable (Qualifies p) := by unfold Qualifies; infer_instance

/-- Marine insurance and other regimes require their own applicable rules. -/
inductive Regime where
  | ordinaryProperty | marine | other | unknown
  deriving DecidableEq, Repr

/-- Completeness concerns all effective insurers for the risk, including those absent from a claim. -/
inductive Roster where
  | complete | incomplete | unknown
  deriving DecidableEq, Repr

inductive Terms where
  | unresolved | statutoryDefault | otherAgreement
  deriving DecidableEq, Repr

/-- Each identified insurer pays its numerator divided by the common denominator, in fen. -/
structure Allocation where
  denominator : Nat
  positive : 0 < denominator
  numerators : List (Nat × Nat)
  deriving DecidableEq, Repr

inductive Decision where
  | pending
  | outsideRegime
  | invalidLedger
  | outsideDefinition
  | aboveCeiling (valueFen : Nat)
  | referToContract (approvedFen : Nat)
  | statutory (allocation : Allocation)
  deriving DecidableEq, Repr

private def proportional (p : Portfolio) (paid : Nat) (h : Qualifies p)
    (_withinValue : paid ≤ p.valueFen) : Allocation :=
  ⟨totalInsured p.rows, Nat.lt_of_le_of_lt (Nat.zero_le _) h.2.2.2,
    p.rows.map (fun r => (r.insurer, paid * r.sumInsuredFen))⟩

/-- Settlement needs every effective insurer for the same risk. Two known insurers can already
    exceed the value, but an incomplete roster leaves their final shares undetermined. -/
def settle (regime : Regime) (roster : Roster) (facts : Option Portfolio)
    (assessedFen : Option Nat) (terms : Terms) : Decision :=
  match regime, roster, facts with
  | .marine, _, _ | .other, _, _ => .outsideRegime
  | .ordinaryProperty, .complete, some p =>
    if h : Qualifies p then
      match assessedFen with
      | none => .pending
      | some amount =>
        if ha : amount > p.valueFen then .aboveCeiling p.valueFen
        else match terms with
          | .unresolved => .pending
          | .otherAgreement => .referToContract amount
          | .statutoryDefault => .statutory (proportional p amount h (Nat.le_of_not_gt ha))
    else if validLedger p then .outsideDefinition else .invalidLedger
  | _, _, _ => .pending

theorem regime_routes (r : Roster) (p : Option Portfolio) (a : Option Nat) (t : Terms) :
    settle .marine r p a t = .outsideRegime ∧ settle .other r p a t = .outsideRegime ∧
    settle .unknown r p a t = .pending := ⟨rfl, rfl, rfl⟩

theorem roster_routes (p : Option Portfolio) (a : Option Nat) (t : Terms) :
    settle .ordinaryProperty .incomplete p a t = .pending ∧
    settle .ordinaryProperty .unknown p a t = .pending := ⟨rfl, rfl⟩

theorem invalid_ledger (p : Portfolio) (h : validLedger p = false) (a : Option Nat)
    (t : Terms) : settle .ordinaryProperty .complete (some p) a t = .invalidLedger := by
  have hn : ¬ Qualifies p := by simp [Qualifies, h]
  simp [settle, hn, h]

theorem outside_definition (p : Portfolio) (a : Option Nat) (t : Terms)
    (hv : validLedger p = true) (hn : ¬ Qualifies p) :
    settle .ordinaryProperty .complete (some p) a t = .outsideDefinition := by simp [settle, hn, hv]

/-- A zero insurance value cannot coexist with an established positive effective cover. -/
theorem zero_value_with_cover (r : Cover) (rs : List Cover) (a : Option Nat) (t : Terms) :
    settle .ordinaryProperty .complete (some ⟨r :: rs, 0⟩) a t = .invalidLedger := by
  apply invalid_ledger
  simp [validLedger]

theorem equality_excluded (p : Portfolio) (h : totalInsured p.rows ≤ p.valueFen) :
    ¬ Qualifies p := fun hp => (Nat.not_lt.mpr h) hp.2.2.2

theorem missing_facts (a : Option Nat) (t : Terms) :
    settle .ordinaryProperty .complete none a t = .pending := rfl

theorem missing_indemnity (p : Portfolio) (h : Qualifies p) (t : Terms) :
    settle .ordinaryProperty .complete (some p) none t = .pending := by simp [settle, h]

theorem cap_all_terms (p : Portfolio) (h : Qualifies p) (a : Nat) (ha : p.valueFen < a)
    (t : Terms) : settle .ordinaryProperty .complete (some p) (some a) t = .aboveCeiling p.valueFen := by
  simp [settle, h, ha]

theorem within_ceiling_routes (p : Portfolio) (h : Qualifies p) (a : Nat) (ha : a ≤ p.valueFen) :
    settle .ordinaryProperty .complete (some p) (some a) .unresolved = .pending ∧
    settle .ordinaryProperty .complete (some p) (some a) .otherAgreement = .referToContract a ∧
    settle .ordinaryProperty .complete (some p) (some a) .statutoryDefault =
      .statutory ⟨totalInsured p.rows, Nat.lt_of_le_of_lt (Nat.zero_le _) h.2.2.2,
        p.rows.map (fun r => (r.insurer, a * r.sumInsuredFen))⟩ := by
  simp [settle, h, Nat.not_lt.mpr ha, proportional]

private theorem allocation_details (g : Regime) (s : Roster) (p : Portfolio) (a : Nat) (t : Terms)
    (out : Allocation) (h : settle g s (some p) (some a) t = .statutory out) :
    out.denominator = totalInsured p.rows ∧
    out.numerators = p.rows.map (fun r => (r.insurer, a * r.sumInsuredFen)) ∧ a ≤ p.valueFen := by
  cases g <;> cases s <;> simp [settle] at h
  split at h
  · split at h
    · contradiction
    · cases t <;> simp at h
      subst out
      exact ⟨rfl, rfl, Nat.le_of_not_gt (by assumption)⟩
  · split at h <;> contradiction

theorem insurer_share (g : Regime) (s : Roster) (p : Portfolio) (a : Nat) (t : Terms)
    (out : Allocation) (h : settle g s (some p) (some a) t = .statutory out)
    (r : Cover) (hr : r ∈ p.rows) :
    (r.insurer, a * r.sumInsuredFen) ∈ out.numerators ∧ out.denominator = totalInsured p.rows := by
  obtain ⟨hd, hn, _⟩ := allocation_details g s p a t out h
  rw [hn]
  exact ⟨List.mem_map.mpr ⟨r, hr, rfl⟩, hd⟩

private theorem weighted_sum (rows : List Cover) (a : Nat) :
    (rows.map (fun r => a * r.sumInsuredFen)).sum = a * totalInsured rows := by
  induction rows with
  | nil => simp [totalInsured]
  | cons r rs ih => simpa [totalInsured, Nat.mul_add] using congrArg (a * r.sumInsuredFen + ·) ih

/-- Every statutory output, for any number of insurers, pays precisely the assessed indemnity
    when the fractions are added, and respects the aggregate value ceiling. -/
theorem statutory_conserves (g : Regime) (s : Roster) (p : Portfolio) (a : Nat) (t : Terms)
    (out : Allocation) (h : settle g s (some p) (some a) t = .statutory out) :
    (out.numerators.map Prod.snd).sum = a * out.denominator ∧ a ≤ p.valueFen := by
  obtain ⟨hd, hn, ha⟩ := allocation_details g s p a t out h
  rw [hd, hn]
  exact ⟨by simpa [List.map_map, Function.comp_def] using weighted_sum p.rows a, ha⟩

private def risk : Risk := ⟨1, 1, 1, 1⟩

private def twoInsurers (a b value : Nat) : Portfolio :=
  ⟨[⟨1, risk, a⟩, ⟨2, risk, b⟩], value⟩

/-- The example in ten-thousand yuan is converted to fen before calling the model. -/
theorem two_insurer_awards :
    let p := twoInsurers 80_000_000 40_000_000 100_000_000
    let d := totalInsured p.rows
    settle .ordinaryProperty .complete (some p) (some 60_000_000) .statutoryDefault =
      .statutory ⟨d, by decide, [(1, 40_000_000 * d), (2, 20_000_000 * d)]⟩ := by decide

private def threeInsurers (a b c : Nat) : Portfolio :=
  ⟨[⟨1, risk, a⟩, ⟨2, risk, b⟩, ⟨3, risk, c⟩], 100⟩

theorem three_equal_awards :
    let p := threeInsurers 50 50 50
    let d := totalInsured p.rows
    settle .ordinaryProperty .complete (some p) (some 90) .statutoryDefault =
      .statutory ⟨d, by decide, [(1, 30 * d), (2, 30 * d), (3, 30 * d)]⟩ := by decide

theorem three_unequal_awards :
    let p := threeInsurers 80 40 60
    let d := totalInsured p.rows
    settle .ordinaryProperty .complete (some p) (some 90) .statutoryDefault =
      .statutory ⟨d, by decide, [(1, 40 * d), (2, 20 * d), (3, 30 * d)]⟩ := by decide

/-- The first two insurers alone could change either qualification or the size of every award. -/
theorem incomplete_pairs_pending :
    settle .ordinaryProperty .incomplete (some (twoInsurers 50 50 100)) (some 90) .statutoryDefault =
      .pending ∧
    settle .ordinaryProperty .incomplete (some (twoInsurers 80 40 100)) (some 90) .statutoryDefault =
      .pending := by decide

theorem definition_boundaries :
    ¬ Qualifies (twoInsurers 80 20 100) ∧
    ¬ Qualifies ⟨[⟨1, risk, 120⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨1, risk, 40⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨2, {risk with policyholder := 2}, 40⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨2, {risk with subjectMatter := 2}, 40⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨2, {risk with interest := 2}, 40⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨2, {risk with insuredEvent := 2}, 40⟩], 100⟩ ∧
    settle .ordinaryProperty .complete (some (threeInsurers 80 40 0)) (some 90) .statutoryDefault =
      .invalidLedger ∧
    Qualifies (twoInsurers 80 21 100) := by decide

theorem fractional_fen :
    settle .ordinaryProperty .complete (some (twoInsurers 1 1 1)) (some 1) .statutoryDefault =
      .statutory ⟨2, by decide, [(1, 1), (2, 1)]⟩ := by decide

theorem zero_and_ceiling :
    let p := some (twoInsurers 1 1 1)
    settle .ordinaryProperty .complete p (some 0) .statutoryDefault =
      .statutory ⟨2, by decide, [(1, 0), (2, 0)]⟩ ∧
    settle .ordinaryProperty .complete p (some 1) .otherAgreement = .referToContract 1 ∧
    settle .ordinaryProperty .complete p (some 2) .otherAgreement = .aboveCeiling 1 := by decide

end CnLaw.Semantics.DoubleInsurance
