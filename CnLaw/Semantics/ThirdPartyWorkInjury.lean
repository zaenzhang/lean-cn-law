import Std

/-! SPC Interpretation [2014] No. 9, Article 8. The proceedings concern the employee
or a close relative. All facts refer to the same employee, third party and injury.
A positive factual premise must be established. The functions review specific
grounds and requests. None of their result types contains a benefits award. -/

namespace CnLaw.Semantics.ThirdPartyWorkInjury

/-- `none` means unascertained. A civil judgment alone does not establish receipt. -/
structure CivilHistory where
  suedThirdParty : Option Bool
  receivedCivilCompensation : Option Bool
  deriving DecidableEq, Repr

inductive RecognitionRefusal where
  | nonAcceptance
  | negativeDetermination
  deriving DecidableEq, Repr

inductive RecognitionGround where
  | priorSuit
  | compensationReceived
  | other
  deriving DecidableEq, Repr

/-- Paragraph 1. Return the department's challenged decision when the stated
ground fails. The other grounds and requirements for recognition stay open. -/
def reviewRecognition (thirdPartyCausedInjury : Bool) (refusal : RecognitionRefusal)
    (ground : RecognitionGround) (history : CivilHistory) : Option RecognitionRefusal :=
  let established := match ground with
    | .priorSuit => history.suedThirdParty == some true
    | .compensationReceived => history.receivedCivilCompensation == some true
    | .other => false
  if thirdPartyCausedInjury && established then some refusal else none

theorem recognition_suit_ground (caused : Bool) (act : RecognitionRefusal) (h : CivilHistory) :
    reviewRecognition caused act .priorSuit h = some act ↔
      caused = true ∧ h.suedThirdParty = some true := by
  cases caused <;> simp [reviewRecognition]

theorem recognition_compensation_ground (caused : Bool) (act : RecognitionRefusal) (h : CivilHistory) :
    reviewRecognition caused act .compensationReceived h = some act ↔
      caused = true ∧ h.receivedCivilCompensation = some true := by
  cases caused <;> simp [reviewRecognition]

theorem recognition_other_ground (caused : Bool) (act : RecognitionRefusal) (h : CivilHistory) :
    reviewRecognition caused act .other h = none := by
  simp [reviewRecognition]

/-- Paragraph 2. `suedAgencyForBenefits` is the employee's or close relative's
administrative action seeking benefits. The other suit is against the third party.
False means this paragraph supplies no conclusion on the benefit claim. -/
def supportsBenefitClaim (thirdPartyCausedInjury recognitionIssued suedAgencyForBenefits : Bool)
    (history : CivilHistory) : Bool :=
  thirdPartyCausedInjury && recognitionIssued && suedAgencyForBenefits &&
    (history.suedThirdParty == some false || history.receivedCivilCompensation == some false)

theorem benefit_claim_iff (caused recognized claim : Bool) (h : CivilHistory) :
    supportsBenefitClaim caused recognized claim h = true ↔
      caused = true ∧ recognized = true ∧ claim = true ∧
        (h.suedThirdParty = some false ∨ h.receivedCivilCompensation = some false) := by
  simp [supportsBenefitClaim, and_assoc]

inductive BenefitItem where
  | nonmedical
  /-- Amounts in fen. Payment must be verified for this bill and this third party. -/
  | medical (billFen : Nat) (actualThirdPartyPaymentFen : Option Nat)
  deriving DecidableEq, Repr

inductive PaymentRefusalReview where
  | outsideParagraph
  | rejectsSuitGround
  | needsPaymentEvidence
  | medical (exceptedFen assessSeparatelyFen : Nat)
  deriving DecidableEq, Repr

/-- Paragraph 3. The input is a third-party-caused occupational injury and an
agency refusal on the ground that a civil suit was filed. No prior positive
administrative determination is added as a separate condition in this paragraph.
Neither the bill nor civil compensation in general proves a medical payment. -/
def reviewPaymentRefusal (thirdPartyCausedWorkInjury refusedBecauseOfSuit : Bool)
    (history : CivilHistory) (item : BenefitItem) : PaymentRefusalReview :=
  if thirdPartyCausedWorkInjury && refusedBecauseOfSuit && history.suedThirdParty == some true then
    match item with
    | .nonmedical => .rejectsSuitGround
    | .medical _ none => .needsPaymentEvidence
    | .medical bill (some paid) =>
      if paid ≤ bill then .medical paid (bill - paid) else .needsPaymentEvidence
  else .outsideParagraph

