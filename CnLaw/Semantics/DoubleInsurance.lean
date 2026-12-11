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

def validLedger (rows : List Cover) : Bool :=
  decide (rows.map Cover.insurer).Nodup && rows.all (fun r => 0 < r.sumInsuredFen)

def sameRisk : List Cover → Bool
  | [] => true
  | r :: rs => rs.all (fun s => decide (s.risk = r.risk))

/-- The strict excess in paragraph 4 compares the sum insured with the insurance value. -/
def Qualifies (p : Portfolio) : Prop :=
  validLedger p.rows = true ∧ 2 ≤ p.rows.length ∧ sameRisk p.rows = true ∧
  p.valueFen < totalInsured p.rows

instance (p : Portfolio) : Decidable (Qualifies p) := by unfold Qualifies; infer_instance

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
  | invalidLedger
  | outsideDefinition
  | aboveCeiling (valueFen : Nat)
  | referToContract (approvedFen : Nat)
  | statutory (allocation : Allocation)
  deriving DecidableEq, Repr

def proportional (p : Portfolio) (paid : Nat) (h : Qualifies p) : Allocation :=
  ⟨totalInsured p.rows, Nat.lt_of_le_of_lt (Nat.zero_le _) h.2.2.2,
    p.rows.map (fun r => (r.insurer, paid * r.sumInsuredFen))⟩

/-- Coverage, effective insured sums and insurance value must all be established to supply
    a portfolio. A proposed assessed indemnity above the cap requires correction. -/
def settle (facts : Option Portfolio) (assessedFen : Option Nat) (terms : Terms) : Decision :=
  match facts with
  | none => .pending
  | some p =>
    if h : Qualifies p then
      match assessedFen with
      | none => .pending
      | some amount =>
        if amount > p.valueFen then .aboveCeiling p.valueFen
        else match terms with
          | .unresolved => .pending
          | .otherAgreement => .referToContract amount
          | .statutoryDefault => .statutory (proportional p amount h)
    else if validLedger p.rows then .outsideDefinition else .invalidLedger

theorem invalid_ledger (p : Portfolio) (h : validLedger p.rows = false) (a : Option Nat)
    (t : Terms) : settle (some p) a t = .invalidLedger := by
  have hn : ¬ Qualifies p := by simp [Qualifies, h]
  simp [settle, hn, h]

theorem outside_definition (p : Portfolio) (a : Option Nat) (t : Terms)
    (hv : validLedger p.rows = true) (hn : ¬ Qualifies p) :
    settle (some p) a t = .outsideDefinition := by simp [settle, hn, hv]

theorem equality_excluded (p : Portfolio) (h : totalInsured p.rows ≤ p.valueFen) :
    ¬ Qualifies p := fun hp => (Nat.not_lt.mpr h) hp.2.2.2

theorem missing_facts (a : Option Nat) (t : Terms) : settle none a t = .pending := rfl

theorem missing_indemnity (p : Portfolio) (h : Qualifies p) (t : Terms) :
    settle (some p) none t = .pending := by simp [settle, h]

theorem cap_all_terms (p : Portfolio) (h : Qualifies p) (a : Nat) (ha : p.valueFen < a)
    (t : Terms) : settle (some p) (some a) t = .aboveCeiling p.valueFen := by
  simp [settle, h, ha]

theorem within_ceiling_routes (p : Portfolio) (h : Qualifies p) (a : Nat) (ha : a ≤ p.valueFen) :
    settle (some p) (some a) .unresolved = .pending ∧
    settle (some p) (some a) .otherAgreement = .referToContract a ∧
    settle (some p) (some a) .statutoryDefault = .statutory (proportional p a h) := by
  simp [settle, h, Nat.not_lt.mpr ha]

theorem insurer_share (p : Portfolio) (h : Qualifies p) (a : Nat) (r : Cover) (hr : r ∈ p.rows) :
    (r.insurer, a * r.sumInsuredFen) ∈ (proportional p a h).numerators ∧
    (proportional p a h).denominator = totalInsured p.rows :=
  ⟨List.mem_map.mpr ⟨r, hr, rfl⟩, rfl⟩

private theorem weighted_sum (rows : List Cover) (a : Nat) :
    (rows.map (fun r => a * r.sumInsuredFen)).sum = a * totalInsured rows := by
  induction rows with
  | nil => simp [totalInsured]
  | cons r rs ih => simpa [totalInsured, Nat.mul_add] using congrArg (a * r.sumInsuredFen + ·) ih

/-- Every statutory output, for any number of insurers, pays precisely the assessed indemnity
    when the fractions are added, and respects the aggregate value ceiling. -/
theorem statutory_conserves (p : Portfolio) (a : Nat) (t : Terms) (out : Allocation)
    (h : settle (some p) (some a) t = .statutory out) :
    (out.numerators.map Prod.snd).sum = a * out.denominator ∧ a ≤ p.valueFen := by
  by_cases hp : Qualifies p
  · by_cases ha : p.valueFen < a
    · simp [settle, hp, ha] at h
    · cases t <;> simp [settle, hp, ha] at h
      subst out
      exact ⟨by simpa [proportional, List.map_map, Function.comp_def] using weighted_sum p.rows a,
        Nat.le_of_not_gt ha⟩
  · cases hv : validLedger p.rows <;> simp [settle, hp, hv] at h

private def risk : Risk := ⟨1, 1, 1, 1⟩

private def twoInsurers (a b value : Nat) : Portfolio :=
  ⟨[⟨1, risk, a⟩, ⟨2, risk, b⟩], value⟩

/-- The example in ten-thousand yuan is converted to fen before calling the model. -/
theorem two_insurer_awards :
    let p := twoInsurers 80_000_000 40_000_000 100_000_000
    let d := totalInsured p.rows
    settle (some p) (some 60_000_000) .statutoryDefault =
      .statutory ⟨d, by decide, [(1, 40_000_000 * d), (2, 20_000_000 * d)]⟩ := by decide

theorem definition_boundaries :
    ¬ Qualifies (twoInsurers 80 20 100) ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨1, risk, 40⟩], 100⟩ ∧
    ¬ Qualifies ⟨[⟨1, risk, 80⟩, ⟨2, {risk with interest := 2}, 40⟩], 100⟩ ∧
    Qualifies (twoInsurers 80 21 100) := by decide

theorem fractional_fen :
    settle (some (twoInsurers 1 1 1)) (some 1) .statutoryDefault =
      .statutory ⟨2, by decide, [(1, 1), (2, 1)]⟩ := by decide

theorem zero_and_ceiling :
    let p := some (twoInsurers 1 1 1)
    settle p (some 0) .statutoryDefault = .statutory ⟨2, by decide, [(1, 0), (2, 0)]⟩ ∧
    settle p (some 1) .otherAgreement = .referToContract 1 ∧
    settle p (some 2) .otherAgreement = .aboveCeiling 1 := by decide

end CnLaw.Semantics.DoubleInsurance
