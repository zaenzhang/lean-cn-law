# Mapping Table Between Statutory Provisions and Lean 4 Formal Declarations (Legal Mapping)

This index provides bidirectional lookup between currently effective PRC statutory texts (`corpus/*.md`) and the Lean 4 modules, structured representations, executable functions, and proved theorems in this repository, enabling legal reviewers to verify exactly which statutory provision corresponds to which piece of code and theorem.

---

## I. Corpus-Wide Structural Skeleton Layer (Automated Extraction & Kernel Verification)

| Official Text File | `lexifina/china-law` Source Path | Lean 4 Skeleton Module | Articles | Paragraphs | Numbering Continuity Theorem |
|---|---|---|---:|---:|---|
| [`corpus/labor_contract_law.md`](../../corpus/labor_contract_law.md) | `法律/劳动合同法` | `CnLaw.Generated.LaborContractLaw` | 98 | 152 | `labor_contract_law_numbering_ok` |
| [`corpus/labor_contract_law_impl.md`](../../corpus/labor_contract_law_impl.md) | `行政法规/中华人民共和国劳动合同法实施条例` | `CnLaw.Generated.LaborContractLawImpl` | 38 | 40 | `labor_contract_law_impl_numbering_ok` |
| [`corpus/income_tax_law.md`](../../corpus/income_tax_law.md) | `法律/个人所得税法` | `CnLaw.Generated.IncomeTaxLaw` | 22 | 43 | `income_tax_law_numbering_ok` |
| [`corpus/income_tax_impl.md`](../../corpus/income_tax_impl.md) | `行政法规/中华人民共和国个人所得税法实施条例` | `CnLaw.Generated.IncomeTaxImpl` | 36 | 52 | `income_tax_impl_numbering_ok` |
| [`corpus/civil_code_succession.md`](../../corpus/civil_code_succession.md) | `法律/民法典` (Arts. 1119–1163) | `CnLaw.Generated.CivilCodeSuccession` | 45 | 71 | `civil_code_succession_numbering_ok` |
| [`corpus/civil_code_succession_interp1.md`](../../corpus/civil_code_succession_interp1.md) | `司法解释/最高人民法院关于适用《中华人民共和国民法典》继承编的解释（一）` | `CnLaw.Generated.CivilCodeSuccessionInterp1` | 45 | 52 | `civil_code_succession_interp1_numbering_ok` |

Cross-text structural proofs reside in [`CnLaw/Generated/SkeletonProofs.lean`](../../CnLaw/Generated/SkeletonProofs.lean):
- `all_resolved_refs_sound` (proves that all 90 unique, deduplicated in-corpus cross-reference targets exist and are currently effective)
- `labor_hierarchy_ok`, `tax_hierarchy_ok`, `succession_hierarchy_ok` (proves consistency of upper- and lower-tier legal hierarchy)

---