theorem payment_refusal_outside_iff (workInjury suitGround : Bool) (h : CivilHistory) (item : BenefitItem) :
    reviewPaymentRefusal workInjury suitGround h item = .outsideParagraph ↔
      ¬ (workInjury = true ∧ suitGround = true ∧ h.suedThirdParty = some true) := by
  by_cases scope : workInjury && suitGround && (h.suedThirdParty == some true)
  · have conditions : workInjury = true ∧ suitGround = true ∧ h.suedThirdParty = some true := by
      simpa [and_assoc] using scope
    cases item with
    | nonmedical => simp [reviewPaymentRefusal, conditions]
    | medical bill paid =>
      cases paid with
      | none => simp [reviewPaymentRefusal, conditions]
      | some amount =>
        by_cases withinBill : amount ≤ bill <;> simp [reviewPaymentRefusal, conditions, withinBill]
  · have conditions : ¬ (workInjury = true ∧ suitGround = true ∧ h.suedThirdParty = some true) := by
      simpa [and_assoc] using scope
    simp [reviewPaymentRefusal, scope, conditions]

theorem nonmedical_refusal (compensation : Option Bool) :
    reviewPaymentRefusal true true ⟨some true, compensation⟩ .nonmedical = .rejectsSuitGround := rfl

theorem medical_exception_exact (compensation : Option Bool) (bill paid : Nat) (valid : paid ≤ bill) :
    reviewPaymentRefusal true true ⟨some true, compensation⟩ (.medical bill (some paid)) =
      .medical paid (bill - paid) ∧ paid + (bill - paid) = bill := by
  constructor
  · simp [reviewPaymentRefusal, valid]
  · omega

theorem medical_evidence_unresolved (compensation : Option Bool) (bill paid : Nat) (over : bill < paid) :
    reviewPaymentRefusal true true ⟨some true, compensation⟩ (.medical bill none) = .needsPaymentEvidence ∧
    reviewPaymentRefusal true true ⟨some true, compensation⟩ (.medical bill (some paid)) =
      .needsPaymentEvidence := by
  simp [reviewPaymentRefusal, Nat.not_le.mpr over]

theorem medical_zero_and_one_fen (compensation : Option Bool) (n : Nat) :
    reviewPaymentRefusal true true ⟨some true, compensation⟩ (.medical n (some 0)) = .medical 0 n ∧
    reviewPaymentRefusal true true ⟨some true, compensation⟩ (.medical n (some n)) = .medical n 0 ∧
    reviewPaymentRefusal true true ⟨some true, compensation⟩ (.medical (n + 1) (some n)) =
      .medical n 1 := by
  simp [reviewPaymentRefusal]

/-- A civil settlement received without a suit and a pending uncompensated suit
each satisfy paragraph 2. A compensated claimant who sued can still invoke paragraph 3. -/
theorem proceedings_examples :
    reviewRecognition true .nonAcceptance .compensationReceived ⟨some false, some true⟩ =
      some .nonAcceptance ∧
    reviewRecognition true .negativeDetermination .priorSuit ⟨some true, some false⟩ =
      some .negativeDetermination ∧
    supportsBenefitClaim true true true ⟨some false, some true⟩ = true ∧
    supportsBenefitClaim true true true ⟨some true, some false⟩ = true ∧
    supportsBenefitClaim true true true ⟨some true, some true⟩ = false ∧
    reviewPaymentRefusal true true ⟨some true, some true⟩ .nonmedical = .rejectsSuitGround ∧
    supportsBenefitClaim true true true ⟨none, none⟩ = false := by decide

/-- ¥10,000 bill, ¥4,000 actually paid vs. a judgment known to remain unpaid. -/
theorem medical_bill_examples :
    reviewPaymentRefusal true true ⟨some true, some true⟩ (.medical 1_000_000 (some 400_000)) =
      .medical 400_000 600_000 ∧
    reviewPaymentRefusal true true ⟨some true, some false⟩ (.medical 1_000_000 (some 0)) =
      .medical 0 1_000_000 := by decide

end CnLaw.Semantics.ThirdPartyWorkInjury