## II. Semantic Mapping for the *Labor Contract Law* and Its *Implementing Regulation* (`CnLaw/Semantics/LaborContract.lean`)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Proved Theorems |
|---|---|---|---|
| *Labor Contract Law* Arts. 12, 19(1), 19(3), 70 | Contract categories and maximum probationary periods (1/2/6 months; 0 months for part-time and task-based contracts) | `ContractKind`, `maxProbationMonths` | `probation_cliff_at_36_months` |
| *Labor Contract Law* Art. 20 + *Implementing Regulation* Art. 15 | Probationary wage floor (80% threshold and local minimum wage) | `minProbationWageFen` | — |
| *Labor Contract Law* Art. 14(2)(3) + Art. 44(1) | Beijing vs. Shanghai interpretive split on open-ended contract renewal after two consecutive fixed-term contracts | `Art14SecondTermInterpretation`, `mustSignOpenEnded` | `art14_interpretation_divergence` |
| *Labor Contract Law* Art. 47(1), Art. 47(2) | Severance pay calculation (half-month conversion, 3× local average wage cap & 12-year dual cap) | `Tenure`, `countedHalfMonths`, `severanceFen` | `severance_monotone_when_tenure_le_12y`, `severance_non_monotone_cliff`, `severance_cliff_concrete_20y` |
| *Labor Contract Law* Art. 47(2) (Proposed Amendment Patches) | Option A (decoupling the 12-year cap) and Option B (uniform 36× local average wage total ceiling) | `severancePatchedFen`, `severancePatchedTotalCapFen` | `severance_patched_monotone_wage`, `severance_patched_monotone_tenure`, `severance_total_cap_monotone_wage`, `severance_total_cap_monotone_tenure` |
| *Labor Contract Law* Art. 87 + *Implementing Regulation* Art. 25 | Damages for unlawful termination or expiration (2N) | `unlawfulTerminationDamagesFen` | `unlawful_damages_eq_two_times_severance` |
| *Labor Contract Law* Arts. 40, 47(3) + *Implementing Regulation* Art. 20 | Pay in lieu of notice (preceding month's wage) vs. economic compensation (12-month average wage) divergence and unification patch | `noticePayFen`, `avg12MonthWageFen`, `noticePayPatchedFen` | `notice_pay_base_divergence`, `notice_pay_patched_eq_severance_base` |
| *Labor Contract Law* Art. 82(1) + *Implementing Regulation* Arts. 6, 7 | Maximum duration for double-wage differential penalty without a written contract (11 months) | `doubleWagePenaltyMonths` | `double_wage_max_11_months` |

---

## III. Semantic Mapping for the *Individual Income Tax Law* and Annual Bonus Policy (`CnLaw/Semantics/IncomeTax.lean`)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Proved Theorems |
|---|---|---|---|
| *Individual Income Tax Law* Art. 2(1)(1)–(4), Art. 6(2) | Comprehensive income (wages 100%, labor services 80%, royalties 80%, author's remuneration 56%) | `ComprehensiveGross`, `comprehensiveIncomeAmountFen` | — |
| *Interim Measures* (as raised by Guo Fa [2023] No. 13) Art. 20 | Seven special additional deductions and mutual exclusivity between housing loan interest and housing rent | `SpecialAdditionalDeductions`, `specialAdditionalTotalFen` | — |
| *Individual Income Tax Law* Art. 3(1), Art. 6(1)(1) & Tax Rate Table I | 7-bracket progressive quick-deduction formula vs. bracket-by-bracket summation | `comprehensiveTaxQuickFen`, `comprehensiveTaxBracketSumFen`, `comprehensiveNetFen` | `comprehensive_quick_eq_bracket_sum`, `comprehensive_net_monotone`, `comprehensive_net_strictly_monotone_yuan` |
| Circular Cai Shui [2018] No. 164 & MOF/STA Announcement [2023] No. 30 | Separate annual bonus taxation formula and its 6 bracket-jump cliffs | `bonusSeparateTaxFen`, `bonusSeparateNetFen` | `bonus_cliff_36k` .. `bonus_cliff_960k`, `bonus_all_six_cliffs` |
| Annual Bonus Policy Alignment Amendment Proposal | Correcting the monthly quick deduction to `12 × monthly quick deduction` | `bonusPatchedTaxFen`, `bonusPatchedNetFen` | `bonus_patched_monotone`, `bonus_patched_strictly_monotone_yuan` |
| *Individual Income Tax Law* Art. 6(1)(1) vs. MOF/STA Announcement [2023] No. 30 Art. 2 | Low-wage "negative tax-base trap" and automatic optimal election | `totalTaxSeparateFen`, `totalTaxCombinedFen`, `optimalBonusChoice` | `optimalBonusChoice_spec`, `combined_zero_when_total_le_deduction`, `separate_tax_negative_base_trap` |

---

## IV. Semantic Mapping for Book VI (Succession) of the *Civil Code* and *Interpretation (I)* (`CnLaw/Semantics/Succession.lean`)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Proved Theorems |
|---|---|---|---|
| *Civil Code* Art. 1123 | Legacy-support agreement > will/legacy > statutory succession | `SuccessionMode`, `resolveSuccessionMode` | `mode_priority_agreement` |
| *Civil Code* Art. 1125(1)–(2) | Absolute disqualification from succession (Items 1–2) and restoration upon forgiveness (Items 3–5) | `DisqualifyReason`, `retainsRight` | `absolute_cannot_be_forgiven`, `relative_forgiven_restores` |
| *Civil Code* Arts. 1127, 1128, 1129, 1130(1), 1155, 1160 | Full statutory succession equal-division baseline (unbounded lineal subrogation, 1-generation collateral subrogation, widowed daughter-in-law/son-in-law, fetus reserved share, escheat to state/collective; excluding discretionary unequal adjustments) | `LinealDescendant`, `SiblingBranch`, `FamilyCase`, `statutoryDistribute` | `statutory_shares_conserved`, `second_order_zero_when_first_order_present`, `subrogation_branch_sum_eq_share`, `subrogation_per_stirpes_conserved` |
| *Civil Code* Art. 1121(2) (and Patch Draft) | Simultaneous-death presumption defect ("neither has other heirs" deadlock + non-transitivity) | `diesBeforeLiteral`, `mutuallyEligible`, `resolveDeathOrderPatched` | `art1121_both_no_other_heirs_contradiction`, `art1121_kinship_not_transitive`, `art1121_patched_asymmetric` |
| *Civil Code* Arts. 1134–1137, Art. 1142(3) (and Patch) | Will date granularity limited to "year, month, and day," leaving multiple conflicting same-day wills without a unique maximum | `FormalWill`, `dateLater`, `resolveConflictingWillsPatched` | `art1142_same_day_wills_no_unique_latest`, `art1142_patched_strict_later_wins`, `art1142_patched_same_day_conflict_symmetric` |
| *Civil Code* Art. 1124(1) vs. Art. 1124(2) | Opposite silence deadlines and presumptions: no written renunciation before estate settlement deemed acceptance vs. no declaration within 60 days of knowledge deemed renunciation | `silenceOutcomeAfterDeadline` | `art1124_silence_asymmetry` |
| *Civil Code* Art. 1128(1) vs. Art. 1128(2) | Unbounded lineal subrogation depth vs. collateral subrogation truncated at generation 1 | `canSubrogateAtDepth` | `art1128_subrogation_depth_asymmetry` |

---

<!-- phase:v0.2 -->

## V. *Enterprise Bankruptcy Law* Skeleton & Semantic Mapping (`CnLaw/Semantics/Bankruptcy.lean`, Stage II v0.2 Increment)

[Share capital, repurchases and the six reorganization conditions](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/en/commercial-rules.md)

### 1. Corpus Skeleton & Cross-Reference Verification

| Official Text File | `lexifina/china-law` Source Path | Lean 4 Skeleton Module | Articles | Paragraphs | Numbering Continuity Theorem |
|---|---|---|---:|---:|---|
| [`corpus/enterprise_bankruptcy_law.md`](../../corpus/enterprise_bankruptcy_law.md) | `法律/企业破产法` | `CnLaw.Generated.EnterpriseBankruptcyLaw` | 136 | 231 | `enterprise_bankruptcy_law_numbering_ok` |

- `all_resolved_refs_sound` (adds 49 verified in-corpus cross-references from the *Enterprise Bankruptcy Law* to the 90 from Phase 1, bringing the repository cumulative total to 139 unique, deduplicated targets proved live and valid).

### 2. Semantic Modeling & Proof Mapping

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Theorems |
|---|---|---|---|
| *Enterprise Bankruptcy Law* Arts. 109, 110 | Priority recovery from collateral and conversion of the deficiency into an ordinary claim | `securedRecoveryFen`, `securedDeficiencyFen`, `collateralSurplusFen` | `secured_claim_split_conserved`, `collateral_value_split_conserved` |
| *Enterprise Bankruptcy Law* Art. 43(1)–(2), Art. 113(1) | Distribution priority: bankruptcy expenses → common-benefit debts → employee claims → social insurance and taxes → ordinary bankruptcy claims | `waterfall`, `ClaimClasses`, `Distribution`, `liquidate` | `waterfall_conserved`, `waterfall_strict_priority`, `liquidate_conserved`, `liquidate_no_overpayment`, `liquidate_ordinary_paid_implies_senior_full`, `liquidate_tax_paid_implies_employee_full`, `liquidate_monotone_assets` |
| *Enterprise Bankruptcy Law* Art. 43(3), Art. 113(2) | Pro rata distribution within one rank (rounded down to the fen) | `proRataFen`, `proRataAll` | `proRata_le_claim`, `proRata_monotone_claim`, `proRata_sum_le_div`, `proRata_total_le_pool`, `div_add_div_le_add_div` |
| *Enterprise Bankruptcy Law* Arts. 41, 42, Art. 43(1) vs. Art. 43(2) (and Patch) | Due-date order dependence between "paid as they fall due" and "bankruptcy expenses first" | `ExpenseEvent`, `payAsYouGo`, `expensesByPriority` | `art43_pay_as_you_go_path_dependence`, `art43_patched_order_independent`, `art43_patched_fees_first` |
| *Enterprise Bankruptcy Law* Art. 59(3), Art. 61(1), Art. 64(1) (and Patch) | Dual threshold for ordinary resolutions and the split over the amount numerator | `Voter`, `Art64AmountReading`, `art64Passes`, `art64PatchedPasses` | `art64_secured_voter_amount_divergence`, `art64_unsecured_only_ratio_le_one`, `art64_patched_ratio_le_one`, `art64_patched_agrees_when_no_secured`, `amountWhere_mono`, `amountWhere_congr` |
| *Enterprise Bankruptcy Law* Art. 84(2) | Group voting on a draft reorganization plan (more than half of attendees + two thirds of the group's total claims) and the implicit attendance threshold | `art84GroupPasses` | `art84_fails_when_attendance_below_two_thirds`, `art84_unanimous_attendees_still_fail` |
| *Enterprise Bankruptcy Law* Arts. 82(1)(2)–(3), 84(2), 87(2)(2) | Separate employee and tax votes. Each claim in a group that has not adopted the plan must receive full cash payment in the model | `PlanClaimClass`, `PlanClaim`, `PlanCreditor.toVoter`, `art87EmployeeTaxCondition` | `art87_employee_tax_none_iff`, `art87_employee_tax_pass_iff`, `art87_employee_tax_fail_iff`, `art87_employee_tax_no_claims`, `art87_employee_tax_one_fen`, `art87_employee_tax_no_offset`, `art87_employee_tax_one_vote_per_creditor` |
| *Enterprise Bankruptcy Law* Art. 87(2)(3) | Ordinary creditors' liquidation recovery floor or adoption by their voting group | `art84GroupPasses`, `liquidate`, `art87OrdinaryCondition` | `art87_none_iff`, `art87_dissenting_group_iff`, `art87_one_fen_boundary`, `art87_zero_liquidation_floor`, `art87_assenting_group` |
| Enterprise Bankruptcy Law Art. 87(2)(1), (5) | Secured group vote or full payment from each specific asset, conditions on delay and impairment, and priority between ranks | `SecuredPlanRow`, `art87SecuredCondition`, `planPriorityOk`, `art87PriorityCondition` | `art87_secured_none_iff`, `art87_secured_dissent_value`, `art87_secured_assenting_group`, `art87_secured_one_fen_boundary`, `art87_priority_rejects_unfair`, `liquidate_respects_113_priority`, `art87_priority_accepts_liquidation`, `art87_priority_one_fen_boundary` |
| *Enterprise Bankruptcy Law* Art. 113(3) (and Patch) | Literal replacement of executive wages by the average wage, and the cap patch | `execWageLiteralFen`, `execWagePriorityFen`, `execWageOrdinaryFen` | `art113_exec_wage_literal_exceeds_actual_debt`, `art113_exec_wage_concrete_supervisor`, `exec_wage_patched_le_actual`, `exec_wage_patched_split_conserved`, `exec_wage_patched_eq_literal_when_high`, `exec_wage_patched_monotone` |
| *Enterprise Bankruptcy Law* Arts. 31, 32 (and Policy Alternative) | Avoidance look-back periods anchored on the acceptance date | `withinAvoidanceWindow`, `withinAvoidanceWindowPatched` | `avoidance_window_antitone_in_acceptance`, `avoidance_lost_by_acceptance_delay`, `art31_window_concrete_acceptance_delay`, `avoidance_patched_independent_of_acceptance`, `avoidance_patched_covers_review_period` |

Article 87(2)(2) takes two complete rosters with previously classified claims and their face amounts and proposed cash payments in fen. Each creditor counts once per group, with all of that creditor’s claims in the group summed for voting weight. An empty roster means the group has been confirmed to have no claims. Duplicate creditor IDs within a group, members without claims, misclassified entries, and zero claims return `none`. Other social insurance contributions under Article 83 have no vote and the model rejects their inclusion in either group.

Not modeled: the transitional rule in Article 132, Article 82(2) small-claims subgroups and tiered, deferred, or non-cash repayment valuation, Article 87(2)(4) and (6) (fairness of equity-holder rights adjustment and feasibility of the business plan), the discretionary phrases "fair compensation", "substantial impairment" and "fair treatment" within the modeled items, the rescission deadlines for executory contracts under Article 18, and every matter requiring case-by-case discretion by the people's court.

---

## VI. Supplement for Judicial Interpretations on Labor & Public-Institution Disputes (`CnLaw/Semantics/LaborDispute.lean`, Stage II v0.2 Increment)

Following the Phase-1 pilot, 6 judicial interpretations and replies on labor and public-institution personnel disputes were added (96 numbered articles plus 1 unnumbered reply preserving its original section numbering). This increment tracks the partial repeal of Article 32(1) of *Labor Dispute Interpretation (I)* effective `2025-09-01` via historical reference location, together with bounded rule models (18 public theorems) for Articles 18–20 of *Labor Dispute Interpretation (II)*, *Fa Shi [2026] No. 14* on full-time academic education service periods, and Article 3 of the *Work Injury Administrative Cases Provisions*. See [Labor and Public-Institution Disputes: Additional Judicial Interpretations](labor-judicial-interpretations.md) for official sources, version boundaries, and modeled-rule summaries.

---

### Interpretation (II) Article 10 and Labor Contract Law Article 14(2)(3)

Interpretation (II), Fa Shi [2025] No. 12, effective 1 September 2025, addresses which circumstances establish two consecutive fixed-term contracts. Any one of the four grounds suffices when all its facts hold in the same employment history. Temporal applicability, calendar calculations, continued labor management and findings of bad faith are external inputs. [SPC Interpretation, Arts. 10 and 21](https://www.court.gov.cn/fabu/xiangqing/472691.html) · [Archived Labor Contract Law, Arts. 14 and 97](../../corpus/labor_contract_law.md)

| Art. 10 | Facts needed to establish the count | Lean proof |
|---|---|---|
| Item 1 | The parties agree to extend the term, the extensions cumulatively reach one year, and the extended term expires. The input is the number of whole months completed after the aggregate duration has been established. Exactly 12 months qualifies. Do not round each extension separately. | `art10_negotiated_extension_iff` |
| Item 2 | The parties agree on an automatic extension at contract expiry and that extended term expires. This ground has no one-year minimum. | `art10_automatic_extension` |
| Item 3 | The employer changes the contracting entity. For reasons not attributable to the employee, the employee continues at the same workplace and in the same post, under the original employer's continued labor management, and the contract expires. | `art10_changed_signatory_iff` |
| Item 4 | The parties enter into another contract through other evasive conduct found to violate good faith, and that contract expires. The adjudicator determines whether such conduct occurred. | `art10_other_recontracting_iff` |

`twoFixedTermsEstablished` takes the number of consecutive contracts established in the ordinary way and event records for Article 10 when it applies. Both inputs refer to the continuous employment history relevant to this renewal. Under Article 97(1), when a contract lawfully concluded before the Law took effect was still in force on 1 January 2008, the count starts with the first fixed-term renewal after the Law took effect. Each expiry belongs to its own event. Two ordinary contracts or at least one complete qualifying event suffices. Partial records cannot be pooled or counted as separate contracts. `art10_two_terms_iff` and `art10_two_terms_false_iff` cover both outcomes. `art10_extension_boundary_examples` checks an expired 11-month extension alongside a 12-month extension that has yet to expire.

`mustSignOpenEndedWithArt10` applies Article 14 to that count, distinguishing an employee's proposal to renew, agreement to renew, request for a fixed term and absence of either proposal or agreement. It checks the exclusions in Article 39 and Article 40 items 1 and 2. `art10_joint_renewal_iff`, `art10_fixed_term_request_excluded`, `art10_consent_readings` and `art10_renewal_example` cover the opening exception and both historical readings of the renewal clause. `art10_ordinary_count_compatible` proves agreement for the cases expressible through the original entry point. Other statutory grounds for an open-ended contract require separate assessment. [Labor contract model](../../CnLaw/Semantics/LaborContract.lean) · [Axiom audit](../../CnLaw/AxiomAudit.lean)

---

## VII. Supplement for *Civil Code* & Related Civil Judicial Interpretations (`CnLaw/Semantics/CivilProcedureAndCompensation.lean`, Stage II v0.2 Increment)

Building on the existing Book VI (Succession) *Interpretation (I)*, this increment adds 26 officially promulgated *Civil Code* and related civil judicial interpretations and provisions (pinned by SHA-256 to the official promulgated or republished amended editions, integrated into `all_resolved_refs_sound`, and paired with 31 public theorems in `CnLaw/Semantics/CivilProcedureAndCompensation.lean`), covering Civil Code temporal effect and transitional rules (Construction II, Traffic II, Personal Injury), construction-price vs. mortgage and 10-day movable purchase-money super-priority gates, Traffic II actual-receipt caps and excess recourse, and personal-injury compensation-year age boundaries. See [Civil Code and Related Judicial Interpretations](civil-judicial-interpretations.md) for the complete 26-instrument register, version boundaries, and modeled-rule scope.

The SPC Security Interpretation (Fa Shi [2020] No. 28, effective 2021-01-01) is modeled here for Article 57(1) and (3) on one movable subject to a prior floating mortgage.

| Provision | Executable rule | Universal theorems |
|---|---|---|
| Para. 1, items 1–3 | `listedPriceClaimant` distinguishes the seller with a mortgage or retained title, the purchase-price financier with a mortgage, and the finance lessor. `art57FloatingPriority` checks the acquisition type, purpose of the security agreement, asset identity, prior floating mortgage and registration deadline. | `art57_listed_forms`, `art57_floating_priority_iff`, `art57_registration_boundary` |
| Para. 3 | `art57ClaimOrder` compares registration order for two claims that qualify in the above case. If either fails to qualify, either order key is unknown, or the keys are equal, the model gives no strict order. | `art57_qualified_key_iff`, `art57_claim_order_iff`, `art57_no_strict_order_iff` |

The caller verifies the transaction and registry evidence and determines the legal period day and applicable cutoff for registration after delivery. The period day and registration order are separate inputs, so two registrations on the same day can be ordered. This check covers paragraph 1 claims and their ordering under paragraph 3.

---

## VIII. Supplement for *Labor Contract Law* Probationary Wage Floor (`CnLaw/Semantics/LaborContract.lean`, Stage II v0.2 Increment)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Theorems |
|---|---|---|---|
| *Labor Contract Law* Art. 20 + *Implementing Regulation* Art. 15 | Probationary wage floor (Art. 20 narrow/wide-scope readings vs. Impl. Reg. Art. 15, `"or"` `min`/`max` split, `Option Nat` no-same-position fallback, and exact ceiling-to-fen conjunctive patch) | `ceilEightyPercentFen`, `ProbationWageRegime`, `probationWageFloorFen`, `probationWagePatchedFen` | `probation_wage_no_same_post`, `probation_wage_legacy_agrees_when_div5`, `probation_wage_impl_le_statute`, `probation_wage_hierarchy_downgrade`, `probation_wage_hierarchy_downgrade_max`, `probation_wage_min_le_max`, `probation_wage_or_ambiguity_impl`, `probation_wage_or_ambiguity_statute`, `probation_wage_or_ambiguity_concrete`, `probation_wage_patched_exact_bounds_and_minimal`, `probation_wage_patched_monotone` |

Not modeled: collective-agreement wage scales, factual determination of position comparability, choice between place-of-performance and employer-registration minimum wage standards (*Implementing Regulation* Art. 14), and post-probation wage adjustment when 80% of the same-position minimum exceeds the stipulated regular wage under Option A.

---

## IX. *Company Law of the PRC* (2023 Revision) Skeleton & Semantic Mapping (`CnLaw/Semantics/CompanyLaw.lean`, Stage II v0.2 Increment)

[Share capital, repurchases and the six reorganization conditions](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/en/commercial-rules.md)

### 1. Corpus Skeleton & Cross-Reference Verification

| Official Corpus File | `lexifina/china-law` Path | Lean 4 Skeleton Module | Articles | Paragraphs | Numbering Theorem |
|---|---|---|---:|---:|---|
| [`corpus/company_law.md`](../../corpus/company_law.md) | `法律/公司法` | `CnLaw.Generated.CompanyLaw` | 266 | 490 | `company_law_numbering_ok` |

- `all_resolved_refs_sound` (adds **84** intra-statute cross-references in the *Company Law* plus **1** cross-statute reference from *Ecological Tort Interpretation* Art. 14 to *Company Law* Art. 21 to the prior 274, bringing the repository cumulative total to **359** unique deduplicated targets proved live and valid, alongside 1 historical repealed location and 329 external cross-Book *Civil Code* references).

### 2. Semantic Modeling & Proof Mapping (55 Semantic + 2 Skeleton Public Theorems)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Theorems |
|---|---|---|---|
| *Company Law* Art. 214(3) | Statutory-reserve conversion 25% retention floor and arbitrary finite-round anti-splitting | `reserveConversionValid`, `reserveConversionRoundsValid` | `art214_conversion_equity_conserved`, `art214_max_conversion_bound`, `art214_splitting_cannot_exceed_single_round`, `art214_arbitrary_rounds_cannot_exceed_single_round`, `art214_arbitrary_rounds_equity_conserved` |
| *Company Law* Arts. 142(3), 213 | No-par share minimum 1/2 registered-capital credit and capital-reserve conservation | `noParSplitValid`, `noParCapitalReserve` | `art142_no_par_conserved` |
| *Company Law* Arts. 236(2), 237 | Non-bankruptcy liquidation priority conservation, full prior satisfaction & Art. 237 insolvency branch | `LiquidationClaims`, `LiquidationDist`, `art237MustApplyBankruptcy`, `liquidateCompany` | `art236_liquidation_conserved`, `art236_shareholders_paid_implies_all_creditors_full`, `art236_solvent_liquidation_full_payment`, `art237_insolvent_leaves_zero_for_shareholders` |
| *Company Law* Art. 265(2) (vs. 2018 Art. 216(2) and Patch) | Exact 50% blind spot in strict literal model and monotonic patch | `isControllingLiteral`, `isControlling2018`, `isControllingPatched` | `art265_exact_half_excluded`, `art265_non_monotone_at_half`, `art265_2018_had_no_half_gap`, `art265_patched_monotone`, `art265_patched_exact_half_semantics`, `art265_patched_agrees_away_from_half` |
| *Company Law* Art. 252 (and Policy Option Patch) | Potential statutory penalty-range inversion via exact cross-multiplication and fen ceil/floor bounds | `art252OrdinaryFineValid`, `art252SeriousFineValid`, `art252SeriousMinCeilFen`, `art252SeriousMaxFloorFen`, `art252SeriousFinePatchedValid` | `art252_discrete_bounds_iff`, `art252_disjoint_penalty_inversion`, `art252_ceiling_inversion`, `art252_concrete_inversion`, `art252_patched_no_inversion`, `art252_patched_nonempty`, `art252_patched_iff_original_above_4m` |
| *Company Law* Arts. 115(1), 159(2) (Scheduling Observation, Not Listed as a Defect) | 15-day minimum EGM notice vs. 20-day share-register freeze overlap & `>= 20`-day compatibility | `MeetingKind`, `minNoticeDays`, `noticeValid`, `inRegisterFreezeLiteral`, `inRegisterFreezePatched` | `art159_egm_15day_overlaps_freeze_window`, `art159_egm_20day_notice_avoids_overlap`, `art159_concrete_scheduling_contrast`, `art159_patched_no_overlap_before_notice` |
| *Company Law* Arts. 52(2), 66(3) (with Largest-Remainder Allocation) | Conditional forfeited-equity supermajority deadlock and backfill conservation with Hamilton fen allocation | `llcSpecialResolutionLiteral`, `llcSpecialResolutionPatched`, `backfillNumerator`, `backfillFloorFen`, `maxRem`, `countPosRem`, `bumpFirstEq`, `applyBumps`, `backfillExactFen` | `art52_art66_reduction_deadlock_if_unadjusted`, `art52_art66_concrete_deadlock`, `art52_art66_patched_unanimous_passes`, `art52_backfill_empty_others_impossible`, `art52_raw_ratio_shortfall`, `art52_renormalized_rational_conserved`, `art52_floor_sum_le_forfeited`, `art52_exact_fen_conserved`, `art52_exact_fen_pointwise_bracket`, `art52_exact_fen_zero_weight_pays_zero`, `art52_backfill_concrete` |
| *Company Law* Art. 15(3) (with *Security System Interp.* Art. 10 and Patch) | Specific full-recusal guarantee scenarios (`.guaranteedControllerControlsAll`) & one-person JSC gap | `art15GuaranteePasses`, `GuaranteeCompanyProfile`, `securityInterpArt10BarsProceduralDefense`, `art15GuaranteePatched` | `art15_empty_eligible_impossible`, `art15_security_interp_gap_for_one_person_jsc`, `art15_patched_unblocks_empty_set`, `art15_patched_agrees_when_eligible_pos` |
| *Company Law* Art. 152(1) | Authorized capital 50% in 3 years: ordinary share-count ratio (static vs. hypothetical rolling & universal rejection boundary) | `authCapStaticValid`, `applyDynamicTranches` | `art152_dynamic_two_tranches_dilutes_below_half`, `art152_dynamic_tranches_some_eq`, `art152_dynamic_tranches_append`, `art152_dynamic_tranches_none_iff`, `art152_static_preserves_two_thirds_share_ratio` |
| *Company Law* Arts. 116(2)–(3), 103, 104 | Zero statutory attendance quorum under stated preconditions vs. >50% founding-meeting quorum | `jscResolutionPasses`, `foundingMeetingPasses` | `art116_zero_quorum_single_share_passes`, `art103_founding_meeting_exceeds_quarter` |
| *Company Law* Arts. 116(3), 146(1) | Separate two-thirds thresholds at the general meeting and the class meeting for a capital reduction that may affect the rights of one class | `MeetingVotes`, `art146CapitalReductionVote` | `art146_none_iff`, `art146_pass_iff`, `art146_fail_iff`, `art146_minimum_yes`, `art146_one_vote_boundary`, `art146_pooling_counterexample` |

Article 146 takes two tallies for the same proposal. The caller establishes that the rights of exactly one class may be affected and supplies the eligible, present and affirmative voting rights for each meeting. The company’s own shares carry no vote, and class shares count with their applicable voting weight. A missing tally, more affirmative than present voting rights, or more present than eligible rights returns `none`. With two consistent records, zero voting rights present or a shortfall at either meeting returns `some false`. The model checks these two statutory voting thresholds. Convening, notice and additional charter requirements are assessed separately.

Not modeled: transitional 5-year paid-in capital adjustment rules for pre-2024 companies under Article 266(2) (delegated to State Council regulations), detailed multi-class share combinations under Articles 144–146, listed-company CSRC rules, and the 103 open-textured articles reserved for registry and judicial discretion.

---

## X. *Criminal Law of the PRC* (Part I: General Provisions) Skeleton & Article 69 Mapping (`CnLaw/Semantics/CriminalLaw.lean`, Stage II v0.2 Increment)

### 1. Corpus Skeleton & Inserted Article Numbering

| Official Corpus File | `lexifina/china-law` Path | Lean 4 Skeleton Module | Article Numbers | Paragraphs | Numbering Theorem |
|---|---|---|---:|---:|---|
| [`corpus/criminal_law_general.md`](../../corpus/criminal_law_general.md) ([Official edition](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)) | `法律/刑法` | `CnLaw.Generated.CriminalLawGeneral` | 103 | 169 | `criminal_law_general_numbering_ok` |

- Part I (2023 amended text) contains 103 official article numbers (Articles 1 through 101 plus inserted Articles 17-1 and 37-1), stored on `Sec` (`articleNo` + `articleSuffix`, with `Sec.id` such as `criminal_law_general#art17_1`) and projected via `Sec.articleId` into `ArticleId` (`base` + `suffix`). `CnLaw.Generated.criminal_law_general_numbering_ok` and `criminal_law_general_increasing_ok` verify ordering, and the generator independently checks all 103 expected article numbers via `check_criminal_general_inventory`.
- `all_resolved_refs_sound` (adds **16** verified live in-corpus cross-references from the *Criminal Law* General Provisions to the prior 359, bringing the cumulative total at that stage to **375** unique deduplicated targets proved live and valid, alongside 1 historical repealed location and 330 external references: 329 cross-Book *Civil Code* references plus 1 from Article 37-1(2) to Article 313 of the *Criminal Law* Specific Provisions). Extracted reference counts cover patterns recognized by the parser; for example, chapter/section references in Article 12 and `"the preceding three paragraphs"` in Article 17 are not yet expanded.

### 2. Semantic Modeling & Proof Mapping (21 Semantic + 2 Skeleton Public Theorems)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Theorems |
|---|---|---|---|
| *Criminal Law* Art. 69(1) (read with Arts. 45, 99) | Closed execution-term interval for multiple ordinary fixed-term imprisonment sentences in a single judgment (35-year tier threshold & pairwise-cap software counterexample) | `SentenceRange`, `art69CapMonths`, `art69FixedTermRange` | `art69_supported_iff`, `art69_range_spec`, `art69_range_nonempty`, `art69_range_perm`, `art69_35_year_boundary`, `art69_pairwise_cap_loses_total` |
| *Criminal Law* Arts. 87, 89 | Prosecution-limitation brackets by statutory maximum, start point (date of crime / date the act ends) and recomputation upon "a new crime within the limitation period" (with external procuratorial-approval input and institutional step) | `StatutoryMax`, `art87LimitYears`, `CalendarSpan`, `art87AllowsProsecution`, `art89StartDate`, `art89InterruptionAnchor`, `art89Deadline`, `crimeChain` | `art87_limit_none_iff`, `art87_limit_boundaries`, `art87_allows_none_iff`, `art87_within_limit_allows`, `art87_expired_fixed_term_rejected`, `art87_expired_life_death_depends_spp`, `art89_start_none_iff`, `art89_start_spec`, `art89_anchor_ge_start`, `art89_anchor_perm`, `art89_reset_at_deadline_inclusive`, `art89_no_reset_one_day_later`, `art89_anchor_chain`, `art89_deadline_chain`, `art89_deadline_unbounded` |

[CriminalApplicability.lean](../../CnLaw/Semantics/CriminalApplicability.lean) implements Arts. 12, 17, 17-1 and 88 in the consolidated text after Amendment XII. Age means completed years at the time of conduct, as legally established. The Art. 17 text applies from 1 March 2021. Proofs cover the 12, 14, 16 and 18 thresholds, the four requirements for the lowest band (conduct, result, egregious circumstances and SPP approval), mandatory leniency for minors held responsible, guardian discipline and specialized corrective education where legally necessary. Art. 17-1 distinguishes discretionary from mandatory leniency at age 75 for intentional and negligent crimes respectively. [Criminal Law](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html)

`assessLimitation` takes the Art. 89 commencement date and later offence dates. It recomputes the deadline as of the complaint and assessment dates separately. Art. 88(1) requires legally established evasion after lawful institution of an investigation or acceptance by a court. Art. 88(2) requires a victim's timely complaint and an authority's failure to register despite its duty. State security organs appear in paragraph 1, while paragraph 2 lists courts, procuratorates and public security organs. Lawful institution, continuing evasion and calendar spans are external findings. Events on different days are ordered by date, and events on the same day by their established sequence. The existing Art. 87 schedule accepts fixed-term imprisonment, life or death as the statutory maximum.

Art. 12 refers to commencement on 1 October 1997. For conduct after the founding of the PRC and before that date, `temporalRule` checks prior noncriminality, later decriminalization, prosecutability and the relative severity of the laws. Judgments already effective under the law then applicable remain valid. Compare the maximum of the range applicable to the conduct, then its minimum if the maxima tie. For expired transitional cases under Art. 1 of SPC Interpretation No. 5 (1997), `extraordinaryGround` applies the 1979 Art. 77 requirement of evasion after a compulsory measure. The model records these events independently. A measure alone fails the test. A qualifying timely complaint alone leads to different results under the two editions. [SPC Interpretation No. 12 (1997)](https://lawdb.cncourt.org/show.php?fid=29455) · [SPC Interpretation No. 5 (1997)](https://jiwei.yantai.gov.cn/art/2015/11/28/art_5737_151619.html) · [1979 Art. 77](https://www.spp.gov.cn/spp/zdgz/201507/t20150709_101031.shtml)

[CriminalPenaltyCombination.lean](../../CnLaw/Semantics/CriminalPenaltyCombination.lean) validates sentences on separate counts in one judgment. Capital and life sentences respectively absorb lesser principal penalties. Criminal detention and public surveillance have combined ceilings of 12 and 36 months respectively. Fixed-term imprisonment uses the existing 35-year bracket. Imprisonment absorbs detention, and public surveillance follows the custodial term. Ancillary orders of the same kind are grouped and different kinds executed separately, preserving each order's identity. The court selects a term in the returned interval. Property amounts and assets are determined under the particular orders and enforcement rules. [Criminal Law Arts. 33–35, 38, 42, 45 and 69](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5212248/content.html) · [Reported examples of absorption](https://www.ccdi.gov.cn/toutiaon/201911/t20191127_96370.html)

## Civil Code: payment demand and the duration of a power to revoke

One person has two independent rights. On 11 March 2021 the holder knew that an ordinary receivable had been impaired and who owed it. On the same date the holder also knew of fraud in a separate transaction concluded that day. On 10 March 2022 the holder made a qualifying payment demand for the receivable. The holder neither applied to a court or arbitral tribunal to revoke the other transaction nor waived the power.

| First application on 12 March 2024 | Outcome |
|---|---|
| Ordinary receivable | Arts. 188 and 195. The original three-year period ended on 11 March 2024. The timely demand restarted it on 10 March 2022, with a new last day of 10 March 2025. |
| Revocation for fraud | Arts. 148, 152 and 199. The one-year period ended on 11 March 2022. A request to the proper forum on that date would have been timely. The payment demand did not exercise the power, which expired. |

On expiry of ordinary limitation, the obligor may invoke a defence and the court cannot apply it of its own motion. A subsequent agreement to perform bars that defence, and voluntary performance cannot be recovered on this ground (Arts. 192–193). The example uses general limitation with no suspension or exceptional extension. The model also handles Art. 152's ninety days for material mistake, one year from the end of duress, waiver after knowledge, and five years from the act. Art. 35 of the SPC's General Provisions interpretation allows suspension and interruption of the three-year period and excludes both for the twenty-year period. The latter therefore bounds the restarted claim period. Calendar deadlines use Arts. 200–204. [Civil Code, effective 1 January 2021](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [SPC General Provisions interpretation Art. 35, effective 1 March 2022](../../corpus/civil_code_general_interp.md) · [Model and boundary proofs](../../CnLaw/Semantics/CivilTimeLimits.lean)

## XI. Civil Code Contracts Skeleton and Deposit Semantics (Stage II v0.2)

### 1. Corpus Skeleton

[`corpus/civil_code_contracts.md`](../../corpus/civil_code_contracts.md) maps to `法律/民法典` in `lexifina/china-law` and to `CnLaw.Generated.CivilCodeContracts`. It contains Articles 463–988: 526 articles, 727 paragraphs and 101 items. `civil_code_contracts_numbering_ok` proves continuous article numbering. Cross-Book citations resolve by article number to their respective Books. The General Provisions corpus now allows citations to Book I to be checked in the repository. All 526 article identifiers and 727 paragraphs are included in the kernel skeleton.

### 2. Semantics and Proofs (`CnLaw/Semantics/ContractDeposit.lean`)

Inputs are in fen; return values named `FifthFen` are in fifths of a fen. This preserves the 20% cap exactly and does not prescribe settlement of sub-fen amounts.

| Provision | Subject | Lean 4 Symbols | Core Theorems |
|---|---|---|---|
| *Civil Code* Art. 586(1)–(2) | Actual delivery and the 20% cap; excess lacks deposit effect | `effectiveDepositFifthFen`, `excessFifthFen` | `deposit_split_conserved`, `effective_deposit_bounds`, `effective_deposit_below_cap`, `effective_deposit_saturated`, `effective_deposit_monotone`, `effective_deposit_zero_delivery` |
| *Civil Code* Art. 586(2) | Delivery above the agreement, one-fen boundaries around the cap, and exact sub-fen values | `effectiveDepositFifthFen`, `excessFifthFen` | `actual_delivery_changes_agreed_amount`, `deposit_cap_one_cent_boundaries`, `deposit_fractional_cent_preserved` |
| *Civil Code* Art. 587 | Double return upon recipient default: effective-deposit principal plus an equal penalty | `receiverDefaultReturnFifthFen` | `receiver_return_principal_split`, `excess_not_doubled` |
| *Civil Code* Art. 588(2) | Supplement only the loss beyond the deposit; net relief excludes principal | `depositNetReliefFifthFen` | `deposit_net_relief_eq_max`, `deposit_net_relief_when_loss_covered`, `deposit_net_relief_when_loss_exceeds` |
| *Civil Code* Art. 588(1), with supportable liquidated damages externally determined under Art. 585 | Choose deposit relief or liquidated damages; separate principal when comparing remedies | `RemedyChoice`, `chosenNetReliefFifthFen` | `remedy_choice_no_stacking`, `liquidated_damages_choice`, `relief_comparison_excludes_principal` |

**Scope:** Under [the published Civil Code](https://gdca.miit.gov.cn/zwgk/zcwj/flfg/art/2020/art_573d6ef5018b46b6a4e1f31ca085a710.html), Article 588(1) presupposes both clauses were agreed and, following breach by one party, the other elects a remedy. Under paragraph (2) the other party must claim the excess loss, and recoverability is determined externally. These 17 theorems prove arithmetic and choice structure, assuming a valid principal contract, ordinary default earnest money, and legally established applicability of the whole-contract penalty. Special deposit types, ordinary partial performance, purpose-defeating breaches by both parties, force majeure, assessment of loss, adjustment of liquidated damages, and the restitution basis for excess payments are not modeled. [Articles 67–68 of the Supreme People's Court interpretation](https://www.court.gov.cn/zixun/xiangqing/419382.html) provide scope guidance only. This topic registers no new `SEMANTIC_FAULTS`.

## XII. Civil Code Payment Allocation, Articles 560–561 (Stage II v0.2)

This topic reuses [`corpus/civil_code_contracts.md`](../../corpus/civil_code_contracts.md), without adding a corpus text or defect record. Legal applicability to voluntary payment, the effect of agreements and designations, and lawful balances are established externally. The two-debt Article 560 model and the single-debt Article 561 model are independent, not a verified combined algorithm for every case.

### 1. Costs, Interest and Principal Within One Debt (`CnLaw/Semantics/ContractPayment.lean`)

All fields of `DebtAmounts` and the inputs and outputs of `allocate`, `remaining` and `unappliedFen` use integer fen. The statutory entry point `statutoryAllocation` requires a positive, insufficient payment and verified ordinary terms, including no different agreement and legally payable balances. `statutoryAllocation_iff` and `statutoryAllocation_none_iff` characterize all accepted and rejected cases. Restitution or another application of unapplied payment requires a separate basis.

| Provision | Rule and boundary | Lean 4 symbols | Theorems |
|---|---|---|---|
| Art. 561, Items (1)–(3) | Allocation total, per-component bounds, and payment/debt conservation | `DebtAmounts.totalFen`, `allocate`, `remaining`, `unappliedFen` | `allocation_total`, `allocation_bounds`, `component_conservation`, `payment_conservation`, `remaining_total` |
| Art. 561, Items (1)–(3) | No payment to a junior component before a senior one is paid; condition for reducing principal | `allocate` | `fees_before_interest_and_principal`, `interest_before_principal`, `principal_payment_iff` |
| Art. 561, fixed balances | A larger payment cannot reduce any allocation or increase any remaining balance | `allocate`, `remaining` | `allocation_monotone`, `remaining_antitone` |
| Art. 561, repeated payments on static balances | Splitting and combining payments agree only with no intervening accrual, costs or balance adjustments | `allocate`, `remaining`, `unappliedFen` | `remaining_after_split_payment`, `allocation_after_split_payment`, `unapplied_after_split_payment` |
| Art. 561, computational boundaries | Zero/full payment; RMB 1,000 reduces principal by RMB 700; one-fen priority and overpayment boundaries | `allocate`, `remaining`, `unappliedFen` | `zero_payment`, `full_payment`, `payment_example`, `priority_one_cent_boundaries`, `payoff_one_cent_boundary` |


### 2. Selection and Exact Proportions Between Two Debts (`CnLaw/Semantics/ContractDebtAllocation.lean`)

`PriorityKey` records independently confirmed relative priorities: a smaller `securityOrder` means less security, a smaller `burdenOrder` means a heavier burden, and a smaller `dueOrder` means earlier maturity. Arbitrary identifiers cannot replace equal priority. The statutory branch requires both debts to be due; a valid designation also requires payment not to exceed the designated balance. The caller-facing entry point is `allocationFor`, which returns `none` for assessment when premises are missing, including the whole request when a designated balance is exceeded. The underlying `allocate` only verifies arithmetic after an order has been selected.

`allocationFor_supported_iff` characterizes the public entry point, including the positive, insufficient-payment condition. Both debts must have a positive outstanding balance. Inputs with either balance zero return `none`. Outputs are `firstNum / denominator` and `secondNum / denominator` fen. `unappliedFen` separately records payment exceeding the two debts' combined balance in the arithmetic layer. Full and excess payments do not trigger the statutory priority of Article 560. The denominator is proved positive, including a denominator of one for zero balances. No floating-point calculation or sub-fen rounding is used.

| Provision | Rule and boundary | Lean 4 symbols | Theorems |
|---|---|---|---|
| Art. 560(1) | Refer different agreements or unconfirmed premises/ranks for assessment; a valid designation takes priority; no automatic spillover of excess designated payment | `Instruction`, `route`, `allocationFor` | `agreement_requires_review`, `unconfirmed_case_requires_review`, `unconfirmed_statutory_order_requires_review`, `designation_overrides_statutory_order`, `designation_excess_requires_review` |
| Art. 560(2) | Compare two due debts by security, burden, then maturity; allocate proportionally on a tie | `PriorityKey`, `statutoryOrder`, `route` | `less_security_first`, `heavier_burden_first`, `earlier_due_first`, `equal_priority_is_proportional`, `confirmed_statutory_route` |
| Art. 560, amount properties | Positive denominator, zero balances, conservation of allocations and total payment, and per-debt caps | `ExactAllocation`, `allocate` | `allocation_denominator_positive`, `zero_balances_leave_payment_unapplied`, `allocation_conserved`, `payment_accounted_for`, `allocation_no_overpayment` |
| Art. 560(2), fixed priorities | No junior allocation before the senior debt is paid; a larger payment cannot lower either exact allocation | `allocate` | `first_priority_not_bypassed`, `second_priority_not_bypassed`, `allocation_monotone_payment` |
| Art. 560(2), equal priority | Preserve the debt ratio; exchanging debts only exchanges outputs | `allocate` | `proportional_swap`, `proportional_ratio` |
| Art. 560, boundary examples | RMB 3,000 against 6,000/4,000; one fen at 1:2; ranking dimensions, designation and assessment gates | `statutoryOrder`, `allocate`, `allocationFor` | `proportional_ordinary_example`, `fractional_fen_preserved`, `priority_dimension_examples`, `designation_and_review_examples` |

The two modules add 45 public theorems, all registered in `CnLaw/AxiomAudit.lean`. Split-payment properties concern only Article 561's static single-debt balances; they do not assert invariance when Article 560 priorities change. [Article 56 of the Contracts General Provisions Interpretation](https://www.court.gov.cn/zixun/xiangqing/419382.html) is cited only to delimit scope. Set-off, comprehensive ordering of unmatured debts and compulsory enforcement are not automatically modeled. No `SEMANTIC_FAULTS` are added.

## Civil Code Real Rights and Article 278 Voting Thresholds

### 1. Corpus and Current-Law Sources

[`corpus/civil_code_property.md`](../../corpus/civil_code_property.md) was obtained with the prescribed fetch script from the LawRefBook/Laws mirror, preserving Articles 205–462: 258 articles, 333 paragraphs and 97 items. It maps to `法律/民法典` and `CnLaw.Generated.CivilCodeProperty`; `civil_code_property_numbering_ok` and `civil_code_property_increasing_ok` prove continuity and strict ordering. Its 81 open-textured articles remain marked for human judgment.

The [official Code](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_60fb3863b7364b759123a42d1df568ca.html) and the [archived SPC Condominium Ownership Interpretation](../../corpus/condominium_ownership_interp.md), Articles 7–9, supply the statutory context. Article 7 explains the other major matters in Article 278(1)(9). Articles 8–9 inform the area and headcount inputs: the recorded area in the register, then the measured or contractual area where applicable, and owner counts with the statutory consolidation for unsold or undelivered units and buyers owning multiple units. The caller supplies those facts and the matter classification.

### 2. Numerical Model and 21 Semantic Theorems (`CnLaw/Semantics/OwnersVoting.lean`)

`Measure` records total, validly participating and approving quantities; `Ballot` records both area and headcount. Its three area values sum exclusive-part areas of all, participating and approving owners in one exact integer unit, without adding common-part area. Numerical validity requires positive totals and approving ≤ participating ≤ total in both dimensions. These checks do not establish that both dimensions describe the same owners and valid votes; that is an external premise. `numericalResult` returns `none` for invalid numbers; `some true` / `some false` mean only that the numerical thresholds are met / not met. Participation uses `2 × total ≤ 3 × participating`, ordinary consent uses `participating < 2 × approving`, and enhanced consent uses `3 × participating ≤ 4 × approving`, with no integer division or floating-point rounding.

| Statutory provision / verification purpose | Model symbols | Theorems |
|---|---|---|
| Art. 278(1)(6)–(8) require enhanced consent; other listed matters use ordinary consent | `Matter`, `Matter.consentKind` | `enhanced_matters_iff` |
| Art. 278(2): both dimensions at both stages, with numerical validity | `numericalResult`, `MeetsThresholds` | `numerical_result_true_iff`, `numerical_result_false_iff`, `numerical_result_none_iff`, `invalid_input_returns_none`, `invalid_input_examples`, `acceptance_requires_both_quorums` |
| Positive totals and quorum imply positive participation denominators | `Measure.Valid`, `Measure.HasQuorum` | `quorum_requires_positive_participation` |
| Two thirds and three quarters include equality; a majority excludes one half | `HasQuorum`, `OrdinaryConsent`, `EnhancedConsent` | `quorum_includes_two_thirds`, `ordinary_excludes_one_half`, `enhanced_includes_three_quarters`, `consent_boundary_examples`, `participation_boundary_examples` |
| Enhanced thresholds imply ordinary thresholds; more approvals with fixed participants preserve acceptance | `MeetsThresholds` | `enhanced_consent_implies_ordinary`, `enhanced_thresholds_imply_ordinary`, `approvals_monotone` |
| Art. 278(1)(5)–(6): 120 equal-area owners, 80 participants and 45 approvals distinguish use from raising of maintenance funds | `uniformBallot`, `numericalResult` | `use_and_raise_funds_differ` |
| Implementation error: using all owners instead of participants as the consent denominator | `MeetsThresholds` | `total_denominator_rejects_eligible_votes` |
| Implementation error: omitting either area or headcount conditions | `numericalResult` | `owners_only_check_is_insufficient`, `area_only_check_is_insufficient` |
| With unchanged approvals, more participants can lower the approval share; an institutional effect | `uniformBallot`, `numericalResult` | `increased_participation_can_change_result` |

**Legal boundaries:** Owner eligibility, aggregation, area sources, voting scope, proxies and ballot validity, valid participation (not merely notice delivery), matter classification, procedure, local rules and minority rights require external legal and factual determinations. Without these premises, arithmetic cannot establish resolution validity. Article 279’s unanimity of interested owners and Article 281(2)’s emergency repair route are outside this model; Article 280(2)’s revocation remedy requires separate assessment. [Case 5 of the SPC’s December 4, 2026 property-dispute cases](https://www.court.gov.cn/zixun/xiangqing/519391.html) illustrates that a majority decision can still infringe minority rights; it is not a new interpretation changing the ratios. This review found no published revision changing those ratios, without claiming that future revisions cannot occur. This topic verifies implementation of current rules, adds no `SEMANTIC_FAULTS` or amendment draft, and leaves the defect register unchanged.

## Annual special additional deduction boundary correction

| Provision | Lean 4 symbols | Core theorems |
|---|---|---|
| [STA Announcement 2022 No. 7](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5196775/content.html) Art. 3(1), (7); [STA Announcement 2023 No. 14](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5213592/content.html) items 1, 8 | `ChildDeduction`, `ChildDeduction.annualFen` | `child_deduction_exact`, `child_deduction_annual_bound`, `child_deduction_partial_year_example` |
| STA Announcement 2023 No. 14 items 2, 8 | `elderlyMonthlyCapFen`, `SpecialAdditionalDeductions.valid` | `shared_elderly_valid_cap`, `only_child_elderly_valid_fixed`, `shared_elderly_boundary_example` |

The model computes individual annual claims at rates effective from 2023. Actual eligible months, legal status and household allocations (including no duplicate entries for the same child, parental allocation, and the aggregate allowance across joint supporters), and multi-year limits on other items remain caller responsibilities. This correction changes neither the official corpus skeleton nor the legislative-defect catalog.

---

## *Private Lending Judicial Interpretation* (2020 2nd Amendment) Arts. 24–29 Mapping (`CnLaw/Semantics/PrivateLending.lean`, Stage II v0.2 Increment)

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Theorems (Anchors vs. Specifications) |
|---|---|---|---|
| *Private Lending Interpretation* Art. 24 | The court rejects a claim for interest during the term if none was agreed. If the obligation remains unclear after interpretation, the same result applies between two natural persons. Otherwise the court determines interest from the contract and the transaction. An established obligation with an unclear rate or unit requires a finding on the rate. | `RateAgreement`, `termInterest` | `termInterest_evidence_iff`, `termInterest_agreed_600` |
| *Private Lending Interpretation* Art. 25(1) | 4× one-year LPR protection ceiling for agreed loan interest (exact basis-point model) | `bpsScale`, `lprCapBps`, `art25ProtectedRateBps` | Spec: `art25_protected_le_bounds`, `art25_protected_eq_agreed_iff` |
| *Private Lending Interpretation* Art. 26 | Restoring actual disbursed principal under pre-deducted interest (`Option Nat` guard) and exact cross-multiplication breach under 4× LPR | `art26ActualPrincipalFen` | **Anchors**: `art26_pre_deduction_exceeds_four_lpr_cap`, `art26_art29_concrete_anchor`; Spec: `art26_actual_principal_some_iff`, `art26_actual_principal_none_of_ge` |
| *Private Lending Interpretation* Art. 27(1)–(2) | Equal-period compounding vs. full-term 4× LPR simple-interest cap on initial principal (exact common-denominator numerators & `periods ≥ 2` induction) | `compoundAmountNum`, `simpleCapAmountNum`, `art27SupportedAmountNum` | **Anchors**: `art27_compound_strictly_exceeds_simple_cap`, `art27_two_period_concrete_100k`; Spec: `art27_single_period_no_gap`, `art27_supported_le_simple_cap` |
| *Private Lending Interpretation* Art. 28 | A lender may claim from the first day overdue. The model refers an agreed positive overdue rate to paragraph 1, which separately caps it at four times the one-year LPR at contract formation. For an absent or unclear overdue agreement, paragraph 2 distinguishes the one-year LPR on the first day overdue from the protected contractual term rate. | `overdueInterest`, `overdueInterestAt` | `overdueInterest_statutory_iff`, `overdueInterestAt_after_default`, `overdueInterest_agreement_regressions` |
| *Private Lending Interpretation* Art. 29 | Combined 4× LPR cap across optional overdue interest, liquidated damages, and other fees (`Option Nat`) | `art29ProtectedTotalBps` | **Anchor**: `art26_art29_concrete_anchor`; Spec: `art29_none_components`, `art29_total_capped_at_four_lpr`, `art29_monotone` |

Consider supplementary agreements and establish the scope of any interest waiver. The model treats a waiver limited to the loan term as allowing a claim for default interest at the one-year loan prime rate (LPR) on the first day overdue, in the absence of an overdue interest agreement. An express zero overdue rate waives default interest. In the case reported by the Dong’e court, the note was silent on interest. The judge’s commentary also discusses loans expressly made interest-free. It illustrates the distinction in practice. Article 28 supplies the current statutory benchmark. [Civil Code Articles 676 and 680](../../corpus/civil_code_contracts.md) · [SPC text of Articles 24 and 28](https://www.court.gov.cn/zixun/xiangqing/282621.html) · [Dong’e court case note](https://www.sdcourt.gov.cn/lcdafy/370795/370801/44565375/index.html)

If the existence of a term-interest obligation remains unclear after interpretation and no overdue interest obligation can be established, the model uses the first overdue day’s LPR when both parties are known to be natural persons. If either is a legal entity or other organization, or their status is unknown, the model calls for evidence. If the parties agreed to interest for either period but the rate could be monthly or annual, that rate still requires a finding. If a positive term rate is established and the overdue agreement is absent or remains unclear, the model carries forward the term rate subject to the fourfold cap based on the one-year LPR at contract formation. `overdueInterestAt` looks up the formation and first-overdue-day quotes separately. A later observation date tests whether default has begun. Calculating the amount due also requires a principal and an accrual period. [SPC judicial Q&A, third series, question 1](https://www.court.gov.cn/zixun/xiangqing/428772.html) · [Reprinted judicial Q&A on the reference date, C2024120300095](https://www.thepaper.cn/newsDetail_forward_33699075)

In Changle case (2022) Min 0112 Min Chu 2930, a note between two natural persons specified 13 per 10,000 without saying whether the rate was daily, monthly or annual. On the note alone, `termInterestWithFinding` and `overdueInterestAtWithFinding` both refer the rate for determination. The court treated the term-interest agreement as unclear and denied interest for the loan term. It also found no agreed overdue rate and applied Article 28(2)(1), awarding 3.70% per year from 2 July 2022. Supplying the court’s term-rate finding separately reproduces those two results. The SPC’s 2024 Q&A explains that when natural persons agree to pay interest but leave the rate unit unclear, evidence such as their trading practice may establish the rate. An annual rate so established enters the model subject to the Article 25 cap. [Changle first-instance judgment, archived copy](https://zh.wikisource.org/wiki/张某文与李某玉民间借贷纠纷一审民事判决书) · [2024 SPC judicial Q&A, question 1](https://www.court.gov.cn/zixun/xiangqing/428772.html)

Explicit assumptions & not modeled: Art. 27 explicitly assumes equal-length compounding periods with a uniform per-period rate; Art. 29 assumes liquidated damages and other fees are converted to annualized basis points externally. Not modeled: the two interest periods in first-instance cases newly accepted after August 20, 2020 on contracts formed before that date (Art. 31(2)), prepayment exceptions (Art. 30), multi-period partial-payment appropriation order, and factual adjudications such as contract invalidity or unlicensed professional lending.

## Incremental Topic: PRC Criminal Law Arts. 70–71 Sentence Merging (`CnLaw/Semantics/CriminalSentenceMerge.lean`)

Based on the archived [Criminal Law (General Part)](../../corpus/criminal_law_general.md) Arts. 69(1), 70, and 71, `art70OmittedCrimeMerge` and `art71NewCrimeMerge` model integer-month sentencing intervals over `priorMonths ∈ [6, 240]`, `additionalMonths ∈ [6, 180]`, and `served < priorMonths` (using `Option Nat` for `servedMonths` and returning `none` outside valid bounds), with 11 public theorems. Each row uses the prior term ordered for execution and the same time served at discovery (Art. 70) or commission (Art. 71) and at sentence calculation. Selecting the cap from the sentences on individual prior counts requires those additional inputs.

| Category / Statutory basis | Model symbols | Theorems |
|---|---|---|
| **Anchor**: Art. 71 total actual lower bound dominates Art. 70 (strict when `s > 0 ∧ p - s < q`) | `art70OmittedCrimeMerge`, `art71NewCrimeMerge` | `art71_total_lower_ge_art70` |
| **Anchor**: Art. 71 total actual upper bound dominates Art. 70 absent a 35-year threshold drop with `s < 60` | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `art69CapMonths` | `art71_total_upper_ge_art70_when_no_threshold_drop` |
| **Anchor**: Upper-bound inversion when `420 ≤ p + q`, `p - s + q < 420`, and `0 < s < 60` (`s + 240 < 300`) | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `art69CapMonths` | `art71_total_upper_strictly_below_art70_inversion` |
| **Anchors (`decide`, 0 axioms)**: 15y/10y/15y with a 20-year remaining maximum and a 30-year cumulative maximum, 20y/1y/15y 48-month upper-bound inversion, 5y break-even & `none` boundaries | `art70OmittedCrimeMerge`, `art71NewCrimeMerge` | `art70_vs_art71_concrete_exceeds_cap`, `art70_vs_art71_concrete_35y_inversion`, `art70_vs_art71_concrete_boundary_and_none` |
| **Spec lemmas**: `none` on out-of-range single-date input, `servedMonths = none` agreement, non-empty intervals & caps | `art70OmittedCrimeMerge`, `art71NewCrimeMerge`, `effectiveServedMonths` | `art70_none_when_served_ge_prior`, `art71_none_when_served_ge_prior`, `art70_art71_agree_when_unserved`, `art70_outcome_well_formed`, `art71_outcome_well_formed` |

### Review of findings against accompanying judicial interpretations

The [source-by-source cross-check](interpretation-crosscheck.md) covers the six labor and 26 civil texts against all 22 findings. The four entries below show the links to the semantic models.

| Finding and primary provision | Scope of the interpretation | Verification and remaining work |
|---|---|---|
| `54190c21107c` Labor Contract Law Art. 14(2)(3) | [Labor Dispute Interpretation (II), Art. 10](../../corpus/labor_dispute_interp2.md) lists four grounds for recognizing two consecutive fixed-term contracts. | The count is now verified alongside the renewal conditions. The employee’s choice and statutory exclusions require separate findings. [Model and proofs #33](https://github.com/lean-cn-law/lean-cn-law/pull/33) |
| `7656e5a94321` Company Law Art. 15(3) | Under [Security Interpretation Art. 10](../../corpus/civil_code_security_interp.md), a single-member limited liability company that guarantees its shareholder’s obligation cannot avoid liability by invoking defects in its resolution procedure. | The [model](../../CnLaw/Semantics/CompanyLaw.lean) distinguishes external liability from internal voting after recusal. Applicability to single-shareholder joint-stock companies requires separate review. |
| `5a5903d5a125` Enterprise Bankruptcy Law Art. 113(3) | [Bankruptcy Interpretation (II), Art. 24(3)](../../corpus/bankruptcy_interp2.md) addresses claims arising from the return of abnormal income under Art. 24(1)(2). The portion above the enterprise’s average employee wage may be paid as an ordinary bankruptcy claim. | Exclude this scenario from the statement that the excess is unaddressed. The current interpretation and [transitional Article 15](../../corpus/bankruptcy_pending_cases.md) are pinned. `art24_returned_wages_iff`, `art24_other_bases` and `art15_scope_iff` connect the Act’s wage reference to these two cases. [Review #27](https://github.com/lean-cn-law/lean-cn-law/issues/27) |
| `58844d14a402` Enterprise Bankruptcy Law Arts. 31–32 | [Bankruptcy Interpretation (II), Art. 10](../../corpus/bankruptcy_interp2.md) sets a specific reference date for avoidance periods when administrative or compulsory liquidation leads into bankruptcy. | `art10_anchors` distinguishes the three procedural paths. `art10_window_iff` checks acts preceding the resulting reference date. |

---

## Beneficial ownership information

PBOC and SAMR Order No. 3 of 2024, dated 29 April 2024 and effective 1 November 2024, is a departmental rule. The [corpus](../../corpus/beneficial_ownership_measures.md) follows the [State Council Gazette](https://www.gov.cn/gongbao/2024/issue_11386/202406/content_6955755.html). Its text was cross-checked against the [Ministry of Justice copy](https://www.moj.gov.cn/pub/sfbgw/flfggz/flfggzbmgz/202412/t20241224_511771.html). Whitespace is normalized before hashing. No third-party corpus path is asserted.

The numbering and ordering proofs cover Articles 1–17. The shared reference check resolves four distinct links. Article 6(2) points to 6(1), Article 8(1) to 6, Article 10 to 3, and Article 11(2) to 6(1). Repeated mentions of the same target within one paragraph count once. The next section verifies the substantive conditions in Article 3.

### Article 3 · Filing exemption upon declaration

Under [Article 3](../../corpus/beneficial_ownership_measures.md), registered capital or contributions must not exceed RMB 10 million (or its foreign-currency equivalent), and every shareholder or partner must be a natural person. No natural person outside that group may exercise actual control or receive benefits, and no one may exercise control or receive benefits through means other than equity or partnership interests. The exemption applies once the entity makes the declaration and all conditions hold.

The [Lean model](../../CnLaw/Semantics/BeneficialOwnership.lean) takes verified facts and the RMB equivalent in fen. `exemption_iff` proves each condition necessary and the set sufficient. `capital_threshold` and `one_fen_boundary` verify that, with all other conditions met, exactly RMB 10 million qualifies and one fen above fails the test. `exemption_none_iff` gives no result if eligibility to use Article 3 has not been established. Entity classification under Article 2, the foreign branch rule in Article 8, and the reporting deadline under Article 10 require separate assessment.

## Priority Between Two Mortgages under Civil Code Article 414(1)

### 1. Scope and 22 Semantic Theorems (`CnLaw/Semantics/MortgagePriority.lean`)

`MortgageRegistration` distinguishes a registered sequence number from an unregistered mortgage; `MortgageClaim` stores a claim in integer fen and its registration status. The public entry `distribute` requires `article414Applicable = true`, two positive claims and registration data sufficient to determine the statutory order. Sequence numbers must preserve actual registration order. Equal numbers mean that the input has not distinguished priority; they do not establish an actual simultaneous registration or a legal defect.

| Statutory provision / verification purpose | Model symbols | Theorems |
|---|---|---|
| Art. 414(1)(1): registered mortgages rank chronologically | `registrationOrder` | `earlier_registration_first`, `later_registration_second` |
| Item (2): registered before unregistered; Item (3): both unregistered share proportionally | `registrationOrder` | `registered_before_unregistered`, `unregistered_pair_proportional` |
| No arbitrary ordering on equal sequence numbers; determinate registration combinations | `HasDeterminateOrder`, `registrationOrder`, `distribute` | `same_registration_time_requires_review`, `registrationOrder_isSome_iff` |
| Applicability, positive claims, priority routing and every `none` branch | `ValidClaims`, `distribute` | `distribute_eq_some_of_supported`, `distribute_none_iff` |
| Positive denominator, zero/full/excess proceeds, conservation and per-claim caps | `ExactDistribution`, `allocate` | `allocation_denominator_positive`, `zero_proceeds_allocate`, `full_claims_when_proceeds_cover_total`, `allocation_conserved`, `proceeds_accounted_for`, `allocation_no_overpayment` |
| Strict sequential priority and monotonicity in proceeds | `allocate` | `first_priority_not_bypassed`, `second_priority_not_bypassed`, `allocation_monotone_proceeds` |
| Symmetry and cross-multiplied ratio for unregistered claims | `allocate` | `proportional_swap`, `proportional_ratio` |
| Registration-order, proportional and sub-fen examples | `distribute` | `earlier_registered_distribution_example`, `unregistered_distribution_example`, `fractional_fen_preserved` |

Outputs `firstNum / denominator` and `secondNum / denominator` are measured in fen with a shared positive denominator. `surplusFen` records proceeds above the two claims' combined amount, outside their recoveries. The arithmetic layer handles zero-claim inputs defensively, while the public statutory entry rejects them. All 22 public theorems are registered in `CnLaw/AxiomAudit.lean`.

**Legal boundaries:** The model covers only two mortgages under Article 414(1). External review must establish validity of the rights and claims, identity of the property, auction or sale proceeds, registration status and actual chronological order. It does not automatically cover Article 414(2)'s reference application, an arbitrary number of security interests, Articles 415–416, statutory liens, construction-payment priority, maximum-amount mortgages, claim assignments, enforcement distribution or subsequent disposition of excess proceeds. No `SEMANTIC_FAULTS` or amendment draft is added.

---

## Civil Code Cross-Type Security Priority & PMSI Super-Priority (`CnLaw/Semantics/SecurityPriority.lean`)

These comparisons assume valid rights in the same movable and a valid lien arising after the mortgage or pledge. For Art. 57(1), `compareWithPriorFloatingMortgage` uses `art57FloatingPriority` to check the claimant, transaction, secured obligation, asset and verified post-delivery statutory period. The day-10/day-11 example assumes a verified deadline with no extension. Pre-delivery registration, unresolved same-day chronology and competition between two pledges all return an undetermined result.


Corpus sources: `corpus/civil_code_property.md` (Arts. 414, 415, 416, 456) and `corpus/civil_code_security_interp.md` (Art. 57). Positive rule verification (15 public theorems); adds no `SEMANTIC_FAULTS` or amendment proposals.

| Statutory provision / verification purpose | Model symbols | Theorems |
|---|---|---|
| Art. 416 proviso & Art. 456: lien has absolute priority over all non-lien rights including 10-day PMSI | `SecurityRight.lien`, `pairwisePriority` | `lien_beats_all_non_lien_including_pmsi` |
| Art. 416 & Security Interp. Art. 57(1)–(2): registration within 10 days of delivery reverses prior floating mortgage and pledge | `isQualifyingPmsi`, `effectiveNonSuperRight`, `pairwisePriority` | `pmsi_within_10_days_reverses_prior_floating_mortgage`, `pmsi_within_10_days_beats_pledge` |
| Universal antisymmetry of pairwise priority under argument swap | `pairwisePriority`, `flipOutcome` | `pairwise_priority_antisymmetric` |
| Proceeds conservation, non-overpayment, and senior-first satisfaction | `distributeStrictPriority` | `distribute_conserved_and_senior_first` |
| Day-10 vs. Day-11 400k RMB cliff & Art. 415/456/57 concrete matrix (concrete `rfl`) | `pairwisePriority`, `distributeStrictPriority` | `pmsi_day10_vs_day11_cliff_concrete`, `cross_type_priority_matrix_concrete` |
| `Option.none` unregistered branches, >10-day degradation, and multiple-PMSI registration ordering (Interp. Art. 57(3)) | `isQualifyingPmsi`, `pairwisePriority` | `pmsi_unregistered_loses_super_priority`, `unregistered_mortgages_pro_rata`, `pmsi_after_10_days_loses_to_prior_mortgage`, `multiple_pmsi_ordered_by_registration` |
| Subsequent lien and two mortgages: day 10, day 11 and unverified order on the delivery date | `pairwisePriority` | `lien_price_floating_three_claims` |

**Scope boundaries:** Competing liens, intra-day timestamp tie-breaking (`undetermined`), pre-delivery registration, bona fide acquisition, and security contract validity remain external determinations.

---

## Article 1121(2) of the *Civil Code*: v0.2 Refinement Mapping (`CnLaw/Semantics/Succession.lean`, Stage II v0.2 Increment)

> This section adds only the v0.2 refinement. The Phase 1 mapping and "deadlock" wording for Article 1121 above remain unchanged as an archive.

| Statutory Provision | Normative Subject | Lean 4 Modeling Symbols | Core Theorems |
|---|---|---|---|
| *Civil Code* Art. 1121(2) (v0.2 erratum) | Faithful enumeration of both sentences' applicability; "neither has other heirs" located as an enumeration gap rather than mutual predecease | `resolveDeathOrderLiteral`, `resolveDeathOrderPatched` | `diesBeforeLiteral_ignores_counterparty`, `art1121_literal_none_iff`, `art1121_literal_covered_is_some`, `art1121_literal_never_mutual_predecease`, `art1121_literal_eq_patched_when_text_covers` |
| *Civil Code* Art. 1121(2), three-person incident | Pairwise presumption for the spouses under two scopes of “other heirs” | `OtherHeirScope`, `art1121SpousesExample` | `art1121_three_person_heir_scope_divergence` |

Not modeled: evidentiary determination of time of death, factual determination of succession relations, concrete liquidation of creditors' and legatees' interests and ownerless-estate attribution, and case-by-case judicial discretion over the scope of "other heirs."

---

## Criminal Law Commutation & Parole Floors and Hard Bars (`CnLaw/Semantics/CriminalCommutationParole.lean`)

Article 79 supplies the procedural background. The Article 81 model checks time and statutory bars for a verified fixed or life sentence still in execution. The 6–300 month outer range includes combined terms; the judgment, credits and ongoing execution must be established externally. A served term equal to or beyond the original fixed term is outside this model. The two converted restricted death-reprieve categories enter only the Article 78 floor model; both parole queries return out of scope for them.


Corpus source: `corpus/criminal_law_general.md` (Arts. 78, 79, 81). Positive rule verification (12 public theorems); adds no `SEMANTIC_FAULTS` or amendment proposals.

| Statutory provision / verification purpose | Model symbols | Theorems |
|---|---|---|
| Art. 78(2)(1): exact integer-month half-term ceiling `actual ≥ (orig + 1)/2 ↔ 2 * actual ≥ orig` | `ceilHalfMonths` | `ceilHalfMonths_exact_iff` |
| Art. 78(2): multi-round commutation invariance by list induction | `applyOneCommutation`, `applyCommutationRounds` | `multi_round_commutation_never_breaches_half_floor` |
| Art. 78(2)(2)–(3): life (156m) < restricted death reprieve to 25y (240m) < to life (300m) | `commutationFloorMonths` | `art78_heavy_sentence_floor_ladder` |
| Art. 81(1)–(2): hard parole bar on recidivists & ≥10y/life enumerated violent crimes overrides SPC time-waiver | `isParoleAbsolutelyBarred`, `paroleStatutoryEligible` | `art81_hard_bar_overrides_spc_approval`, `art81_recidivist_always_barred`, `art81_spc_waives_time_when_not_barred` |
| Concrete odd-month commutation (15→8m) and 119m vs. 120m violent-crime parole cliff (`decide`) | `applyCommutationRounds`, `paroleStatutoryEligible` | `art78_odd_month_and_multi_round_concrete`, `art81_violent_10y_cliff_concrete` |
| `Option.none` missing served-time branch and non-applicable surveillance/detention kinds | `paroleStatutoryEligible` | `parole_none_when_served_missing`, `parole_none_for_surveillance_and_detention` |

**Scope boundaries:** Substantive judicial assessments (repentance, meritorious service, recidivism risk, community impact), ordinary non-restricted death reprieve transitions, and parole probation/revocation (Arts. 83–86) remain external determinations.

---

## Liquidated damages and deposit relief · Civil Code Arts. 585–588

| Provision | Input and verified result | Lean theorem |
|---|---|---|
| Art. 585(2), Interpretation Art. 64(3) | A reduction or increase requires a request and a supplied adjudicated amount in the corresponding direction. The exclusion clause alone cannot determine the outcome. | `art585_decrease_award_iff`, `art585_increase_award_iff`, `art585_no_request_preserves_agreed`, `art64_exclusion_alone_does_not_change_award` |
| Interpretation Art. 65 | The strict 130% reference is checked by integer multiplication. The court weighs the circumstances and ordinarily denies reduction for malicious breach. The award is a separate input. | `art65_high_reference_iff`, `art65_reference_floor`, `art588_art65_optimal_remedy_flip_concrete` |
| Arts. 586–588 | Given an effective deposit, delivery and an applicable penalty, the net amount excludes returned principal. When compensation for excess recoverable loss is awarded, net relief is the larger of the effective deposit and that loss, in fifths of a fen. | `art587_no_applicable_penalty`, `art588_deposit_topup_eq_max`, `art586_art588_deposit_cap_and_topup_concrete` |

[Model and proofs](../../CnLaw/Semantics/LiquidatedDamagesAdjustment.lean) · [Civil Code](../../corpus/civil_code_contracts.md) · [Supreme People's Court interpretation](../../corpus/civil_code_contract_general_interp.md)

---

## Mixed security and guarantee periods

[Civil Code Article 392](../../corpus/civil_code_property.md), [Articles 692–694](../../corpus/civil_code_contracts.md) and [SPC Security Interpretation Articles 13, 14 and 18](../../corpus/civil_code_security_interp.md) are covered by 21 public theorems in the [Lean module](../../CnLaw/Semantics/MixedJointGuarantee.lean).

| Rule | Model and proof |
|---|---|
| Enforcement conditions met, with no clear agreement on order. Debtor collateral comes first and third-party liability is capped. | `art392Enforce`, `art392_conserved_and_debtor_collateral_first`, `art392_none_debtor_collateral_conserved` |
| Where two third parties agree on mutual contribution and shares of the payment, use those shares. Joint co-guarantees, mutual recourse without agreed shares, and qualifying signatures or seals on a single instrument under Article 13(2) use an established proportion of the amount uncollectible from the debtor. The residual category gives no contribution right. | `art13Contribution`, `art13_distinct_bases`, `art13_share_within_base`, `art13_loss_evidence`. Payment and established loss are separate inputs. A missing loss or loss over payment leaves proportional contribution undetermined. Shares remain exact, including 3/2 fen for half of 3 fen. |
| Assignment to a guarantor is treated as performance of the guarantee. Enforcing as creditor and claiming contribution as guarantor have distinct outcomes. | `art14AssignedClaim`, `art14_claim_assignment_cannot_bypass_art13`, `art392_art13_art14_concrete` |
| An agreed period ending on or before the principal due date is treated as unagreed. No or unclear agreement uses the legally established six-month deadline. A later agreed deadline is preserved. | `effectiveGuaranteeEndDay`, `art692_early_or_equal_resets_to_six_months`, `art692_later_agreement_preserved`. Inputs are days. Article 692(3) grace periods, calendar month ends and statutory holidays are settled before evaluation. |
| A general guarantee uses the first effective suit or arbitration against the debtor. A joint-and-several guarantee uses the first effective demand on the guarantor. Unknown evidence is unresolved. Established absence of the relevant action through the deadline means the period requirement was missed. | `art693Timely`, `art693_general_only_uses_debtor_proceedings`, `art693_joint_only_uses_demand`, `art693_first_action_boundary`, `art693_absence_and_unknown`, `art692_art693_period_concrete` |
| Conservation of contribution. Two complementary shares with the same denominator add up exactly to their common base. | `art13_two_shares_conserved` |
| After timely action under Article 693, Article 694 uses the legally established trigger for a general guarantee (loss of the right to refuse or the applicable Interpretation Article 28 trigger). A joint-and-several guarantee uses the first effective demand date. | `art694StartDay`, `art694_general_trigger`, `art694_joint_first_timely_request`, `art694_requires_timely_action` |
| Interpretation Article 18 concerns recourse against the debtor. After a third party has actually borne guarantee or compensation liability, its remaining recourse equals the payment less amounts already recovered. The same outstanding balance applies when enforcing any surviving security provided by the debtor for that debt. | `art18DebtorRecourse`, `art18_balance_and_security`, `art18_payment_forms_and_guard`, `art694_art18_concrete` |

Article 392 assumes valid security. The Article 13 examples assume no double recovery. Other contractual bases, proportions for three or more guarantors and facts affecting an action's efficacy such as withdrawal of a suit require separate determination. Compensation liability under Article 18 must have been legally borne. Articles 693–694 cover the ordinary litigation, arbitration and demand routes. Direct enforcement of a notarized debt instrument under Interpretation Article 27 is outside this model. For Article 28, service of execution rulings, the one-year period and remaining assets, or actual or imputed knowledge must be established externally. The modeled trigger is later than the principal due date.

## Legislation Law (2023 amendment)

[Source texts, rule conditions and verification records for all 120 articles](https://github.com/lean-cn-law/lean-cn-law/blob/main/docs/en/legislation-law.md)

Articles 10–12 distinguish national legislative power, matters reserved to statute and delegation to the State Council. Articles 13–16 address the terms and termination of a grant, the prohibition on redelegation and temporary adjustment or suspension. A tax delegation example tests the acting body, territorial scope, the last day and an expressly different term. The open exclusion in Article 12 requires affirmative clearance of other excluded matters. An unknown finding or a confirmed additional exclusion cannot establish authority. The caller establishes whether the measure concerns the judicial system, computes calendar deadlines, and supplies the pilot's actual scope. The checks for Articles 61, 63 and 65 cover the stated effective date, publication after amendment, the exception for repeal by another law and the numbering of structural units. [2023 text](../../corpus/legislation_law.md) · [Authority and structure](../../CnLaw/Semantics/Legislation/Authority.lean)

Articles 98–104 are modeled through separate checks for statutory rank, lawful territorial variations, newer and more specific provisions from the same body, and protective retroactivity. For Articles 105–106, the result records the statutory referral. A conflict between a local regulation and a departmental rule first requires a State Council opinion. If it favors the departmental rule, the matter goes to the NPC Standing Committee. The outcomes distinguish missing facts, a known failure of Article 105 conditions and a verified referral. Scope, inconsistency in the same matter and other case-specific facts are supplied by the caller. [Applicability and referral](../../CnLaw/Semantics/Legislation/Conflict.lean)

For joint submissions, Arts. 18 and 30 require at least 30 NPC deputies or 10 Standing Committee members respectively. Agenda inclusion requires a separate decision. Under Arts. 27, 44 and 52 the voting denominator is the entire relevant body. The proofs characterize passage and invalid counts and exhibit an attending majority falling short of a whole-body majority. [Procedure model](../../CnLaw/Semantics/Legislation/Procedure.lean)

[Articles 1–16 by provision](legislation-foundations.md)

See the [article concordance for NPC and Standing Committee proceedings](legislation-npc.md) for the submission, review, consultation, voting and interpretation rules in Articles 17–54.

[Articles 55–97 by paragraph](legislation-local.md) cover implementing deadlines, State Council and local legislation, the Art. 81 approval gate and the Art. 93 two-year rule.

[Verification by article, Arts. 98–120: application, filing, review and supplementary provisions](legislation-review.md)

## Civil Code Book I and the date succession opens

Book I was adopted on 28 May 2020 and took effect on 1 January 2021. Structural checks cover Articles 1–204, with 299 paragraphs and 78 items. [General Provisions corpus](../../corpus/civil_code_general.md) · [Full text published by the Supreme People's Court](https://www.court.gov.cn/zixun/xiangqing/233181.html)

| Authority | Verified rule |
|---|---|
| Article 46 | An interested person may apply for a declaration of death after four years of disappearance, or two years for disappearance resulting from an accident. The two-year restriction falls away if the competent authority certifies that survival is impossible. `ordinary_application_iff`, `accident_application_iff` and `application_boundaries` check standing, certification and the time thresholds. |
| Article 47 | If interested persons apply for declarations of disappearance and death for the same person and the conditions for a declaration of death are met, the court must declare death. `competing_applications_iff` checks this obligation. |
| Articles 48 and 1121(1), SPC Succession Interpretation I, Article 1 | Actual death opens succession. Under a declaration of death it opens on the date of judgment in ordinary cases or on the date of the accident in an accident-disappearance case. `succession_dates` and `accident_date_independent_of_judgment` connect the two Books. A pending application alone supplies no date. |

Standing, cause of disappearance, completed statutory years, official certification and the court's declaration are factual inputs. [Model and theorems](../../CnLaw/Semantics/DeclarationOfDeath.lean) · [Succession Book](../../corpus/civil_code_succession.md) · [Succession Interpretation I](../../corpus/civil_code_succession_interp1.md)

## Civil Code Book IV and portrait licensing

[Book IV](../../corpus/civil_code_personality.md) covers Articles 989–1039, comprising 51 articles, 73 paragraphs and 30 items. Under Article 1022(1), either party may terminate at any time if the term is unspecified or unclear, with reasonable advance notice. Under paragraph 2 a portrait holder with proper grounds may terminate a fixed-term licence and must give reasonable advance notice. If termination causes the other party loss, the holder owes compensation unless the reasons are not attributable to the holder.

`fixed_term_iff`, `indefinite_either_party` and `exercise_requires_both` distinguish entitlement and notice. Given a fixed-term termination on proper grounds, `compensation_iff` checks paragraph 2's loss and attribution exception. Proper grounds, reasonable notice, causal loss and attribution are factual inputs. Article 1023 refers name licensing to the portrait-licensing rules and natural-person voice protection to portrait-right protection. `distinct_analogies` distinguishes the two scopes. [Model and theorems](../../CnLaw/Semantics/PortraitLicence.lean)

## Civil Code Book V and divorce by registration

[Book V](../../corpus/civil_code_family.md) covers Articles 1040–1118, comprising 79 articles, 127 paragraphs and 36 items. Under Article 1076 both spouses must consent, sign a written agreement addressing child support, property and debts, and apply in person. Article 1077 sets two successive thirty-day periods. From the day after receipt, either spouse who no longer wishes to divorce may withdraw the application during the first period. During the second period, starting on the day after the first expires, both spouses must apply in person for the certificate. Failure to apply within that period counts as withdrawal. Article 1078 requires the registrar to establish voluntariness and agreement before registering the divorce and issuing the certificate.

`distinct_windows` proves that the periods do not overlap. `late_without_joint_filing` and `timely_filing_prevents_lapse` distinguish missed applications from timely applications awaiting review. `actual_withdrawal_precludes_deemed` proves that an actual valid withdrawal precludes a later deemed withdrawal for the same application. The model uses dates of recorded events, actual valid withdrawals and verified statutory-holiday extensions. Article 50 of the Ministry of Civil Affairs' registration rules specifies the starting day and holiday extension for each period. Without extensions, withdrawal is available on day 30 and joint certificate applications run from day 31 through day 60. [Model and theorems](../../CnLaw/Semantics/DivorceRegistration.lean) · [Ministry registration rules](https://www.wxbh.gov.cn/doc/2025/05/12/4561089.shtml)

The adoption exceptions in Articles 1099 and 1103 cite chains of articles qualified by individual items. Regression checks verify all eight article and paragraph references and confirm that item 3 exists in Articles 1093 and 1094 and item 1 in Article 1098. [Citation tests](../../scripts/test_contract_corpus.py)

## Civil Code references to books, chapters and sections

The structural audit follows the printed headings. Article 497(1)(1) refers to Book I, Chapter VI, Section 3 (Articles 143–157). Article 1001 refers to both Books I and V. Article 20 of the SPC interpretation on temporal effect refers to Chapters IV and V of Book III (Articles 509–534 and 535–542). The register lists 15 target occurrences within the seven books and 23 in five judicial interpretations, retaining the source paragraph, line, wording and article range. A qualifier can restrict the relevant provisions within a division: Article 285, for example, concerns property service contracts. [Generated reference register](https://github.com/lean-cn-law/lean-cn-law/blob/main/reports/civil_structure_refs.json)

## Civil Code Book VII and multiple tortfeasors

[Book VII](../../corpus/civil_code_tort.md) covers Articles 1164–1258, comprising 95 articles, 120 paragraphs and 11 items. Article 1168 imposes joint and several liability for injury caused by a jointly committed tort. Article 1170 requires dangerous conduct by multiple actors and injury caused by one or more of them. If the specific tortfeasors can be identified, they bear liability. Otherwise the actors are jointly and severally liable.

Articles 1171 and 1172 cover separate tortious acts causing the same injury. Article 1171 imposes joint and several liability if each act was sufficient to cause the entire injury. Under Article 1172, the actors bear their respective shares if those shares can be determined, and otherwise divide liability equally. `independent_sufficiency_controls` and `separate_acts_fallback` check this boundary. In the equal-share case with three actors, each actor's fraction is one third. The number of actors, joint conduct, causation, individual sufficiency and whether shares can be assessed are factual inputs. [Model and theorems](../../CnLaw/Semantics/MultipleTortfeasors.lean)

## Work injury caused by a third party

Article 8 of SPC Interpretation [2014] No. 9, effective 1 September 2014, concerns an employee injured through a third party and proceedings brought by that employee or a close relative. The functions take the cause of the injury, procedural history and evidence of payment as inputs. [SPC publication](https://www.court.gov.cn/fabu/xiangqing/6775.html) · [Archived text](../../corpus/work_injury_admin_interp.md) · [Model and proofs](../../CnLaw/Semantics/ThirdPartyWorkInjury.lean)

| Paragraph | Question before the court | Consequence |
|---|---|---|
| 1 | Did the department refuse to accept the application or recognize the injury because the employee or a close relative had sued the third party or received civil compensation? | A proven suit or receipt is legally insufficient to support either refusal. A disproved assertion contradicts the evidence. An unverified assertion requires evidence. A different ground calls for separate review. The other recognition requirements still apply. |
| 2 | Has the department recognized the injury, and is the employee or a close relative suing the administering agency for benefits? | The court supports the request if it is established that no civil suit was filed against the third party **or** civil compensation has yet to be received. Where both facts are unknown, or the claimant sued and received compensation, this paragraph alone supplies no outcome. The benefit items and amounts require assessment. |
| 3 | Did the agency refuse benefits on the ground that the employee or a close relative had sued the third party that caused the work injury? | If the suit was filed, the court rejects that ground, subject to the exception for medical expenses actually paid by the third party. An established absence of suit contradicts the asserted ground. An unverified suit requires evidence. A different ground calls for separate review. |

Suppose the third party, or an insurer acting on its behalf, pays the hospital RMB 4,000 directly towards the employee’s RMB 10,000 bill. Once the payment is matched to the bill, RMB 4,000 falls within the paragraph 3 exception. The remaining RMB 6,000 still requires a benefits assessment. The hospital’s receipt alone does not establish that the employee or relative received civil compensation. A judgment confirmed wholly unpaid on this bill puts zero within the exception. An unknown payment, an uncertain allocation, or a sum attributed to the bill in excess of the charge requires verification. Compensation for other losses contributes nothing to this medical expense.

## Full text of the Civil Code, including the supplementary provisions

The published ranges are I, 1–204; II, 205–462; III, 463–988; IV, 989–1039; V, 1040–1118; VI, 1119–1163; VII, 1164–1258; and supplementary provisions, 1259–1260. `CnLaw.CivilCode.complete_numbering` joins the eight actual Lean corpora and proves that their 1,260 articles run from 1 in unit steps. [Whole-Code proof](../../CnLaw/CivilCode.lean)

The text adopted on 28 May 2020 and effective 1 January 2021 was compared against the Supreme People's Court publication and Yueyang municipal government's publication of Presidential Order No. 45. The comparison preserves the numeric article identifier, paragraph and item breaks and punctuation, ignoring whitespace within each segment. The repository and both publications produce the same SHA-256 over all 1,260 articles. The regression test separately scans all 62 explicit article-number mentions in the body and its items and verifies a resolved target for each. Contracts Articles 466, 474, 475, 484 and 485 point to General Provisions Articles 142, 137, 141, 137 and 141 respectively. No external target in the repository audit refers to a Civil Code article. [SPC text](https://www.court.gov.cn/zixun/xiangqing/233181.html) · [Yueyang publication](https://www.yueyang.gov.cn/web/2570/2611/3940/content_1738813.html) · [Full-text and reference regression tests](../../scripts/test_civil_code_complete.py)

[Supplementary Article 1259](../../corpus/civil_code_supplementary.md) supplies inclusive endpoints for the terms rendered as “at least”, “at most”, “within” and “expiry”, and excludes equality for “short of”, “exceeds” and “outside”. `exact_endpoint` checks that classification, with `within_iff` and `exceeds_iff` as concrete interval rules. Article 1260 specifies the Code's commencement and nine simultaneous repeals. `repeal_iff`, `nine_distinct_repeals` and `commencement_boundaries` verify the list and the effective day. Which law applies to earlier facts is separately governed by the SPC transitional provisions. [Model and theorems](../../CnLaw/Semantics/CivilCodeSupplement.lean) · [SPC transitional provisions](../../corpus/civil_code_time_effect.md)

## Insurance Law Article 56 and double insurance of property

The model covers ordinary property insurance. Under Insurance Law Article 182, marine insurance is governed first by the applicable Maritime Law rules and requires separate review. Article 56(4) requires at least two separately concluded, effective contracts with at least two distinct insurers covering the same subject matter, insurable interest and event, with combined sums insured that **exceed** the insurance value. The model records the policyholder on each contract. For the part of the property covered by both policies, it separately records who held the interest at the time of the event and the basis of that interest. A policy covering the cargo owner’s ownership interest and another covering only the carrier’s liability insure distinct interests, even in the same cargo and event. If the other conditions could be met and evidence of the interest is missing, qualification remains pending. [Archived Article 56](../../corpus/insurance_law_2015_article_56.md) · [Insurance Law Articles 12 and 48](https://fgk.chinatax.gov.cn/zcfgk/c100009/c5211796/content.html)

In Shanghai Financial Court case (2025) Hu 74 Min Zhong 147, the owner and mover took out separate policies, both naming the owner as an insured. The court found double insurance because both policies fully covered the owner’s interest in the same transfer-chamber assembly at the time of the accident. Six insurers jointly underwrote one contract, policy 02M. Policy 055 was a second contract. The lead insurer’s 30% share of the assembly’s value under 02M plus the sole insurer’s 100% under 055 establishes a lower bound of 130%. Those two shares already exceed the value. The settlement replay uses an incomplete insurer roster and stays pending. The court attributed half the cover on the assembly to each contract. The court separately applied the contractual deductibles and accounted for the payment already made to determine contribution. Those calculations are outside the replay. [Shanghai Financial Court appeal judgment](https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNaOpu6Y3NMPx1tUxNDe6xSZ3c3hoPTIPdcssz)

When migrating an existing `Risk`, retain `policyholder`. The old numeric interest ID alone establishes neither the holder nor the basis at the time of the event. Set `Risk.interest` from verified evidence of both, or use `none` if either remains unknown. The third `Portfolio` field, `policyCount : Option Nat`, records the independently verified number of distinct effective contracts covering the overlap. Use `some 1` for one coinsurance contract, which falls outside the definition even with several insurers. Use `some 2` for two verified contracts. An unknown count is `none` and leaves qualification pending if the remaining conditions could be met. Count contracts from the policy evidence, independently of the insurer rows.

A verified same-risk subtotal above the value already establishes strict excess. A subtotal at or below the value leaves excess open until all insurers have been identified. For settlement the model waits for the full roster, including insurers from whom payment was never sought, so that each share uses the correct denominator. A partial or unverified roster, unknown regime or missing coverage facts leaves settlement pending. An aggregate equal to the value on a complete roster falls outside the definition.

Under Maritime Law Article 251 (effective 1 May 2026), absent a contrary agreement the insured may claim from any insurer up to an aggregate recovery equal to the value of the damage, and an insurer paying more than its proportional liability may recover the excess from underpaying insurers. [Maritime Law Article 251](https://www.ssf.gov.cn/portal/rootfiles/2025/12/10/1767095839072960-1767095839080717.pdf#page=71)

Establish each policy’s effective sum under Article 55 and any other applicable rules, then consolidate the same insurer’s cover for the risk into one row. The model uses that consolidated amount without automatically capping each insurer’s row at the insurance value. Duplicate insurer IDs, zero sums and a zero insurance value paired with positive effective cover require correction. Paragraph 2 caps the **combined indemnity** at the insurance value even if an allocation agreement applies. Within the ceiling, an applicable agreement governs the split. Otherwise each insurer pays its proportion of the assessed indemnity based on its share of total effective cover. An unknown indemnity or unresolved allocation terms leaves the split pending. Paragraph 1 notice and the policyholder’s paragraph 3 right to request proportional premium refunds on the excess require separate assessment. [Model and proofs](../../CnLaw/Semantics/DoubleInsurance.lean)

For property valued at RMB 1 million with cover of RMB 800,000 and RMB 400,000, the statutory shares of a settled RMB 600,000 indemnity are RMB 400,000 and RMB 200,000. Reducing the second policy to RMB 200,000 puts the group exactly at the threshold. `two_insurer_awards` and `definition_boundaries` check both results. `statutory_conserves` proves that all shares sum to the assessed indemnity. `fractional_fen` splits one fen between two equal insurers into exactly half a fen each, before settlement rounding.
