# Formal Verification Audit of Contemporary Chinese Law: A White Paper on Logical Defects, Computational Cliffs, and Practical Risks

> **For Legal Practitioners, Legislators, and the Public**: Every numerical counterexample and logical contradiction in this report is derived from the official, currently effective statutory texts in China's National Database of Laws and Regulations and has been mathematically proved within the kernel of the **Lean 4.36.0** formal theorem prover (zero `sorry`, zero custom axioms). We translate formal symbols back into **statutory text + everyday worked examples + doctrinal classification**, so that each finding can directly support legislative research, legal education, compliance analysis, and practical reference.
>
> **Scope of Application and Disclaimer**: All computational examples presented in this report are static baseline models operating under **explicitly stated assumptions** (for example, assuming no pre-2008 segmented calculation under the *Labor Contract Law*, no jurisdiction-specific social insurance or individual income tax variations, and no local arbitral or judicial calibration divergences). They **do not constitute formal legal advice, tax planning recommendations, or judicial authority** for any specific case, tax filing, or workforce management decision. Concrete cases should be assessed in light of all factual evidence, the latest judicial interpretations, and the advice of qualified legal or tax counsel.

---

## I. Corpus-Wide Structural "Compiler Audit" Findings

We first ran a corpus-wide structural check akin to static compiler analysis across 6 pilot normative texts totaling **284 articles, 410 paragraphs, and 199 items** (see [`reports/skeleton_audit.json`](../../reports/skeleton_audit.json) and [`CnLaw/Generated/SkeletonProofs.lean`](../../CnLaw/Generated/SkeletonProofs.lean)):

| Statute / Regulation / Judicial Interpretation | Legal Tier | Articles | Paragraphs | Items | Open-Textured Articles | Bracket / Numbering Errors |
|---|---|---:|---:|---:|---:|---:|
| *Labor Contract Law of the People's Republic of China* (2012 Amendment) | National Law | 98 | 152 | 80 | 31 (31.6%) | 0 |
| *Regulation on the Implementation of the Labor Contract Law of the People's Republic of China* (2008) | Administrative Regulation | 38 | 40 | 32 | 6 (15.8%) | 0 |
| *Individual Income Tax Law of the People's Republic of China* (2018 Amendment) | National Law | 22 | 43 | 40 | 6 (27.3%) | 0 |
| *Regulation on the Implementation of the Individual Income Tax Law of the People's Republic of China* (2018) | Administrative Regulation | 36 | 52 | 26 | 9 (25.0%) | 0 |
| *Civil Code of the People's Republic of China*, Book VI: Succession (2020) | National Law | 45 | 71 | 21 | 16 (35.6%) | 0 |
| *Interpretation (I) of the Supreme People's Court on the Application of Book VI (Succession) of the Civil Code* (2020) | Judicial Interpretation | 45 | 52 | 0 | 17 (37.8%) | 0 |
| **Total** | — | **284** | **410** | **199** | **85 (29.9%)** | **0** |

- **Cross-Reference Integrity**: Across the pilot corpus, we extracted **90** unique, deduplicated internal and cross-statute cross-references (plus 1 external cross-Book reference to Article 48 of Book I [General Provisions] of the *Civil Code*). **All 90 in-corpus references are proved by the Lean 4 kernel theorem `all_resolved_refs_sound` to exist and remain currently effective**, with zero broken references, duplicate numbers, or skipped article numbers.
- **Honest Marking of "Open Texture"**: Approximately **29.9%** (85 / 284 articles) contain open-textured terms such as "reasonable period," "serious circumstances," "may," or "material misunderstanding" that require case-by-case discretion by human judges. Rather than forcing artificial binarization, the system attaches an `OpenTextureTag` to preserve human adjudicative judgment.

---

## II. What Did We Find? 11 Formally Proved Key Findings in Lean 4 (with Worked Examples)

To avoid misclassifying deliberate legislative flexibility or policy design as a "bug," we conducted a strict doctrinal taxonomy of the **11** machine-verified findings exported in [`results/faults.json`](../../results/faults.json):
- **5 genuine legislative technical defects / computational discontinuities (`legislativeDefect`)**;
- **3 normative gaps awaiting judicial interpretation, administrative interpretation, or tax-administration implementing rules (`interpretiveGap`)**;
- **3 instances of deliberate legislative flexibility, institutional step thresholds, or asymmetric structural design (`constructiveLeave`)**.

---

### Topic 1: The *Labor Contract Law* and Its *Implementing Regulation*

#### 1. [Legislative Technical Defect] Article 47(2) "Dual-Cap" Non-Monotone Cliff: Earn 1 RMB More, Lose 240,000 RMB in Severance
- **Statutory Text** (*Labor Contract Law*, Article 47, Paragraph 2):
  > "Where an employee's monthly wage is higher than three times the local average monthly wage of employees for the previous year published by the people's government of the municipality directly under the Central Government or city divided into districts where the employer is located, economic compensation shall be paid at the rate of three times the average monthly wage of employees, and the maximum period for paying economic compensation shall not exceed twelve years."
- **Where the Defect Lies**: This paragraph imposes both a **"3× local average wage base cap"** and a **"12-year tenure cap,"** yet **both caps switch on abruptly at the exact same threshold**. Whenever an employee's tenure exceeds 12 years (and no pre-2008 segmented calculation under Article 97(3) applies), raising the monthly wage from "exactly 3× the local average wage" to "3× the local average wage + 1 RMB (or even + 0.01 RMB / 1 fen)" instantaneously truncates compensated service from N years to 12 years, creating a severe **non-monotone cliff**.
- **Worked Example** (an employee hired after 2008 with **20 years** of service, where the local previous-year average monthly wage is **10,000 RMB/month** and the 3× cap threshold is **30,000 RMB/month**):
  - **Monthly wage of 30,000 RMB** (not exceeding 3×): Article 47(2) is not triggered; lawful severance is 20 × 30,000 = **600,000 RMB** (and damages for unlawful termination under Article 87 at 2N = **1,200,000 RMB**);
  - **Monthly wage of 30,001 RMB** (just 1 RMB higher): the dual cap triggers; lawful severance drops to 12 × 30,000 = **360,000 RMB** (2N = **720,000 RMB**).
  - **Result**: **An extra 1 RMB in monthly salary slashes lawful severance pay by 240,000 RMB and unlawful termination damages by 480,000 RMB!**
- **Lean 4 Proofs**: [`severance_non_monotone_cliff`](../../CnLaw/Semantics/LaborContract.lean) (a universal theorem holding for **any** `avg > 0` and **any** tenure exceeding 12 years) and [`severance_cliff_concrete_20y`](../../CnLaw/Semantics/LaborContract.lean).

#### 2. [Interpretive Gap Awaiting Judicial Clarification] Article 14(2)(3) Jurisdictional Split on Renewal After Two Consecutive Fixed-Term Contracts
- **Statutory Text** (*Labor Contract Law*, Article 14, Paragraph 2, Item (3)):
  > "Under any of the following circumstances, if the employee proposes or agrees to renew or conclude an employment contract, an open-ended employment contract shall be concluded unless the employee proposes to conclude a fixed-term employment contract: ... (3) two consecutive fixed-term employment contracts have been concluded, the employee does not fall under the circumstances specified in Article 39 or Article 40, Items (1) and (2) of this Law, and the employment contract is to be renewed."
- **Where the Gap Lies**: The trailing phrase **"and the employment contract is to be renewed"** has long split Chinese judicial practice into two competing lines: the Beijing and majority High People's Court position (as long as the employee requests renewal—supported by the renewal-triggers-contracting logic of Article 11 of the *Implementing Regulation*—the employer must conclude an open-ended contract) versus the traditional Shanghai position (presupposing that the employer also consents to renew, failing which the employer may simply terminate upon expiration under Article 44(1)). This ambiguity has produced persistent inconsistent judgments on identical facts. (Note: While the Supreme People's Court's *Interpretation (II) on the Application of Law in the Trial of Labor Dispute Cases*, effective September 2025, further curtails disguised evasion of "two consecutive fixed-term contracts," the syntactic ambiguity at the end of the statute itself still awaits thorough clarification when the *Labor Contract Law* is amended.)
- **Lean 4 Proof**: [`art14_interpretation_divergence`](../../CnLaw/Semantics/LaborContract.lean).

#### 3. [Legislative Technical Defect] Divergent Wage Bases for "Pay in Lieu of Notice" vs. "Economic Compensation"
- **Statutory Text**: Article 20 of the *Implementing Regulation* prescribes that pay in lieu of notice shall be "**determined according to the employee's wage standard for the preceding month**"; by contrast, Article 47(3) of the *Labor Contract Law* defines the monthly wage for economic compensation as "**the employee's average monthly wage for the twelve months prior to termination or expiration**."
- **Practical Risks and Policy Trade-Offs**: For employees with substantial year-end bonuses or quarterly performance pay, a no-fault termination under Article 40 during a low-salary or non-bonus month may cut pay in lieu of notice to half of average monthly earnings, and can even tempt certain employers to suppress performance pay right before dismissal. Conversely, for an employee dismissed under Article 40(1) upon expiration of the statutory medical treatment period—whose preceding month or even preceding 12 months may consist solely of sick-leave pay—or for an employee who recently received a large raise, either single baseline entails trade-offs (see the Comparative Amendment Proposals Table).
- **Lean 4 Proof**: [`notice_pay_base_divergence`](../../CnLaw/Semantics/LaborContract.lean).

#### 4. [Institutional Step Design] Article 19(1) Probationary Period Jump: 35 Months vs. 36 Months
- **Statutory Text** (*Labor Contract Law*, Article 19, Paragraph 1): For a fixed-term contract of at least 1 year but less than 3 years, the probationary period shall not exceed 2 months; for a fixed-term contract of 3 years or more, the probationary period shall not exceed 6 months.
- **Worked Example**: Signing a **35-month** contract permits a maximum probation of **2 months**; extending the term by 1 month to **36 months** instantaneously triples the maximum probationary period to **6 months** (3×). In practice, this step threshold widely incentivizes employers to issue uniform "3-year contracts" even for positions intended to last 1–2 years solely to maximize the 6-month probation cap.
- **Lean 4 Proof**: [`probation_cliff_at_36_months`](../../CnLaw/Semantics/LaborContract.lean).

> 💡 **Historical Side Note: A Real-World Instance of an Administrative Regulation Patching a Statutory Defect**  
> The statutory text of Article 20 of the *Labor Contract Law* originally provided that probationary wages "shall not be lower than the lowest wage grade for the same position in the employer or 80 percent of the wage stipulated in the employment contract," leaving a Chinese syntactic ambiguity as to whether "80 percent" also modified the first clause ("the lowest wage grade for the same position"). The State Council subsequently closed this gap in Article 15 of the *Implementing Regulation*, specifying "not lower than 80% of the lowest wage grade for the same position in the employer or not lower than 80% of the wage stipulated in the employment contract." Systematically tracking this pattern—where **implementing regulations patch ambiguities in primary statutes**—is a central focus of this repository.

---

### Topic 2: The *Individual Income Tax Law* and the Annual One-Time Bonus Preferential Policy

#### 5. [Legislative Technical Defect] The "Six Cliffs" of Separate Annual Bonus Taxation: Pay 1 RMB More, Lose Up to 88,000 RMB After Tax
- **Regulatory Basis**: Circular Cai Shui [2018] No. 164 and the *Announcement of the Ministry of Finance and the State Taxation Administration on Continuing the Implementation of the Individual Income Tax Policy for Annual One-Time Bonuses* (MOF/STA Announcement [2023] No. 30, extended through **December 31, 2027**). Provided each taxpayer uses the method at most once per tax year, the annual one-time bonus is **divided by 12** and matched against the *Monthly-Converted Comprehensive Income Tax Rate Table* to determine the applicable tax rate and monthly quick deduction, using the formula `Tax Payable = Annual One-Time Bonus Income × Applicable Tax Rate - Quick Deduction (1 month)`.
- **Mathematical Root Cause**: Originally introduced in 2005 to prevent annual bonuses from enjoying a second full cycle of low annual comprehensive-income brackets, the shortcut rule—looking up the rate via the 1/12 monthly quotient while deducting only **1 month's** (rather than 12 months') quick deduction—mathematically destroys the quick deduction's role in smoothing bracket transitions. At every threshold, it effectively applies the higher marginal tax rate retroactively to the entire prior bonus amount.
- **All 6 Thresholds Verified (all exact values verified by Lean 4's kernel via `decide`)**:

| Bonus Threshold Crossing | After-Tax Net Before Threshold | After-Tax Net After Threshold (+1 RMB) | **Net Loss from +1 RMB Bonus** | Lean 4 Theorem |
|---|---:|---:|---:|---|
| 36,000 → 36,001 RMB | 34,920.00 RMB | 32,610.90 RMB | **-2,309.10 RMB** | [`bonus_cliff_36k`](../../CnLaw/Semantics/IncomeTax.lean) |
| 144,000 → 144,001 RMB | 129,810.00 RMB | 116,610.80 RMB | **-13,199.20 RMB** | [`bonus_cliff_144k`](../../CnLaw/Semantics/IncomeTax.lean) |
| 300,000 → 300,001 RMB | 241,410.00 RMB | 227,660.75 RMB | **-13,749.25 RMB** | [`bonus_cliff_300k`](../../CnLaw/Semantics/IncomeTax.lean) |
| 420,000 → 420,001 RMB | 317,660.00 RMB | 298,410.70 RMB | **-19,249.30 RMB** | [`bonus_cliff_420k`](../../CnLaw/Semantics/IncomeTax.lean) |
| 660,000 → 660,001 RMB | 466,410.00 RMB | 436,160.65 RMB | **-30,249.35 RMB** | [`bonus_cliff_660k`](../../CnLaw/Semantics/IncomeTax.lean) |
| 960,000 → 960,001 RMB | 631,160.00 RMB | 543,160.55 RMB | **-87,999.45 RMB** | [`bonus_cliff_960k`](../../CnLaw/Semantics/IncomeTax.lean) |

- **Comparative Proof**: We simultaneously proved in Lean 4 that the **7-bracket progressive schedule for comprehensive income** in the *Individual Income Tax Law* itself is completely free of cliffs for every fen-level and yuan-level increase in income ([`comprehensive_quick_eq_bracket_sum`](../../CnLaw/Semantics/IncomeTax.lean) and [`comprehensive_net_strictly_monotone_yuan`](../../CnLaw/Semantics/IncomeTax.lean)), cleanly isolating the sound statutory progressive table from the missing 11-month quick-deduction offset in the bonus shortcut formula.

#### 6. [Tax-Administration Implementing & Filing Guidance Gap] The "Negative Tax-Base Trap" for Lower-Wage Earners (Project Descriptive Term)
- **Statutory & Regulatory Basis**: Article 6, Paragraph 1, Item (1) of the *Individual Income Tax Law* (annual basic standard deduction of 60,000 RMB + special deductions + special additional deductions) and Article 2 of MOF/STA Announcement [2023] No. 30 (permitting taxpayers to elect consolidation into comprehensive income).
- **Worked Example** (assuming 0 RMB in special deductions such as mandatory social insurance and housing provident fund, and 1 child qualifying for the 2,000 RMB/month = 24,000 RMB/year child education deduction as raised under State Council Circular Guo Fa [2023] No. 13): Suppose a taxpayer earns **50,000 RMB** in annual wages, has **84,000 RMB** in total annual deductions (leaving 34,000 RMB of unused tax-free allowance), and receives a **30,000 RMB** annual bonus:
  - Blindly electing "separate taxation" wastes the 34,000 RMB unused deduction allowance and produces tax payable of `30,000 × 3% = 900.00 RMB`;
  - Electing "combined taxation" yields `(50,000 + 30,000) - 84,000 ≤ 0`, resulting in **0.00 RMB** in tax payable!
- **Lean 4 Proofs**: [`separate_tax_negative_base_trap`](../../CnLaw/Semantics/IncomeTax.lean), the universal dominance theorem [`combined_zero_when_total_le_deduction`](../../CnLaw/Semantics/IncomeTax.lean), and the automatic election theorem [`optimalBonusChoice_spec`](../../CnLaw/Semantics/IncomeTax.lean).

---

### Topic 3: Book VI (Succession) of the *Civil Code* and Supreme People's Court *Interpretation (I)*

#### 7. [Legislative Technical Defect] Article 1121(2) Simultaneous Death Presumption Omits the "Neither Has Other Heirs" Case, Creating a Logical Deadlock
- **Statutory Text** (*Civil Code*, Article 1121, Paragraph 2):
  > "Where multiple persons having mutual rights of succession die in the same incident and the time of death is difficult to determine, the person who has no other heirs is presumed to have died first. Where they all have other heirs and are of different generations, the elder generation is presumed to have died first; where they are of the same generation, they are presumed to have died simultaneously and no succession occurs between them."
- **Where the Defect Lies**: The first sentence states only "the person who has no other heirs is presumed to have died first," while the second sentence jumps directly to "**Where they all have other heirs**..."—leaving out the case where **neither party has any other heirs**! If a couple with no other surviving heirs perish in the same accident, the second sentence does not cover them; meanwhile, mechanically applying the first sentence entails a **logical deadlock in which "A is presumed to have died before B" and "B is presumed to have died before A" hold simultaneously**.
- **Lean 4 Proof**: [`art1121_both_no_other_heirs_contradiction`](../../CnLaw/Semantics/Succession.lean).

#### 8. [Interpretive Gap Awaiting Judicial Clarification] Article 1121(2) Ordering Gap from Non-Transitivity of Succession Relations Among Three or More Decedents
- **Where the Gap Lies**: When **three or more persons** die in the same incident (for instance, husband `H`, wife `W`, and mother-in-law `M` die together in a car crash), the relation "having mutual rights of succession" is mathematically non-transitive: `H` and `W` are mutual first-order heirs, and `W` and `M` are mutual first-order heirs, yet `H` and `M` have no direct statutory mutual succession relationship (note: Article 1129 requires prior widowhood plus fulfillment of primary support obligations, granting `H` only a unilateral right to inherit from `M` rather than establishing mutual statutory succession between them). Neither the statute nor the judicial interpretation currently specifies how to guarantee global consistency across multiple local pairwise death-order presumptions.
- **Lean 4 Proof**: [`art1121_kinship_not_transitive`](../../CnLaw/Semantics/Succession.lean).

#### 9. [Legislative Technical Defect] Article 1142(3) Deadlock When Multiple Conflicting Same-Day Wills Lack a Unique Latest Will
- **Statutory Text**: Article 1142, Paragraph 3 of the *Civil Code* stipulates that "**where several wills have been made and their contents conflict, the last will shall prevail**" (formally abolishing the supreme priority formerly given to notarized wills under the repealed *Succession Law*). Yet Articles 1134 through 1137 require holographic, substitute-written, printed, and audio-visual recorded wills to specify only the "**year, month, and day**," without requiring hour, minute, or second precision.
- **Consequence**: If a testator executes two formally valid, mutually conflicting wills on the **same day** (for instance, while critically ill) and no chronological proof such as eyewitness testimony or audio-visual metadata exists, total-order comparison yields no unique "last will," deadlocking adjudication.
- **Lean 4 Proof**: [`art1142_same_day_wills_no_unique_latest`](../../CnLaw/Semantics/Succession.lean).

#### 10. [Institutional Asymmetric Design] Practical Risk of Opposite Silence Presumptions Under Article 1124(1) vs. Article 1124(2)
- **Statutory Text**: Article 1124, Paragraph 1 provides that an heir who makes no written declaration of renunciation before estate settlement "**is deemed to accept the succession**"; Paragraph 2 provides that a legatee who makes no declaration within 60 days after learning of the legacy "**is deemed to renounce the legacy**."
- **Practical Warning**: Although this reflects an intentional legislative differentiation in rights-protection defaults, the exact same conduct—"silence"—upon expiration of each statutory window triggers diametrically opposite legal effects ([`art1124_silence_asymmetry`](../../CnLaw/Semantics/Succession.lean)). Lay legatees without legal training (for example, caregivers, unmarried partners, or friends **outside the statutory heir classes**) can easily assume that "saying nothing means default acceptance" and let the 60-day peremptory period lapse (which under Article 199 of the *Civil Code* is generally not subject to suspension, interruption, or extension), forfeiting the entire legacy.

#### 11. [Institutional Asymmetric Design] Structural Depth Asymmetry Between Lineal and Collateral Subrogation Under Article 1128
- **Statutory Text**: Article 1128, Paragraph 1 provides that when a child predeceases the decedent, "**lineal blood descendants**" inherit by subrogation (supporting unbounded recursion across grandchildren, great-grandchildren, and further generations ≥ 2); Paragraph 2 provides that when a sibling predeceases the decedent, only "**the sibling's children**" inherit by subrogation (strictly truncated at generation 1, excluding grandnieces and grandnephews).
- **Lean 4 Proof**: [`art1128_subrogation_depth_asymmetry`](../../CnLaw/Semantics/Succession.lean).

> ✅ **Core Positive Theorem Also Proved (Article 1130(1) Equal-Division Baseline)**: Where statutory logic is internally sound, we proved via [`statutory_shares_conserved`](../../CnLaw/Semantics/Succession.lean) and [`subrogation_branch_sum_eq_share`](../../CnLaw/Semantics/Succession.lean) that for **any depth and any number of family members** (under the general equal-division baseline of Article 1130(1) of the *Civil Code*, covering the spouse, unbounded lineal subrogation trees of children, parents, widowed daughters-in-law/sons-in-law fulfilling primary support duties under Article 1129, reserved shares for conceived fetuses under Article 1155, and escheat to the state or collective under Article 1160; excluding discretionary unequal division under Article 1130(2)–(5) or case-specific adjustments under Articles 1131 and 1141), the sum of all statutory distributive shares **identically equals `1/1`**, and the shares received by subrogating descendants in each predeceased child's branch identically sum to that branch's entitlement—never over-distributing or omitting any share.

---

<!-- phase:v0.2 -->

## III. Stage II (v0.2) Incremental Corpus Structural Audit

The table lists statutes, departmental rules and judicial interpretations added since the Phase I pilot, with the structural checks for each corpus. [Corpus audit](../../reports/skeleton_audit.json) · [Lean skeleton proofs](../../CnLaw/Generated/SkeletonProofs.lean)

| Statute / Regulation / Judicial Interpretation | Legal Tier | Articles | Paragraphs | Items | Open-Textured Articles | Bracket / Numbering Errors |
|---|---|---:|---:|---:|---:|---:|
| *Enterprise Bankruptcy Law of the People's Republic of China* (2006) | National Law | 136 | 231 | 105 | 51 (37.5%) | 0 |
| Labor & Public-Institution Judicial Interpretations (6 instruments, incl. 1 unnumbered reply) | Judicial Interpretation | 96 (+1 reply) | 142 | 88 | 27 (+1 node) | 0 |
| *Civil Code* & Related Civil Judicial Interpretations (26 instruments) | Judicial Interpretation | 753 | 1,194 | 315 | 249 (33.1%) | 0 |
| *Company Law of the People's Republic of China* (2023 Revision) | National Law | 266 | 490 | 170 | 103 (38.7%) | 0 |
| *Criminal Law of the People's Republic of China*, Part I (2023 Amended Text) | National Law | 103 | 169 | 52 | 33 (32.0%) | 0 |
| *Civil Code*, Book III (Contracts) | National Law | 526 | 727 | 101 | 232 (44.1%) | 0 |
| *Civil Code*, Book II (Real Rights) | National Law | 258 | 333 | 97 | 81 (31.4%) | 0 |
| *Administrative Measures for Beneficial Ownership Information* (2024) | Departmental rule | 17 | 28 | 15 | 4 (23.5%) | 0 |
| *SPC Bankruptcy Interpretation II* (2020 revision) | Judicial interpretation | 48 | 81 | 25 | 13 (27.1%) | 0 |
| *SPC Provisions on Pending Bankruptcy Cases* (2007) | Judicial interpretation | 16 | 20 | 4 | 2 (12.5%) | 0 |
| *Legislation Law* (2023 amendment) | National Law | 120 | 210 | 39 | 54 (45.0%) | 0 |
| *Civil Code*, Book I (General Provisions) | National Law | 204 | 299 | 78 | 67 (32.8%) | 0 |
| *Civil Code*, Book IV (Personality Rights) | National Law | 51 | 73 | 30 | 22 (43.1%) | 0 |
| *Civil Code*, Book V (Marriage and Family) | National Law | 79 | 127 | 36 | 30 (38.0%) | 0 |
| *Civil Code*, Book VII (Tort Liability) | National Law | 95 | 120 | 11 | 36 (37.9%) | 0 |
| *Civil Code*, Supplementary Provisions | National Law | 2 | 2 | 0 | 0 (0.0%) | 0 |
| *Insurance Law*, 2015 edition (Article 56 excerpt) | National Law | 1 | 4 | 0 | 1 (100.0%) | 0 |
| **v0.2 Increment Subtotal (47 texts)** | — | **2,771 (+1 reply)** | **4,250** | **1,166** | **1,005 (+1 node)** | **0** |
| **Repository Cumulative Total (53 texts)** | — | **3,055 (+1 reply)** | **4,660** | **1,365** | **1,090 (+1 node)** | **0** |

- **Cross-reference integrity**: `all_resolved_refs_sound` verifies 915 live in-corpus references. One historical reference is located by `all_historical_refs_sound`. Loading the Contracts Book resolved 94 previously external references, and the Book itself contains 65 live in-corpus references. Loading the Real Rights Book resolved 41 previously external references and added 19 from that Book. The beneficial ownership measures add four distinct internal reference links. The Legislation Law contributes 16 in-corpus references. Another 1 references point to provisions outside the corpus.
- **Words flagged for review.** Across the v0.2 increments, **1,005 numbered articles** and one unnumbered reply node contain flagged terms such as “may,” “promptly” or “fair.” Their effect depends on who may act and what the provision authorizes. For example, “may” in Insurance Law Article 56(3) gives the policyholder the right to request a proportional refund of premiums on the excess cover. [Insurance Law Article 56](../../corpus/insurance_law_2015_article_56.md)

---

## IV. Stage II (v0.2) New Topics & Supplemental Findings (11 New Findings)

> **Version Note**: Topic 4 covers the text currently in force in the National Laws and Regulations Database: the *Enterprise Bankruptcy Law of the People's Republic of China*, adopted on 27 August 2006 and effective from 1 June 2007. A revision draft is under deliberation by the NPC Standing Committee (second reading and public consultation in August 2026). This topic **does not formalize or assess the draft**; whether the draft already addresses the issues below must be judged against the officially promulgated text. Once a revision is adopted, the corpus can be replaced and every proof re-run through the same pipeline. Topic 5 follows up on the Phase-1 note to formalize the probationary wage floor divergence between Article 20 of the *Labor Contract Law* and Article 15 of its *Implementing Regulation*. Topic 6 examines the 2023 revised *Company Law of the PRC* (effective 1 July 2024, 266 articles) alongside the enacted 2020 SPC *Security System Interpretation*, without formalizing or assessing the SPC's September 2025 draft Company Law judicial interpretation. Topic 7 examines Part I (General Provisions) of the *Criminal Law of the PRC* as amended by Amendment XII (adopted 29 December 2023, effective 1 March 2024; 103 official article numbers including inserted Articles 17-1 and 37-1), focusing on positive verification of single-judgment ordinary fixed-term combined sentencing intervals under Article 69(1).

Beyond the 11 Phase-1 findings, Stage II adds **11** machine-verified entries to [`results/faults.json`](../../results/faults.json) (**22** in total): **3 legislative technical defects**, **6 interpretive gaps awaiting clarification**, and **2 institutional step / design asymmetries** (plus six uncataloged items noted below: the *Company Law* Articles 115 and 159 scheduling observation, Topic 7’s verification of *Criminal Law* Article 69(1), and Topic 8’s verification of purchase-money priority under Article 57 of the SPC Security Interpretation, the Contracts Book checks on earnest money and ordinary payment allocation, and the Real Rights Book owner-voting thresholds).

### Legal review of registered findings

Of the 22 registered findings, 19 retain their classifications. Phase 1 classified notice pay, same-day wills and the simultaneous-death model as legislative technical defects. All three identifiers are retained and their classifications are under review. [Phase 1 archived report](../../site/en/research/phase-1.html#findings) · [Community review #27](https://github.com/lean-cn-law/lean-cn-law/issues/27) · [Current classification counts](../../results/summary.json)

- **Notice pay and severance (`bd47a752954c`, classification under review).** Under Article 40 of the Labor Contract Law, an employer may, in the prescribed circumstances, pay an additional month's wages in lieu of thirty days’ written notice. Article 20 of the Implementing Regulation uses the preceding month's wage standard. Article 47(3) uses a twelve-month average for severance. The Lean example shows that the two bases can differ when the last month is below the earlier average. The payments serve different purposes. Assessing whether the difference causes a problem requiring amendment calls for evidence about the grounds for termination, wage components and judicial reasoning. [Labor Contract Law](../../corpus/labor_contract_law.md) · [Implementing Regulation](../../corpus/labor_contract_law_impl.md)
- **Conflicting same-day wills (`7947be8b21d0`, classification under review).** Civil Code Article 1142(3) gives effect to the last will. The Lean example has two wills with the same calendar date and different beneficiaries. Comparing the year, month and day alone identifies neither as later. Witnesses or recording evidence can still establish execution order. The outstanding question concerns the burden of proof and the disposition when all available evidence still leaves the order unresolved. Intestate succession for the conflicting provisions was one proposed rule tested by the project. [Civil Code Articles 1134–1137 and 1142](../../corpus/civil_code_succession.md)
- **Simultaneous-death presumption (`a74b04053355`, classification under review).** The earlier model ignored the other person in the pair and could presume both died first. The revised paired model makes no determination when neither has other heirs. The report below gives the assumptions, model correction and remaining legal question. [Issue #19](https://github.com/lean-cn-law/lean-cn-law/issues/19)
- **Annual one-off bonus (`1f03e093e401`).** The six drops in after-tax bonus apply when a resident elects separate taxation under MOF/STA Announcement No. 30 of 2023, a tax policy instrument effective through 31 December 2027. The theorem checks that policy formula. A taxpayer may instead include the bonus in annual comprehensive income. [MOF/STA announcement](https://shanghai.chinatax.gov.cn/zcfw/zcfgk/grsds/202308/t468460.html)

### Topic 4: Distribution Priority and Voting Thresholds Under the *Enterprise Bankruptcy Law*

**Which executive wage claims does the interpretation address?** Suppose an executive used their position to draw wages while employee wages were generally in arrears, then returned RMB 15,000. If the employee-average wage reference for the period is RMB 10,000, that portion is treated as wage arrears and the remaining RMB 5,000 may be paid as an ordinary bankruptcy claim. Actual recovery depends on distribution. Returned performance bonuses and other abnormal income may instead qualify as ordinary claims in full. This example covers the specified return, and leaves below-reference wages for separate legal review. For cases accepted before 1 June 2007 and still pending when the Act took effect, transitional Article 15 requires executive wage claims to be adjusted under Article 113(3). [Interpretation II, Article 24](../../corpus/bankruptcy_interp2.md) · [Transitional Article 15](../../corpus/bankruptcy_pending_cases.md)

**Which date anchors avoidance?** The Act ordinarily looks back from acceptance of the bankruptcy application. For a transfer from administrative liquidation, Article 10 uses the regulator’s revocation decision. For court-ordered liquidation it uses the court’s acceptance of the compulsory liquidation application. The model tests acts preceding each reference date using its confirmed one-year or six-month calendar window. The other statutory requirements for avoidance still need to be established. [Interpretation II, Article 10](../../corpus/bankruptcy_interp2.md) · [Joint model](../../CnLaw/Semantics/Bankruptcy.lean)


> ✅ **First, what works (Article 113 distribution priority, excluding the transitional rule in Article 132)**: We encoded the ranking "bankruptcy expenses → common-benefit debts → employee claims → social insurance and taxes → ordinary bankruptcy claims" as a computable function and proved, for **any** estate value and **any** claim structure: total distributions always equal the lesser of the estate and total claims, with nothing over-distributed or withheld ([`liquidate_conserved`](../../CnLaw/Semantics/Bankruptcy.lean)); no rank is ever overpaid ([`liquidate_no_overpayment`](../../CnLaw/Semantics/Bankruptcy.lean)); and once ordinary claims receive a single fen, every senior rank has been paid in full, so no priority inversion can occur ([`liquidate_ordinary_paid_implies_senior_full`](../../CnLaw/Semantics/Bankruptcy.lean)). For Article 113(2) ("Where the bankruptcy estate is insufficient to satisfy the claims of the same rank, it shall be distributed pro rata."), we proved that per-creditor amounts rounded down to the fen never sum to more than the distributable pool ([`proRata_total_le_pool`](../../CnLaw/Semantics/Bankruptcy.lean)). For Articles 109 and 110, we proved that a secured claim splits exactly into the priority recovery plus the deficiency that becomes an ordinary claim ([`secured_claim_split_conserved`](../../CnLaw/Semantics/Bankruptcy.lean)).

#### 12. [Interpretive Gap Awaiting Judicial Clarification] Article 64(1): Secured Creditors Vote, Yet the Amount Threshold Is Measured Only Against Unsecured Claims
- **Statutory Text** (*Enterprise Bankruptcy Law*, Article 64, Paragraph 1):
  > "A resolution of the creditors' meeting shall be adopted by more than half of the creditors with voting rights present at the meeting, and the claims they represent shall account for one half or more of the total amount of claims not secured by property, unless otherwise provided in this Law."
- **Related Provision** (Article 59, Paragraph 3):
  > "A creditor holding a security interest in specific property of the debtor who has not waived the right to priority repayment has no voting right on the matters specified in Items 7 and 10 of Paragraph 1 of Article 61 of this Law."
- **Where the Gap Lies**: Under Article 59(3), secured creditors lack voting rights only on "adopting a settlement agreement" and "adopting the distribution plan for the bankruptcy estate." On every other matter (for example the property management plan, the realization plan, or whether to continue the debtor's business) they vote and are counted in the headcount under Article 64(1). The amount threshold, however, takes "**the total amount of claims not secured by property**" as its denominator without saying whether the numerator, "the claims they represent," includes the claims of secured creditors. Both readings have textual support, and they can yield opposite results.
- **Worked Example**: A bankrupt enterprise has 3 secured creditors (5 million RMB each) and 2 unsecured creditors (6 million and 4 million RMB). All five attend and vote on a property realization plan: the 3 secured creditors vote in favour and the 2 unsecured creditors vote against.
  - Headcount: 3 of 5, more than half;
  - **Literal reading** (numerator counts everyone voting in favour): 15 million RMB in favour against 10 million RMB of total unsecured claims is **150%**, so the resolution **passes**, with no unsecured creditor in favour and a "proportion" above 100%;
  - **Narrow reading** (numerator counts unsecured claims only): unsecured claims in favour are 0, so the resolution **fails**.
- **Lean 4 Proofs**: [`art64_secured_voter_amount_divergence`](../../CnLaw/Semantics/Bankruptcy.lean); we also proved that under the narrow reading the ratio never exceeds 100% ([`art64_unsecured_only_ratio_le_one`](../../CnLaw/Semantics/Bankruptcy.lean)).

#### 13. [Interpretive Gap Awaiting Judicial Clarification] Article 43: Order Dependence Between "Paid as They Fall Due" and "Bankruptcy Expenses First"
- **Statutory Text** (*Enterprise Bankruptcy Law*, Article 43, Paragraphs 1 and 2):
  > "Bankruptcy expenses and common-benefit debts shall be paid out of the debtor's property as they fall due."
  > "Where the debtor's property is insufficient to pay all bankruptcy expenses and common-benefit debts, bankruptcy expenses shall be paid first."
- **Where the Gap Lies**: Paragraph 1 has both categories paid as they fall due; Paragraph 2 ranks bankruptcy expenses first when property is insufficient. Each is clear alone, but together they leave a gap: if a common-benefit debt falls due first and has already been paid, and the remaining property later proves insufficient for bankruptcy expenses, must the amount already paid be recovered? The text does not say, so the outcome depends on which debt falls due first.
- **Worked Example**: The debtor's property is 1,000,000 RMB. A common-benefit debt of 600,000 RMB arises and is paid first (for example the price under a contract the administrator chose to continue); bankruptcy expenses of 800,000 RMB are determined afterwards.
  - Paid as they fall due under Paragraph 1: the common-benefit debt receives 600,000 RMB, leaving only **400,000 RMB** for bankruptcy expenses;
  - Static priority under Paragraph 2: bankruptcy expenses receive **800,000 RMB** and the common-benefit debt 200,000 RMB;
  - If the two debts fall due in the opposite order, paying as they fall due matches the static priority.
- **Lean 4 Proof**: [`art43_pay_as_you_go_path_dependence`](../../CnLaw/Semantics/Bankruptcy.lean).

#### 14. [Legislative Technical Defect] Article 113(3): Executive Wages "Calculated at the Average Wage" Literally Raise the Claims of Below-Average Earners
- **Statutory Text** (*Enterprise Bankruptcy Law*, Article 113, Paragraph 3):
  > "The wages of the directors, supervisors, and senior managers of the bankrupt enterprise shall be calculated at the average wage of the employees of that enterprise."
- **Where the Defect Lies**: The paragraph says "calculated at" without the condition "where higher than the average wage." Read literally, every such person's unpaid wages are converted to the average wage, so those who earn less than the average (typically an employee supervisor drawn from the shop floor) are raised to it.
- **Worked Example**: An employee supervisor earns 4,000 RMB per month; the enterprise's average monthly wage is 6,000 RMB; 6 months of wages are unpaid.
  - Actual arrears: 6 × 4,000 = **24,000 RMB**;
  - Wage claim on the literal reading: 6 × 6,000 = **36,000 RMB**; the extra 12,000 RMB would crowd out creditors of the same and lower ranks.
- **Scope of the judicial interpretation.** Article 24(3) of Bankruptcy Interpretation II addresses a claim arising from return of wages received while employee wages were generally in arrears under Article 24(1)(2). The average-wage portion is paid as wage arrears, and the excess may be paid as an ordinary claim. Article 15 of the separate transitional provisions directs adjustment of executive wage claims in bankruptcy cases pending when the 2006 Act took effect. For other arrears, any conclusion about priority requires its own authority. [Bankruptcy Interpretation II](https://www.court.gov.cn/fabu/xiangqing/5681.html) · [Transitional provisions](https://zmdzy.hncourt.gov.cn/upload/file/20250710/20250710152928_18122.pdf)
- **Lean 4 Proofs**: [`art113_exec_wage_literal_exceeds_actual_debt`](../../CnLaw/Semantics/Bankruptcy.lean) (a universal theorem holding for any **positive** number of unpaid months and **any** monthly wage below the average) and [`art113_exec_wage_concrete_supervisor`](../../CnLaw/Semantics/Bankruptcy.lean).

#### 15. [Institutional Step Design] Articles 31 and 32: Avoidance Look-Back Periods Run Backward from Acceptance, So Later Acceptance Means Fewer Avoidable Acts
- **Statutory Text** (*Enterprise Bankruptcy Law*, Articles 31 and 32):
  > "The administrator has the right to request the people's court to revoke the following acts involving the debtor's property performed within one year before the people's court accepts the bankruptcy petition: ..."
  > "Where, within six months before the people's court accepts the bankruptcy petition, the debtor, being in the circumstances specified in Paragraph 1 of Article 2 of this Law, still makes repayment to individual creditors, the administrator has the right to request the people's court to revoke it, except where the individual repayment benefits the debtor's property."
- **Doctrinal Classification**: The fixed one-year and six-month periods are steps deliberately chosen by the legislature and are not defects in themselves. What deserves notice is the **anchor**: both periods run backward from the date the people's court **accepts** the bankruptcy petition, not from the date the petition is **filed**.
- **Worked Example** (Article 31, one year taken as 365 days): The debtor transfers property gratuitously on day 0; a creditor files a bankruptcy petition on day 350.
  - The court accepts on day 360: the act is 360 days before acceptance and is **avoidable**;
  - The court accepts on day 370: the act is 370 days before acceptance and is **not avoidable under Article 31**.
  With the act and the filing date fixed, a 10-day difference in the acceptance ruling reverses the outcome. A debtor's objections or requests for supplementary materials during review therefore tend to move near-expiry acts out of reach.
- **Current practice**. In an ordinary petition the look-back period runs from the date the court accepts the bankruptcy petition. Under Article 10 of the Supreme People’s Court’s Provisions (II), a case transferred from administrative liquidation uses the date of the regulator’s revocation decision. A case transferred from compulsory liquidation uses the date the court accepted the compulsory-liquidation application. [Text in the corpus](../../corpus/bankruptcy_interp2.md) · [Proof of the three starting dates](../../CnLaw/Semantics/Bankruptcy.lean)
- **Lean 4 Proofs**: [`avoidance_lost_by_acceptance_delay`](../../CnLaw/Semantics/Bankruptcy.lean) (a universal theorem: for any look-back length and any act still inside the period on the filing date, there is an acceptance date that puts it outside) and [`art31_window_concrete_acceptance_delay`](../../CnLaw/Semantics/Bankruptcy.lean).

> 💡 **Note: The Implicit Attendance Threshold in Article 84(2)**  
> Article 84(2) provides: "Where more than half of the creditors of the same voting group present at the meeting agree to the draft reorganization plan, and the claims they represent account for two thirds or more of the total claims of that group, the group shall be deemed to have adopted the draft reorganization plan." Headcount is measured against those "present," while the amount is measured against "the total claims of that group." We proved that whenever the claims represented by attending creditors fall below two thirds of the group's total claims, the group cannot adopt the plan even if every attendee votes in favour ([`art84_fails_when_attendance_below_two_thirds`](../../CnLaw/Semantics/Bankruptcy.lean)). This is a structural feature of the text and is not listed as a defect, but conveners and creditors should know that absence counts as opposition on the amount prong.

#### What if employees accept the plan but tax claims fall one fen short? (Article 87(2)(2))

In court review of a proposed cramdown, the employee and tax groups are assessed separately. Suppose each has one creditor owed 100 fen. The employee group accepts 99 fen and the tax group does not adopt the plan. A cash offer of 100 fen for the tax claim satisfies item (2). An offer of 99 fen falls short. The same rule applies with the groups reversed.

Individual allocations matter too. Suppose two employees in a group that has not adopted the plan are owed 100 fen each. Offering them 101 and 99 fen gives the group 200 fen in total, yet the second employee is one fen short. The model checks this item for nominal cash payments. The court must also examine the other statutory conditions. Article 82(1)(2) includes basic pension and basic medical insurance contributions payable into employees’ individual accounts. Article 83 separately prohibits reducing or waiving other outstanding social insurance contributions and excludes their creditors from voting on those amounts. [Official statute](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_d60b9e67b65240e4a739143cca5b57a6.html) · [Lean proofs](../../CnLaw/Semantics/Bankruptcy.lean)

#### Can Ordinary Creditors Accept One Fen Less Than Liquidation Would Pay? (Article 87(2)(3))

- **Statutory Text** (*Enterprise Bankruptcy Law*, Article 87(2)(3)):
  > "(3) Under the draft reorganization plan, the repayment ratio obtained by ordinary claims is not lower than the repayment ratio they could obtain under bankruptcy liquidation procedures at the time the draft reorganization plan is submitted for approval, or that voting group has already adopted the draft reorganization plan;"

Article 87(2)(3) of the *Enterprise Bankruptcy Law* uses the liquidation recovery available when the draft plan is submitted for approval. Suppose one ordinary voting group holds RMB 10 million in claims (excluding secured creditors who have not waived priority rights and any zero-claim entries), all payable in cash at a uniform rate. If the group would receive RMB 1.2 million under the Article 113 ranking, its liquidation recovery rate is 12%.

| Ordinary group vote under Article 84 | Total cash offered to the group | Article 87(2)(3) |
|---|---:|---|
| Did not adopt | RMB 1,200,000.00 | Satisfied at the liquidation rate |
| Did not adopt | RMB 1,199,999.99 | Falls short by one fen |
| Adopted (when another group dissents and Article 87 cramdown applies) | RMB 1,199,999.99 | Satisfied by the group vote |

Both rates use the same total claims as their denominator. Comparing the cash amounts in fen preserves the difference that a rounded percentage would hide; if liquidation yields zero fen to ordinary creditors, any non-negative plan payout (including zero) literally satisfies `0% ≥ 0%`. Where all voting groups adopt the draft plan, Article 86 applies directly without entering Article 87 review; even when Item (3) is satisfied, the court must still examine the remaining conditions under Article 87(2), including equal treatment within the group, distribution priority, and feasibility of the business plan. [Statutory text](../../corpus/enterprise_bankruptcy_law.md) · [Lean proofs](../../CnLaw/Semantics/Bankruptcy.lean)

#### Secured claims and priority under Article 87(2)(1) and (5)

When the secured group has not adopted the plan, each secured claim must be paid in full from its specific collateral. On a RMB 10,000 claim, RMB 9,999.99 falls one fen short. An extra fen on another asset cannot make up the difference. The reviewer supplies the findings on fair compensation for delay and substantial impairment of the security right. When the group adopts the plan under Article 84(2), item (1) supplies a separate route. A creditor with multiple claims counts once.

Item (5) also requires fair treatment within a voting group, entered as an external finding. The model checks the order **between** ranks: if all employee claims are paid and an ordinary creditor receives one fen, leaving even one fen of bankruptcy expenses unpaid fails the test. It proves that the project's Article 43/113 liquidation meets this priority condition. The employee and tax groups use the existing item (2) model. Valuation, same-rank pro rata distribution and items (4) and (6) require separate examination. [Provisions](../../corpus/enterprise_bankruptcy_law.md) · [Proofs](../../CnLaw/Semantics/Bankruptcy.lean)

---

### Topic 5: Supplement to the *Labor Contract Law*

#### 16. [Interpretive Gap] Article 20 vs. *Implementing Regulation* Article 15: Modifier-Scope Divergence and "Or" Ambiguity
- **Statutory Text**:
  - *Labor Contract Law*, Article 20: "An employee's wage during the probationary period shall not be lower than the lowest wage grade for the same position in the employer or 80 percent of the wage stipulated in the employment contract, and shall not be lower than the minimum wage standard where the employer is located."
  - *Implementing Regulation*, Article 15: "An employee's wage during the probationary period shall not be lower than 80% of the lowest wage grade for the same position in the employer or not lower than 80% of the wage stipulated in the employment contract, and shall not be lower than the minimum wage standard where the employer is located."
- **Where the Gap Lies**: Following up on the Phase-1 note on Article 20, two layered ambiguities persist. First, Article 20 admits both a wide-scope literal reading ("80 percent" modifying both clauses) and a narrow-scope literal reading ("80 percent" modifying only the stipulated contract wage); Article 15 of the *Implementing Regulation* resolves the scope ambiguity in favor of the wide-scope dual-80% rule, which strictly lowers the floor relative to Article 20's **narrow-scope literal reading** whenever the same-position benchmark governs. Second, "not lower than A or B" in both provisions still fails to specify whether the floor takes the **lower** (`min`) or the **higher** (`max`) of the two benchmarks.
- **Worked Example** (contractual post-probation wage **15,000 RMB/month**, lowest same-position wage **10,000 RMB/month**, local minimum wage **2,500 RMB/month**):
  - **Lower-tier `min` reading** (`implArt15Min`): `min(8,000, 12,000) =` **8,000 RMB/month**;
  - **Article 20 narrow-scope `min` reading** (`statuteArt20Min`): `min(10,000, 12,000) =` **10,000 RMB/month**;
  - **Higher-floor `max` reading** (`implArt15Max` / `statuteArt20Max`): `max(8,000, 12,000) = max(10,000, 12,000) =` **12,000 RMB/month**.
  - **Result**: Under identical contract facts, the statutory probationary wage floor splits across **8,000, 10,000, and 12,000 RMB/month**—a **4,000 RMB/month (50% in this example)** spread.
- **Lean 4 Proofs**: [`probation_wage_no_same_post`](../../CnLaw/Semantics/LaborContract.lean), [`probation_wage_impl_le_statute`](../../CnLaw/Semantics/LaborContract.lean), [`probation_wage_hierarchy_downgrade`](../../CnLaw/Semantics/LaborContract.lean), [`probation_wage_hierarchy_downgrade_max`](../../CnLaw/Semantics/LaborContract.lean), [`probation_wage_or_ambiguity_impl`](../../CnLaw/Semantics/LaborContract.lean), [`probation_wage_or_ambiguity_statute`](../../CnLaw/Semantics/LaborContract.lean), and [`probation_wage_or_ambiguity_concrete`](../../CnLaw/Semantics/LaborContract.lean).

#### When can a single fixed-term contract meet the two-contract condition?

Suppose an employee signs one fixed-term contract and the parties later agree to extend it. An expired extension totaling 11 months cannot establish the two-contract condition on this ground alone. An extension totaling exactly one year meets the condition once the extended term expires. An agreed year that has yet to expire does not qualify. A separate ground covers an agreed automatic extension on expiry of the original term. The extended term must expire, but no one-year minimum applies to that ground. Article 8 addresses automatic extensions by operation of law. [SPC Labor Dispute Interpretation (II), Arts. 8 and 10](https://www.court.gov.cn/fabu/xiangqing/472691.html)

Once the count is established, the employee's proposal or agreement to renew, an express request for a fixed term, and the exclusions in Article 39 and items (1) and (2) of Article 40 still matter. In the bus company case published by the SPC, two actual contracts and the other statutory conditions were established. The court upheld the employee's request for an open-ended contract. The model retains the two historical readings for comparison. Applicability and findings of fact remain for the adjudicator. The existing finding's counting question is marked as addressed by the interpretation, with no additional defect recorded. [Labor Contract Law, Art. 14](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/bgt/art/2023/art_0abfdd261c03417b949df19d869add8d.html) · [SPC typical labor dispute case 2](https://www.court.gov.cn/zixun/xiangqing/431252.html)

---

### Topic 6: *Company Law of the PRC* (2023 Revision) — Capital Rules, Corporate Governance, and Liability

> **Version Note**: This topic examines the 2023 revised *Company Law of the People's Republic of China* (effective 1 July 2024, 266 articles) as published in the National Laws and Regulations Database, cross-checked against the enacted 2020 SPC *Security System Interpretation* in our corpus. It does not formalize or assess the SPC's September 2025 draft Company Law judicial interpretation for public comment, and all Lean 4 proofs establish model properties under stated rule assumptions rather than replacing purposive judicial interpretation or case-by-case discretion.

> ✅ **First, what works (Four Proved Positive Properties)**:
> 1. **Article 214(3) (25% Reserve Retention Floor Across Any Finite Rounds)**: Both single-round conversions and multi-round splitting across any non-empty finite sequence conserve shareholder equity and cannot bypass the initial 25% retention floor ([`art214_conversion_equity_conserved`](../../CnLaw/Semantics/CompanyLaw.lean), [`art214_arbitrary_rounds_cannot_exceed_single_round`](../../CnLaw/Semantics/CompanyLaw.lean)).
> 2. **Articles 142(3) and 213 (No-Par Share Capital Split)**: Proceeds credited to registered capital (at least half) and capital reserve sum identically to total issue proceeds, with capital reserve never exceeding half ([`art142_no_par_conserved`](../../CnLaw/Semantics/CompanyLaw.lean)).
> 3. **Articles 236(2) and 237 (Liquidation Priority & Insolvency Branch)**: Non-bankruptcy liquidation conserves total distributed assets and guarantees full satisfaction of prior expenses, wages, taxes, and debts whenever shareholders receive a single fen, alongside the Article 237 insolvency branch into bankruptcy liquidation ([`art236_liquidation_conserved`](../../CnLaw/Semantics/CompanyLaw.lean), [`art236_shareholders_paid_implies_all_creditors_full`](../../CnLaw/Semantics/CompanyLaw.lean), [`art237_insolvent_leaves_zero_for_shareholders`](../../CnLaw/Semantics/CompanyLaw.lean)).
> 4. **Articles 116(3) and 146(1) (class vote on a capital reduction)**. Suppose a proposed reduction may affect the rights of one class. At the general meeting, 210 of the 300 voting rights present support it. At the class meeting, 59 of the 90 rights present support it. Pooling the votes gives 269/390 and appears sufficient, yet the class falls one vote short. With 60 affirmative votes at the class meeting, both thresholds are met. A missing class tally leaves insufficient information to decide. [Official statute](https://www.samr.gov.cn/zw/zfxxgk/fdzdgknr/fgs/art/2023/art_067c072db6ef4679a2e0180996be4cf8.html) · [Lean proofs](../../CnLaw/Semantics/CompanyLaw.lean)

#### 17. [Legislative Technical Defect] Article 265(2): Exact 50% Falls Between "Exceeds 50%" and "Below 50%"
- **Statutory Text** (*Company Law*, Article 265, Item 2):
  > "'Controlling shareholder' means a shareholder whose capital contribution exceeds 50 percent of the total capital of a limited liability company or whose shares held exceed 50 percent of the total share capital of a joint stock limited company; or a shareholder who, although the proportion of its capital contribution or shares held is below 50 percent, has voting rights based on its capital contribution or shares held sufficient to exert a material influence on the resolutions of the shareholders' meeting."
- **Where the Defect Lies**: The 2018 Law (Article 216, Item 2) paired `"50 percent or more"` with `"less than 50 percent"`, covering 50% in the first prong. The 2023 revision tightened the first prong to `"exceeds 50 percent"` while rewriting the second prong as `"below 50 percent"` (still strictly `< 50%`, without expanding it to `"not exceeding 50 percent"`). Under a strict literal reading, an exact **50%** stake fits neither prong (courts may still bridge this via purposive interpretation, but the literal text drops 50%).
- **Worked Example** (where charter voting rights or dispersed minority stakes give the shareholder material influence over meeting resolutions):
  - At **49%** → satisfies `"< 50% + material influence"`, **qualifies**;
  - Raising the stake to **50%** → satisfies neither `> 50%` nor `< 50%`, **drops out** under the strict literal text;
  - Raising it further to **51%** → satisfies `> 50%`, **qualifies again**.
- **Lean 4 Proofs**: [`art265_exact_half_excluded`](../../CnLaw/Semantics/CompanyLaw.lean), [`art265_non_monotone_at_half`](../../CnLaw/Semantics/CompanyLaw.lean), and [`art265_2018_had_no_half_gap`](../../CnLaw/Semantics/CompanyLaw.lean).

#### 18. [Legislative Technical Defect] Article 252: For Small Defaults, the "Serious" Statutory Fine Range Drops Below the Ordinary Tier
- **Statutory Text** (*Company Law*, Article 252):
  > "Where a promoter or shareholder of a company makes a false capital contribution or fails to deliver or fails to deliver on schedule the monetary or non-monetary property as capital contribution, the company registration authority shall order rectification and may impose a fine of not less than 50,000 yuan and not more than 200,000 yuan; if the circumstances are serious, a fine of not less than 5 percent and not more than 15 percent of the amount of the false or unpaid capital contribution shall be imposed; and the directly responsible person-in-charge and other directly responsible persons shall be fined not less than 10,000 yuan and not more than 100,000 yuan."
- **Where the Defect Lies**: Ordinary defaults carry a fixed **50,000–200,000 RMB** range (permissive with "may"), while "serious circumstances" switch to an unfloored **5%–15%** proportional range. Comparing both statutory ranges via exact integer cross-multiplication, the serious-tier ceiling falls below the ordinary floor or ceiling for smaller unpaid amounts (without predicting whether registries classify small defaults as "serious" in practice).
- **Worked Examples** (including exact fen rounding: 101 fen yields a 6-fen floor):
  - **100,000 RMB** unpaid: ordinary range is **50,000–200,000 RMB**, whereas the serious-tier range drops to **5,000–15,000 RMB** (ceiling below the ordinary 50,000 RMB floor);
  - **1,000,000 RMB** unpaid: serious-tier range is **50,000–150,000 RMB**, still capped below the 200,000 RMB ordinary ceiling across all amounts under **1,333,333.34 RMB**.
- **Lean 4 Proofs**: [`art252_discrete_bounds_iff`](../../CnLaw/Semantics/CompanyLaw.lean), [`art252_disjoint_penalty_inversion`](../../CnLaw/Semantics/CompanyLaw.lean), and [`art252_ceiling_inversion`](../../CnLaw/Semantics/CompanyLaw.lean).

#### 19. [Interpretive Gap Awaiting Judicial Clarification] Articles 52(2) and 66(3): Unspecified Denominator & Fen-Rounding Rules After Forfeiture
- **Statutory Text** (*Company Law*, Article 52, Paragraph 2; Article 66, Paragraph 3):
  > "Equity forfeited pursuant to the preceding paragraph shall be transferred in accordance with the law, or the registered capital shall be correspondingly reduced and such equity cancelled; if it is not transferred or cancelled within six months, the other shareholders of the company shall pay the corresponding capital contribution in full in proportion to their capital contributions."
  > "A resolution of the shareholders' meeting to amend the articles of association, increase or decrease registered capital, or merge, divide, dissolve, or change the corporate form of the company shall be adopted by shareholders representing two thirds or more of the voting rights."
- **Two Open Gaps**:
  1. **Capital-Reduction Voting Denominator**: Conditionally, *if* forfeited equity (> 1/3, e.g., **40%**) stays in the Article 66(3) voting denominator, even 100% consent by the remaining 60% compliant shareholders falls short of 2/3 (resolvable by excluding forfeited shares from voting rights);
  2. **Backfill Proportions & Fen-Rounding Remainder**: Raw total-capital percentages (30% + 30% of 400k = 240k) underpay, and zero remaining contributors (`others.sum = 0`) cannot backfill at all. Given a positive denominator (`others.sum > 0`), renormalized relative proportions conserve `forfeited` in exact rationals; in discrete integer fen floored per shareholder, allocating the remainder via the **Largest-Remainder (Hamilton) method** (tie-breaking by fixed list order) guarantees **zero-weight holders pay zero** (`[0, 1, 1]` splitting `1` → `[0, 1, 0]`), **every charge lies within its own closed `[floor, ceil]` interval (endpoints included)** (`[2, 1, 1]` splitting `2` → `[1, 1, 0]`, `[1, 2]` splitting `1` → `[0, 1]`), and **total payments conserve `forfeited`** (`[1, 1, 1]` splitting `100` → `[34, 33, 33]`).
- **Lean 4 Proofs**: [`art52_art66_reduction_deadlock_if_unadjusted`](../../CnLaw/Semantics/CompanyLaw.lean), [`art52_backfill_empty_others_impossible`](../../CnLaw/Semantics/CompanyLaw.lean), [`art52_raw_ratio_shortfall`](../../CnLaw/Semantics/CompanyLaw.lean), [`art52_renormalized_rational_conserved`](../../CnLaw/Semantics/CompanyLaw.lean), [`art52_exact_fen_conserved`](../../CnLaw/Semantics/CompanyLaw.lean), [`art52_exact_fen_pointwise_bracket`](../../CnLaw/Semantics/CompanyLaw.lean), [`art52_exact_fen_zero_weight_pays_zero`](../../CnLaw/Semantics/CompanyLaw.lean), and [`art52_backfill_concrete`](../../CnLaw/Semantics/CompanyLaw.lean).

#### 20. [Interpretive Gap Awaiting Judicial Clarification] Article 15(3): Empty "Other Shareholders" Set in Full-Recusal Guarantees & One-Person JSCs
- **Statutory Text** (*Company Law*, Article 15, Paragraph 3):
  > "The shareholder specified in the preceding paragraph or any shareholder controlled by the actual controller specified in the preceding paragraph shall not participate in voting on the matter specified in the preceding paragraph. Such resolution shall be adopted by more than half of the voting rights held by the other shareholders present at the meeting."
- **Where the Gap Lies**: When a company guarantees its sole shareholder (including a **one-person JSC** under Article 92), or **guarantees its actual controller while every shareholder is controlled by that guaranteed controller**, all shareholders must recuse on the resolution, leaving zero eligible voters so the internal voting rule literally never passes (common control without guaranteeing that controller does not trigger full recusal, and external validity remains governed separately by good-faith rules in Article 7 of the 2020 SPC *Security System Interpretation*). Meanwhile, Article 10 of that Interpretation bars procedural defenses only for a **one-person LLC**, leaving one-person JSCs and the full-recusal controller-guarantee case unaddressed.
- **Lean 4 Proofs**: [`art15_empty_eligible_impossible`](../../CnLaw/Semantics/CompanyLaw.lean) and [`art15_security_interp_gap_for_one_person_jsc`](../../CnLaw/Semantics/CompanyLaw.lean).

#### 21. [Interpretive Gap Awaiting Judicial Clarification] Article 152(1): Static Cumulative vs. Rolling Baseline for Authorized Capital (50% in 3 Years)
- **Statutory Text** (*Company Law*, Article 152, Paragraph 1):
  > "The articles of association or the shareholders' meeting may authorize the board of directors to decide within three years to issue shares not exceeding 50 percent of the issued shares, provided that where non-monetary property is used as capital contribution, a resolution of the shareholders' meeting shall be obtained."
- **Where the Gap Lies**: The text does not state whether the 50% ceiling anchors statically on shares issued when authorization is granted or resets before each tranche. Modeled strictly as **ordinary share-count proportion** (excluding Article 144–146 differential-voting class shares and without equating share counts to unified control), a static cap keeps original shares at `>= 2/3` of total shares, whereas a hypothetical rolling cap allows two tranches from **100 shares** (`+50`, then `+75` → **225 shares**) to bring original shares below **50%** (`100 / 225`). We also universally characterize share conservation, prefix composition / failure propagation, and exact `none` rejection boundaries for arbitrary tranche sequences.
- **Lean 4 Proofs**: [`art152_dynamic_two_tranches_dilutes_below_half`](../../CnLaw/Semantics/CompanyLaw.lean), [`art152_dynamic_tranches_some_eq`](../../CnLaw/Semantics/CompanyLaw.lean), [`art152_dynamic_tranches_append`](../../CnLaw/Semantics/CompanyLaw.lean), [`art152_dynamic_tranches_none_iff`](../../CnLaw/Semantics/CompanyLaw.lean), and [`art152_static_preserves_two_thirds_share_ratio`](../../CnLaw/Semantics/CompanyLaw.lean).

#### 22. [Institutional Design Asymmetry] Article 116(2)–(3): No Statutory Attendance Quorum for JSC General Meetings (vs. Arts. 103 and 66)
- **Statutory Text** (*Company Law*, Article 116, Paragraphs 2 and 3):
  > "A resolution of the shareholders' meeting shall be adopted by more than half of the voting rights held by the shareholders present at the meeting."
  > "A resolution of the shareholders' meeting to amend the articles of association, increase or decrease registered capital, or merge, divide, dissolve, or change the corporate form of the company shall be adopted by two thirds or more of the voting rights held by the shareholders present at the meeting."
- **Doctrinal Classification**: Given lawful notice, no charter quorum floor, and no applicable class-share or recusal voting rules, JSC general meetings measure votes against attending shares rather than total voting rights (Art. 66) and impose no statutory attendance quorum (unlike the `> 50%` quorum at founding meetings under Art. 103(1), which enforces `> 25%` overall approval under Art. 104(2)). Even **1 attending share out of 100,000,000** satisfies the 2/3 threshold. Closely held JSCs sensitive to attendance can add an attendance quorum in their articles.
- **Lean 4 Proofs**: [`art116_zero_quorum_single_share_passes`](../../CnLaw/Semantics/CompanyLaw.lean) and [`art103_founding_meeting_exceeds_quarter`](../../CnLaw/Semantics/CompanyLaw.lean).

> 💡 **Note: Scheduling Window Observation on Article 115(1) vs. Article 159(2) (Not Listed as a Defect)**  
> Article 115(1) sets a **15-day minimum notice** for EGMs, while Article 159(2) bars share-register updates for **20 days before a meeting** (non-listed JSCs). Giving **>= 20 days' notice** satisfies both rules simultaneously with zero overlap (e.g., notice on day 10 for day 30; [`art159_egm_20day_notice_avoids_overlap`](../../CnLaw/Semantics/CompanyLaw.lean)); using the 15-day minimum overlaps the 5 days immediately preceding notice ([`art159_egm_15day_overlaps_freeze_window`](../../CnLaw/Semantics/CompanyLaw.lean)). Since notice and register-freeze rules serve distinct functions, the overlap alone does not prove a legislative error and is not listed as a `legislativeDefect`.

---

### Topic 7: *Criminal Law of the PRC* (General Provisions) — The 35-Year Threshold Under Article 69 Combined Punishment (Positive Verification, Not Listed as a Defect)

- **Statutory Text** (*Criminal Law*, Article 69, Paragraph 1, read with Articles 45 and 99):
  > "Where a person commits several crimes before judgment is pronounced, except where the death penalty or life imprisonment is imposed, the term of punishment to be executed shall be decided as appropriate below the total of the terms and above the highest of the several terms [both inclusive under Article 99]; however, public surveillance shall not exceed three years, criminal detention shall not exceed one year, and fixed-term imprisonment shall not exceed twenty years if the total of the terms is less than thirty-five years, or shall not exceed twenty-five years if the total of the terms is thirty-five years or more."
- **Verified Properties & Worked Example**: For multiple ordinary fixed-term imprisonment sentences pronounced in a single judgment (each within the 6-to-180-month ordinary range of Article 45), we proved that the lawful execution interval is always non-empty, invariant under any permutation of offenses, and exact with respect to the statutory lower and upper bounds. When three sentences in one judgment are 15 years, 10 years, and 9 years 11 months (total 419 months), Article 69 yields an execution range of **15 to 20 years**; raising the third term to 10 years brings the exact total to 35 years (420 months) and shifts the range to **15 to 25 years**. The additional five years expand the court's discretionary ceiling, while the actual sentence remains for the court to determine. We also prove a software-implementation counterexample: folding pairs with intermediate caps loses the original total and makes the result grouping-dependent for `[180, 120, 120]` (in months: 15, 10, and 10 years), yielding either 240 months (20 years) or 300 months (25 years) depending on pairing order—violating permutation invariance and erroneously dropping the statutory 25-year ceiling.
- **Lean 4 Proofs**: [`art69_supported_iff`](../../CnLaw/Semantics/CriminalLaw.lean), [`art69_range_spec`](../../CnLaw/Semantics/CriminalLaw.lean), [`art69_range_nonempty`](../../CnLaw/Semantics/CriminalLaw.lean), [`art69_range_perm`](../../CnLaw/Semantics/CriminalLaw.lean), [`art69_35_year_boundary`](../../CnLaw/Semantics/CriminalLaw.lean), and [`art69_pairwise_cap_loses_total`](../../CnLaw/Semantics/CriminalLaw.lean) ([Statutory text](../../corpus/criminal_law_general.md)).

#### Limitation periods under Criminal Law Articles 87 and 89

A maximum fixed term of 59 months sets a five-year period. At 60 months it becomes ten years; at 120 months it becomes fifteen. Life imprisonment and the death penalty carry a twenty-year period. Prosecution beyond twenty years in a case deemed necessary requires Supreme People's Procuratorate approval. The model takes the approval as an external input.

Ordinarily the period runs from the crime date; for a continuous or continuing act it runs from the date the act ends. For every starting date and statutory number of years, the caller supplies the calendar-verified **last included day**, represented by its distance in days from the starting date. A new crime on that last day starts the earlier crime's period afresh. One on the following day cannot do so. Dates are processed chronologically even if the records arrive out of order. Every reset uses the newly applicable calendar interval. With positive intervals, a finite sequence of successive timely events can move the last included day beyond any given day.

The scope is the limitation requirement only. Article 88 exceptions, lower penalty types outside the modeled brackets and the factual classification of later events are handled separately. [Statutory text](../../corpus/criminal_law_general.md) · [Definitions and proofs](../../CnLaw/Semantics/CriminalLaw.lean)

### Topic 8: Purchase-money priority under Article 57 — two registrations on the same day: who has priority over the machine?

Article 57(1) of the Supreme People's Court's Interpretation on the Security System of the Civil Code (Fa Shi [2020] No. 28) identifies who may claim priority over a prior floating mortgage. Article 57(3) orders multiple purchase-money priorities on the same movable.

A business buys a machine after a floating mortgage has been created and registered. The seller takes a mortgage over the machine for the unpaid balance. A lender finances the rest of the purchase price and takes a mortgage over the same machine. Both have security agreements and claim priority. Suppose day 10 is the legal deadline in this case. Both register before the cutoff that day, and the register records the lender first. The lender ranks ahead of the seller for this machine. If the lender registers one day late, its claim to priority over the earlier floating mortgage under Article 57(1) fails the timing condition. A general working-capital loan would fail the purchase-financing condition even with an earlier registration.

### Topic 9 (v0.2 Erratum): Narrowing the Article 1121(2) "Mutual Predecease" Claim and Pairwise Presumptions in a Three-Person Incident

> **Erratum**: Phase 1 Finding 7 described the case where neither decedent has other heirs as a "logical deadlock of mutual predecease." Community doctrinal review pointed out that the original encoding `diesBeforeLiteral a _b = !a.hasOtherHeirs` ignored the counterparty, so a one-parameter predicate was not the statute's full meaning. In the v0.2 refinement, the first sentence applies only where one decedent has no other heirs and the other does; the second sentence covers only the case where both have other heirs. The case where **neither** has other heirs is an **enumeration gap in the text / a matter awaiting interpretation**, not a self-contradictory death order. The original amendment proposal remains useful, but its rationale narrows from "removing a logical deadlock" to "completing the enumerated branches." The Phase 1 report and amendment table remain unchanged as archives; this erratum appears only in their `<!-- phase:v0.2 -->` increment area.

**Statutory text** (*Civil Code*, Article 1121, Paragraph 2):
> "Where multiple persons having mutual rights of succession die in the same incident and the time of death is difficult to determine, the person who has no other heirs is presumed to have died first. Where they all have other heirs and are of different generations, the elder generation is presumed to have died first; where they are of the same generation, they are presumed to have died simultaneously and no succession occurs between them."

Faithful enumeration of the four combinations:

| Other heirs (A / B) | First sentence applies | Second sentence covers | Textual ruling |
|---|---|---|---|
| A none / B yes | Yes | No | A presumed to die first |
| A yes / B none | Yes | No | B presumed to die first |
| A yes / B yes | No | Yes | Elder dies first; same generation → simultaneous, no succession |
| A none / B none | No | No | **Omitted by the text**, returns `none`, not mutual predecease |

The public classification of finding `a74b04053355` remains under doctrinal review. The revised proof establishes a conditional boundary in this reading of the text. For example, suppose a father and son die in the same incident, the order is unknown, and neither has an heir other than the other. Extending the generation rule would put the father first. Extending simultaneous death would yield a different result. The paired model leaves this branch open for legal review.

**Three-person incident.** A husband, his wife and her mother die in the same incident, with their times of death indeterminate. Consider only the spouses, who have mutual succession rights. Assume that the husband’s heirs are his wife and a surviving child, and the wife’s heirs are her husband and mother. The child has no succession right in the wife’s estate. Excluding all co-decedents leaves only the husband with another heir, so the pairwise model presumes the wife died first. Excluding only the counterpart counts the mother as the wife’s other heir. Both spouses then have other heirs and are of the same generation, so their deaths are presumed simultaneous. This example computes only the result for the spouses. A global death order or estate shares require additional facts and rules.

**Lean 4 proofs**: [`diesBeforeLiteral_ignores_counterparty`](../../CnLaw/Semantics/Succession.lean) (direct evidence that the old model ignored the counterparty), [`art1121_literal_none_iff`](../../CnLaw/Semantics/Succession.lean), [`art1121_literal_covered_is_some`](../../CnLaw/Semantics/Succession.lean), [`art1121_literal_never_mutual_predecease`](../../CnLaw/Semantics/Succession.lean), [`art1121_literal_eq_patched_when_text_covers`](../../CnLaw/Semantics/Succession.lean), and [`art1121_three_person_heir_scope_divergence`](../../CnLaw/Semantics/Succession.lean) ([statutory text](../../corpus/civil_code_succession.md)).

### Contracts Topic 1: Earnest-Money Cap, Double Return and Choice of Remedy

This increment ingests all of Book III (Contracts) of the *Civil Code of the PRC* (Articles 463–988, 526 articles), with semantic modeling focused on Articles 586–588. It checks implementation boundaries of existing rules; **it introduces no legislative-defect finding and does not increase the defect count**. See the [verbatim corpus](../../corpus/civil_code_contracts.md) and [`ContractDeposit.lean`](../../CnLaw/Semantics/ContractDeposit.lean).

#### 1. The 20% Cap Limits Deposit Effect; Actual Delivery Can Change the Agreed Amount

Article 586(2) limits the amount having earnest-money effect to 20% of the principal contract amount and treats a larger or smaller actual delivery as changing the agreed amount. For funds already legally identified as earnest money, the model therefore takes the **minimum of actual delivery and 20% of the principal contract amount**, without imposing the original agreed amount as another cap. Any excess above the statutory cap lacks earnest-money effect.

For a principal contract of RMB 10,000, an agreed deposit of RMB 1,000 and actual delivery of RMB 1,500 produce an effective deposit of RMB 1,500. If RMB 3,000 is delivered, RMB 2,000 has deposit effect and the remaining RMB 1,000 does not. The two parts sum to the actual delivery.

**Precision boundary:** Inputs are in fen; internal values use one fifth of a fen to express 20% exactly, without preliminary integer division. For a principal contract of RMB 100.01, the exact cap is RMB 20.002. The model preserves that value; it neither silently truncates it to RMB 20.00 nor prescribes how a court or payment system must settle sub-fen amounts.

#### 2. Double Return Includes Principal, Not Two Units of Additional Compensation

Where recipient default triggers Article 587, a RMB 2,000 effective deposit entails a double return of RMB 4,000, comprising RMB 2,000 in principal and RMB 2,000 in penalty. Restitution or credit of the RMB 1,000 excess payment requires a separate legal basis.

The model represents effective-deposit principal separately from relief excluding principal, and proves conservation of that split. This prevents returned principal from being mistaken for additional compensation when comparing deposit and liquidated-damages clauses.

#### 3. Choose One Remedy; Supplement Only Loss Beyond the Deposit

Where both clauses were agreed and one party breaches, Article 588(1) permits the other party to choose between the amount of liquidated damages already determined to be legally supportable, or deposit relief. There is no third branch stacking both penalties, and no automatic rule adjusting stipulated damages to a fixed percentage of loss.

When the injured party claims the loss exceeding the effective deposit under Article 588(2), the supplement equals the amount of that excess. A RMB 2,000 effective deposit and RMB 2,500 in recoverable loss yield RMB 2,500 in net relief. If RMB 3,000 in liquidated damages is supportable, the party may elect that amount instead. Principal is accounted for separately.

#### 4. Legal Applicability Must Be Established Before Using the Arithmetic

The model covers ordinary default earnest money under a valid principal contract where the penalty applies to the whole contract. Legal and factual determinations supply the deposit's nature, frustration of the contractual purpose by breach, and supportable loss and liquidated-damages amounts. It does not classify advances, security deposits or funds lacking an agreed earnest-money nature, or cover contract-formation or withdrawal deposits, ordinary proportionate treatment of partial performance, or exclusions such as purpose-defeating breaches by both parties or force majeure. Under Article 68(1) of the SPC Interpretation on the General Provisions of the Contracts Book, if one party’s breach defeats the purpose of the contract and the other party claims the earnest-money penalty despite a minor breach of its own, the court rejects a defense based solely on that minor breach.

These boundaries follow [Articles 67–68 of the Supreme People's Court's Contracts General Provisions Interpretation](https://www.court.gov.cn/zixun/xiangqing/419382.html). The interpretation is cited as a scope source, without claiming that its discretionary judgments have been formalized.

### Contracts Topic 2: Ordinary Payment Allocation and Exact Proportions

When a payment cannot discharge every obligation, which balances should decrease? Based on the ingested [Civil Code Contracts Book, Articles 560–561](../../corpus/civil_code_contracts.md), this topic separately models allocation between two debts in [`ContractDebtAllocation.lean`](../../CnLaw/Semantics/ContractDebtAllocation.lean) and allocation within one debt between costs, interest and principal in [`ContractPayment.lean`](../../CnLaw/Semantics/ContractPayment.lean). This is **verification of the calculation implementing existing rules**. It adds no legal-defect record or proposed statutory amendment.

#### 1. Paying RMB 1,000 Does Not Necessarily Reduce Principal by RMB 1,000

For an ordinary voluntary payment, with no different agreement and legally established recovery costs and interest, Article 561 applies payment first to the relevant costs of enforcing the claim, then interest, then principal. With costs of RMB 100, interest of RMB 200 and principal of RMB 10,000, a payment of RMB 1,000 reduces those components by RMB 100, RMB 200 and RMB 700 respectively. **Remaining principal is RMB 9,300.** Deducting the whole payment directly from principal would incorrectly record RMB 9,000.

The model records amounts applied, remaining debt and payment unapplied to this debt separately. Its checks address component caps, conservation of payment and the requirement to exhaust an earlier component before paying a later one. Comparing split payments with a single combined payment assumes that no additional interest, costs or other debt changes arise between payments; it does not imply that actual payment timing cannot affect interest.

#### 2. Input Order Must Not Decide Which of Two Debts Is Paid First

Article 560 first respects the parties' agreement; in the absence of a different agreement, the debtor's legally effective designation at payment takes precedence over the statutory order. This model covers only **two monetary debts of the same kind owed to the same creditor**. Its statutory-order branch further assumes that both debts are already due and that the relative security, burden on the debtor and order of maturity have been independently established. It first compares the absence or lesser degree of security, then the heavier burden where security is equal, then earlier maturity where the burden is equal; equal conditions lead to proportional allocation.

An unmodeled agreement, an unconfirmed designation or ranking fact, or a case outside that maturity scope requires legal assessment rather than an assumed order. Designating one debt does not automatically authorize applying payment beyond its balance to the other debt; this version returns an allocation only when payment does not exceed the designated balance. Otherwise the entire request is returned for assessment, without an automatic partial allocation. Different outcomes under a valid designation and the statutory order reflect the choice of applicable rule, not a legislative defect. This module is not a complete ranking engine for an arbitrary number of debts.

#### 3. Preserve Exact Amounts in Proportional Allocation

For two legally equal-ranking debts with balances of RMB 6,000 and RMB 4,000, a payment of RMB 3,000 is allocated as RMB 1,800 and RMB 1,200. Checks address conservation, the cap at each debt's balance, and symmetry: exchanging the debts' positions in the input exchanges their corresponding results.

Inputs are in fen; proportional outputs retain an exact value through integer numerators and a shared positive denominator. For equal-ranking balances of one fen and two fen, payment of one fen yields **one third of a fen and two thirds of a fen**. The program neither rounds both amounts down to zero nor invents a rule awarding the remaining fen to either debt. Actual payment precision and settlement of remainders need an independently established basis; preserving sub-fen mathematical values is not itself a settlement policy.

#### 4. Separate Models with External Legal and Factual Premises

Both provisions presuppose a positive payment below the total owed. Article 560 also requires two positive outstanding balances. The statutory entry points return `none` for zero, full or excess payment; the arithmetic layer still accounts for the amount discharged and any unapplied payment. Allocation between two debts and allocation within a single debt are modeled separately. This does not establish a unique combined algorithm for every multi-debt principal-and-interest case under Articles 560 and 561. The existence and balances of debts, effect of agreements and designations, comparison of security and burdens, and legally recoverable costs and interest are external inputs, not facts inferred from amounts.

[Article 56 of the Supreme People's Court's Contracts General Provisions Interpretation](https://www.court.gov.cn/zixun/xiangqing/419382.html) permits courts to refer to these provisions in the corresponding disputes about set-off order. It is cited here to delimit scope, without automatically extending ordinary payment calculations to all set-off cases. Additional interest for delayed performance in compulsory enforcement is also outside this topic.

### Real Rights: Owners’ Collective Voting Thresholds under Civil Code Article 278

This increment ingests all of Book II (Real Rights) of the *Civil Code of the PRC* (Articles 205–462, 258 articles), with semantic modeling limited to Article 278's numerical conditions. It helps check whether voting software uses the wrong denominator, omits the area requirement or confuses thresholds for different matters. **It identifies no legislative defect and adds neither a defect finding nor an amendment proposal.** See the [verbatim corpus](../../corpus/civil_code_property.md) and [`OwnersVoting.lean`](../../CnLaw/Semantics/OwnersVoting.lean).

#### 1. Check Participation Before Approval, Using Both Area and Headcount

Article 278(2) sets two stages of numerical requirements. Both stages check the area of exclusively owned parts and the number of owners:

| Numerical condition | Area requirement | Headcount requirement |
|---|---|---|
| Participation | Participants represent at least 2/3 of the total area | Participants are at least 2/3 of the total owner count |
| Approval for Paragraph 1, Items 6–8: raising maintenance funds; reconstructing or rebuilding buildings and ancillary facilities; changing the use of common parts or using them for business | Approvers represent at least 3/4 of participating area | Approvers are at least 3/4 of participating owners |
| Approval for other matters, including using maintenance funds and selecting or dismissing property service providers or other managers | Approvers represent more than 1/2 of participating area | Approvers are more than 1/2 of participating owners |

The area total is the sum of all owners' exclusive-part areas, without adding common-part area; participating and approving areas sum the corresponding owners' exclusive parts. Thus participation uses **total quantities** as denominators, while approval uses **participating quantities**. Exactly 2/3 or 3/4 satisfies the corresponding inclusive threshold; exactly one half does not satisfy a strict majority. Counting approving owners alone, or relying only on approving area, cannot replace the dual requirements.

#### 2. With 80 Participants and 45 Approvers, Using and Raising Maintenance Funds Differ

Suppose the legally established owner count is 120, each owner corresponds to the same area of exclusively owned property, 80 validly participate and 45 approve. Participation reaches exactly 2/3 on both measures. For the ordinary matter of using maintenance funds, 45 exceeds half of 80 (40), and the area proportion also exceeds one half: **the numerical conditions are met**. Raising maintenance funds requires at least 3/4 of participants (60 owners) and the corresponding area; 45 is insufficient: **the numerical conditions are not met**. This difference is an existing institutional design, not a legislative defect.

The model also checks examples where a wrong denominator or an omitted area condition changes the result. With participation fixed, increasing approving headcount and area cannot undo satisfaction of a threshold, provided the data remain valid. This does not mean that greater participation always helps approval: if approvers remain unchanged while participation grows, the approval proportion may fall. Participation and approval must be recorded separately.

#### 3. Exact Numerical Checks Do Not Determine Facts or Overall Resolution Validity

Headcounts must be legally established and deduplicated. All area inputs use one common integer unit that represents them exactly; ratios are compared by integer multiplication, without floating point or preliminary truncation. Total owner count and total area must be positive, approval must not exceed participation, and participation must not exceed the total.

Owner eligibility, counting unsold or undelivered developer units and multiple units held by the same buyer, area sources, valid participation, proxies and ballot validity, classification of the matter and meeting procedure are external legal and factual determinations. The area and headcount boundaries refer to [Articles 8–9 of the Supreme People's Court interpretation on building condominium ownership disputes](../../corpus/condominium_ownership_interp.md). This topic cites that interpretation as a scope source without ingesting it again, and does not automatically treat delivery of a notice as valid participation.

The model's Article 278 arithmetic does not replace the interested owners' unanimous consent required for residential-to-business conversion under Article 279, the emergency-repair route under Article 281, or other applicable rules and protections. The Supreme People's Court's [second batch of typical property-service dispute cases, published on 4 December 2026](https://www.court.gov.cn/zixun/xiangqing/519391.html), also emphasizes that majority decisions must respect minority owners' lawful rights. The output therefore states **only whether Article 278's numerical thresholds are met**, not whether a resolution is legally valid as a whole. This explanation follows the current text and published interpretations and cases checked for this contribution; it does not treat typical cases as a new interpretation changing statutory ratios.

### Special additional deduction model correction (not a legislative defect)

Under [STA Announcement 2022 No. 7](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5196775/content.html) Art. 3(1), (7) and [STA Announcement 2023 No. 14](https://fgk.chinatax.gov.cn/zcfgk/c100012/c5213592/content.html) items 1, 2 and 8, the rates effective from 2023 apply to each child's actual eligible months and the parent's 100% or 50% share. A taxpayer under the shared elderly-support regime may claim at most RMB 1,500 per month. The old model assumed twelve months for every child and a RMB 3,000 ceiling for every taxpayer. The corrected model yields RMB 2,000 for an infant born in December with a full share, and RMB 6,000 for another child eligible for six months with a half share. It rejects a shared elderly-support claim of RMB 1,500.01 per month. This is a software-model correction, not a cataloged legislative defect.

### Topic 9: *Private Lending Judicial Interpretation* Articles 25–27 & 29 — The 4× LPR Cap, Pre-Deducted Interest, and Dual Compound-Interest Ceiling (Positive Verification, Not Listed as a Defect)

- **Statutory Text** (*Provisions of the Supreme People's Court on Several Issues Concerning the Application of Law in the Trial of Private Lending Cases*, second amending decision adopted on 23 December 2020, published on 29 December 2020 and effective from 1 January 2021, Fa Shi [2020] No. 17, Articles 25–27 and 29):
  - Article 25(1) caps court-protected agreed interest at **4× the one-year LPR** at contract formation; Article 26 restores **actual disbursed principal** when interest is pre-deducted; Article 27 permits rolling lawful period interest (`≤ 4× LPR`) into subsequent principal (Paragraph 1) subject to a **simple-interest ceiling on initial principal at 4× LPR over the entire term** (Paragraph 2); Article 29 caps combined overdue interest, liquidated damages, and other fees at **4× LPR**.
- **The original 13 public theorems** covered Articles 25–27 and 29. Four check substantive examples or mathematical boundaries, and nine specify interfaces or `Option.none` cases. Later proofs for Articles 24 and 28 are additional.
  - **Pre-deduction under the 4× LPR cap (Art. 26)**: Under a valid positive disbursed principal (`art26ActualPrincipalFen ... = some actualFen`), positive pre-deduction, and `lprBps > 0`, we prove in exact integer cross-multiplication that the nominal-principal interest numerator at 4× LPR strictly exceeds the actual-principal 4× LPR ceiling numerator ([`art26_pre_deduction_exceeds_four_lpr_cap`](../../CnLaw/Semantics/PrivateLending.lean)). The concrete `decide` anchor ([`art26_art29_concrete_anchor`](../../CnLaw/Semantics/PrivateLending.lean)) checks 100,000 RMB face principal with 10,000 RMB pre-deducted (restored to 90,000 RMB; 100,000 RMB pre-deducted yields `none`), giving 13,800 RMB nominal vs. 12,420 RMB capped interest at 13.80% (4× 3.45% LPR).
  - **Equal-length multi-period compounding vs. Paragraph 2 simple-interest cap (Art. 27)**: Under the explicit assumption of **equal-length compounding periods with a uniform positive per-period rate**, induction over all `periods ≥ 2` proves that the Paragraph 1 compound numerator strictly exceeds the same-rate simple-interest numerator ([`art27_compound_strictly_exceeds_simple_cap`](../../CnLaw/Semantics/PrivateLending.lean)), so full-cap (4× LPR) compounding necessarily triggers Paragraph 2 truncation. The bidirectional `decide` anchor ([`art27_two_period_concrete_100k`](../../CnLaw/Semantics/PrivateLending.lean)) verifies on 100,000 RMB over 2 equal periods at 3.45% LPR (4× = 13.80%) that full-rate compounding yields **129,504.40 RMB** and is capped at **127,600.00 RMB** (trimming 1,904.40 RMB), whereas 6.00% compounding yields **112,360.00 RMB** and passes without truncation.
  - **Combined fee ceiling with `Option Nat` components (Art. 29)**: Modeling overdue interest, liquidated damages, and other fees as optional annualized basis-point components (`Option Nat`), the `decide` anchor verifies truncation of `10% + 5% + 3%` to `13.80%` and preservation of an `8%` overdue rate when the other two items are `none` ([`art26_art29_concrete_anchor`](../../CnLaw/Semantics/PrivateLending.lean)).
- **Statutory Text**: [`corpus/private_lending_interp.md`](../../corpus/private_lending_interp.md) · **Lean 4 Module**: [`CnLaw/Semantics/PrivateLending.lean`](../../CnLaw/Semantics/PrivateLending.lean)

**What happens after an expressly interest-free loan falls overdue?** If the waiver is limited to the term and there is no separate overdue agreement, the model supports a claim for default interest using the one-year LPR on the first day overdue. An express waiver covering the overdue period yields zero default interest. If interpretation and supplementary agreements leave the existence of the term-interest obligation unresolved, the model also uses the first-overdue-day LPR when both parties are known to be natural persons. If either is an organization or their status is unknown, the model calls for evidence. Where an interest obligation was established but its rate unit is unclear, the relevant rate still requires a finding. [SPC Articles 24 and 28](https://www.court.gov.cn/zixun/xiangqing/282621.html) · [SPC judicial Q&A, question 1](https://www.court.gov.cn/zixun/xiangqing/428772.html) · [Dong’e court case note](https://www.sdcourt.gov.cn/lcdafy/370795/370801/44565375/index.html)

**What if the note gives a rate of 13 per 10,000 but omits the period?** That was the wording in Changle. With the note alone, the model refers both the term and overdue interest claims for assessment. The court treated the term-interest agreement between the two individuals as unclear and denied that claim. The parties had also left the overdue rate unspecified, so the court awarded 3.70% per year from 2 July 2022. Recording the court’s term-rate finding lets the model reproduce those two results. In another case, the parties’ trading practice may establish whether they meant a monthly or annual rate. [Changle first-instance judgment, archived copy](https://zh.wikisource.org/wiki/张某文与李某玉民间借贷纠纷一审民事判决书) · [2024 SPC judicial Q&A, question 1](https://www.court.gov.cn/zixun/xiangqing/428772.html)

### Incremental Topic: PRC Criminal Law Arts. 70–71 — Omitted Crime ("Merge-Then-Subtract") vs. New Crime ("Subtract-Then-Merge") (v0.2)

If a court has already combined several sentences, which term enters the next calculation? This model takes the term previously ordered for execution, `p`. For an omitted offense, it combines `p` with the additional sentence `q` and then subtracts time served, `s`. For a new offense, it first subtracts `s` from `p` and then combines the balance with `q`. A competing interpretation uses the sentences for the individual counts to select the cap. That requires information beyond `p`. [Discussion of the two interpretations](https://www.shupl.edu.cn/xbbjb/2019/1022/c2265a65095/page.htm)

1. **Time already served and the remaining sentence.** Suppose the prior sentence for a single offense was 15 years, 10 years have been served, and the additional sentence is 15 years. The omitted-offense model gives a cumulative range of 15–20 years. The new-offense model gives a remaining range of 15–20 years, for a cumulative 25–30 years. The Article 69 cap still applies to the remaining sentence at the second sentencing.
2. **Under the prior-execution-term interpretation, the upper bounds can reverse.** Suppose the prior combined term is 20 years, one year has been served, and the additional sentence is 15 years. For an omitted offense, 20 + 15 reaches the 35-year threshold, giving a cumulative maximum of 25 years. For a new offense, 19 + 15 falls below that threshold, giving a remaining maximum of 20 years and a cumulative maximum of 21. The four-year difference concerns the model’s upper bounds. The court determines the sentence in the applicable range.
3. **Scope of the 11 theorems.** The prior term is 6–240 months, the additional single-count term is 6–180 months, and time served is less than the prior term. The legally relevant event is discovery of an omitted offense under Article 70 or commission of a new offense under Article 71. The examples use the same whole-month figure at that event and at the sentence calculation. If an offense was discovered during execution but judgment followed expiry of the prior term, those dates need separate treatment. Partial months, custody credits, commutation and parole are outside the model. [Case concerning the timing of discovery and judgment](https://www.tzfyw.gov.cn/InfoPub/ArticleView.aspx?ID=6843)

### Real Rights Topic 2: Priority Between Two Mortgages under Civil Code Article 414(1)

Based on the ingested [Real Rights corpus](../../corpus/civil_code_property.md), this topic adds [`MortgagePriority.lean`](../../CnLaw/Semantics/MortgagePriority.lean). It covers only two legally valid mortgages over the same property and distribution of auction or sale proceeds under Article 414(1). **It adds neither a legal-defect finding nor an amendment proposal.** The paragraph provides:

> Article 414. Where one property is mortgaged to two or more creditors, proceeds from auction or sale of the mortgaged property shall be distributed according to the following rules:
>
> (1) registered mortgages rank by the chronological order of registration;
>
> (2) a registered mortgage is paid before an unregistered mortgage; and
>
> (3) unregistered mortgages are paid in proportion to their claims.

#### 1. Registration Time, Not Input Position, Determines Priority

Where both mortgages are registered at different times, the earlier registration is paid first. A registered mortgage precedes an unregistered one regardless of input order. Proportional distribution applies when both are unregistered. The model proves each routing rule and that a junior claim receives nothing while the relevant senior claim remains underpaid.

For example, the first claim is RMB 6,000 with registration sequence number 20, and the second is RMB 4,000 with sequence number 10. From RMB 5,000 of proceeds, the second claim is paid RMB 4,000 in full because it registered earlier; the first receives the remaining RMB 1,000. If both claims are unregistered and RMB 3,000 is available against claims of RMB 6,000 and RMB 4,000, their respective recoveries are RMB 1,800 and RMB 1,200.

#### 2. Preserve Sub-fen Proportions and Account for Excess Proceeds Separately

Inputs use integer fen, while proportional outputs retain integer numerators over a shared positive denominator. With unregistered claims of one fen and two fen and proceeds of one fen, the exact result is **one third and two thirds of a fen**, rather than rounding both amounts down to zero. The model does not invent a settlement rule for fractional-fen remainders.

The proofs cover conservation, per-claim caps, monotonicity as proceeds increase, symmetry under exchanging unregistered claims, and zero, full and excess proceeds. Proceeds above the two claims' combined amount are recorded separately as `surplusFen`, not paid to those claims. Their subsequent disposition requires separate analysis under Article 413 and other applicable rules.

#### 3. Equal Sequence Numbers and Unconfirmed Premises Require Review

Registration times must use sequence numbers that preserve actual chronological order, not dates accurate only to a day. Equal sequence numbers for two registered mortgages mean that the input has not distinguished their order. The public entry returns `none` rather than breaking the tie by input position or an arbitrary identifier. This conservative behavior **does not establish that the actual registrations were simultaneous and is not presented as an interpretive gap or legislative defect**. Unconfirmed applicability or a zero claim likewise returns `none`; a universal theorem characterizes every rejection branch.

Legal and factual review must establish the mortgages and claims, identity of the property, nature of the proceeds, registration status and actual order. This is not a general ordering engine for an arbitrary number of security interests. It does not automatically extend to other registrable security interests under Article 414(2), or cover mortgage-pledge competition under Article 415, purchase-money priority under Article 416, statutory liens, construction-payment priority, maximum-amount mortgages, claim assignments or enforcement distribution procedures.

### Beneficial ownership filing at exactly RMB 10 million

For an entity eligible to use Article 3 of the beneficial ownership measures, exactly RMB 10 million meets the capital condition. Even if all shareholders are natural persons, a natural person outside that group receiving benefits from the company rules out the exemption. Remove that benefit, satisfy all other conditions and make the declaration, and the entity qualifies. A one-fen increase in capital then changes the outcome. [Provisions and model](legal-mapping.md)

### Mixed security, contribution after assignment, and guarantee periods

A debtor secures a RMB 1 million debt with its own property and a third party guarantees it. Suppose enforcement is available and the parties have no clear agreement on the order of enforcement. If the property covers RMB 600,000, Civil Code Article 392 puts that recovery first. RMB 400,000 remains for the third party.

- **Why could the other guarantor's share be RMB 200,000 or RMB 50,000?** Two third-party guarantors may agree on mutual recourse and equal shares of the amount paid. On a payment of RMB 400,000 that yields RMB 200,000. Under the proportional route of Article 13 of the SPC Security Interpretation, the base is the amount established as uncollectible from the debtor. If that amount is RMB 100,000, a one-half share yields RMB 50,000. An unpaid balance alone does not establish uncollectibility. Under Article 14 an assignee guarantor's demand for performance as creditor is rejected. A request for contribution as guarantor is determined under Article 13.
- **One day can change the result within the same month.** A principal debt falls due on June 1 and an agreed guarantee period ends on June 29. This is later than the principal due date. If the creditor effectively sues the debtor on June 29 and makes the first effective demand on the guarantor on June 30, the Article 693 requirement is met for a general guarantee and missed for a joint-and-several guarantee. A later reminder leaves the first effective action date unchanged.
- **The guarantee period and limitation period have separate roles.** If the creditor sued on time under a general guarantee and the legally established right-to-refuse trigger is day 260, limitation begins on day 260. If a joint-and-several guarantor received the first effective demand on day 180 within the period, limitation starts on day 180. Interpretation Article 18 governs recourse against the debtor. A third party that paid RMB 400,000 and recovered RMB 100,000 has RMB 300,000 left to recover, including through any surviving debtor collateral securing the same debt. [Model and authorities](legal-mapping.md)


---

### Civil Code Property Book Verification: Cross-Type Security Priority & Purchase-Money Super-Priority (Arts. 415, 416, 456 & Security Interp. Art. 57)

These comparisons assume valid rights in the same movable and a valid lien arising after the mortgage or pledge. For Art. 57(1), `compareWithPriorFloatingMortgage` uses `art57FloatingPriority` to check the claimant, transaction, secured obligation, asset and verified post-delivery statutory period. The day-10/day-11 example assumes a verified deadline with no extension. Pre-delivery registration, unresolved same-day chronology and competition between two pledges all return an undetermined result.


Independent of the Art. 414 two-mortgage ordering topic, `CnLaw/Semantics/SecurityPriority.lean` provides a positive Lean 4 verification (15 public theorems, no new defect entries) of cross-type priority on the same movable property among **liens, purchase-money security interests (PMSI), ordinary/floating mortgages, and pledges**, together with strict-priority proceeds conservation.

In a three-creditor example, a valid subsequent lien ranks first. When the price mortgage is registered on day 110, it ranks ahead of the floating mortgage registered on day 50. If registration takes place on day 111, the floating mortgage ranks second instead. If only the delivery date (day 100) is known as the registration date, the order between the mortgages requires further evidence.

- **Day-10 vs. Day-11 PMSI Cliff (400,000 RMB Swing)**: Suppose a movable is delivered on day 100, a prior floating mortgage (800,000 RMB claim) was registered on day 50, a PMSI secures a 600,000 RMB purchase price, and liquidation proceeds are 1,000,000 RMB. Registering on day 110 (within the 10-day window under Art. 416 and Security Interp. Art. 57) reverses the prior floating mortgage and pays **(600,000, 400,000) RMB**; registering one day late on day 111 forfeits super-priority, degrades the PMSI to an ordinary mortgage behind day 50, and flips payouts to **(200,000, 800,000) RMB** ([`pmsi_day10_vs_day11_cliff_concrete`](../../CnLaw/Semantics/SecurityPriority.lean)).
- **Absolute Lien Priority, Antisymmetry & Conservation**: Proves that a lien beats every non-lien right including a qualifying 10-day PMSI ([`lien_beats_all_non_lien_including_pmsi`](../../CnLaw/Semantics/SecurityPriority.lean)), that swapping arguments mirrors priority outcomes across all pairs ([`pairwise_priority_antisymmetric`](../../CnLaw/Semantics/SecurityPriority.lean)), that unregistered (`none`) mortgages lose to perfected pledges and return `proRata` against each other, and that strict-priority distribution conserves proceeds and satisfies the senior creditor first ([`distribute_conserved_and_senior_first`](../../CnLaw/Semantics/SecurityPriority.lean)).

### Criminal Law General Provisions Verification: Commutation & Parole Statutory Floors and Hard Bars (Arts. 78, 79, 81)

Article 79 supplies the procedural background. The Article 81 model checks time and statutory bars for a verified fixed or life sentence still in execution. The 6–300 month outer range includes combined terms; the judgment, credits and ongoing execution must be established externally. A served term equal to or beyond the original fixed term is outside this model. The two converted restricted death-reprieve categories enter only the Article 78 floor model; both parole queries return out of scope for them.


`CnLaw/Semantics/CriminalCommutationParole.lean` provides a positive Lean 4 verification (12 public theorems, no new defect entries, leaving `CriminalLaw.lean` untouched) of statutory minimum-service floors for commutation (Art. 78) and parole eligibility / hard bars (Art. 81).

- **Odd-Month Exact Half-Term Ceiling & Multi-Round Invariant**: Proves that "not less than one-half of the original sentence" in integer months is exact iff `actual ≥ (orig + 1) / 2` (e.g., a 15-month term has a half-term of 7.5 months, first reached at the 8-month whole-month sample, [`ceilHalfMonths_exact_iff`](../../CnLaw/Semantics/CriminalCommutationParole.lean)), and proves by structural induction that no arbitrary list of commutation rounds can breach this floor ([`multi_round_commutation_never_breaches_half_floor`](../../CnLaw/Semantics/CriminalCommutationParole.lean)).
- **Heavy-Sentence Ladder & Art. 81(2) Hard Bar Overriding SPC Approval**: Verifies the statutory floor ladder of life imprisonment (13y / 156m) < restricted death reprieve commuted to 25y fixed term (20y / 240m) < restricted death reprieve commuted to life (25y / 300m), and proves that Art. 81(2)'s absolute bar on recidivists and enumerated violent offenders sentenced to ≥10y (120m) or life overrides Art. 81(1)'s SPC special time-waiver ([`art81_hard_bar_overrides_spc_approval`](../../CnLaw/Semantics/CriminalCommutationParole.lean), [`art81_violent_10y_cliff_concrete`](../../CnLaw/Semantics/CriminalCommutationParole.lean)).

---

### How an award changes the choice between liquidated damages and deposit relief

Suppose a RMB 1 million contract stipulates RMB 250,000 in liquidated damages. The RMB 200,000 deposit has been delivered, the deposit penalty applies, and the recoverable loss is RMB 100,000. If the court reduces the award to RMB 130,000, the deposit yields RMB 70,000 more in net relief. If the court upholds RMB 250,000, liquidated damages yield RMB 50,000 more. The amounts compare two possible awards on the same facts.

Article 65 sets a reference for assessing excessiveness. With a RMB 100,000 loss, RMB 130,000 lies on the line and RMB 130,000.01 crosses it. The award still depends on the evidence and the court’s assessment. On the deposit path, if loss beyond the effective deposit is claimed and awarded, the model adds just that excess. [Model and proofs](../../CnLaw/Semantics/LiquidatedDamagesAdjustment.lean) · [Articles 64–65](../../corpus/civil_code_contract_general_interp.md)

---

### How much would two property insurers each pay?

A transfer-chamber assembly was damaged during a move in Shanghai. The owner and mover had taken out separate policies. Both covered the owner’s interest in that equipment in full when the accident occurred. Six insurers jointly underwrote the owner’s policy. That counted as one contract. The mover took out the second. Counting just the lead insurer on the first policy (30% of the equipment’s value) and the sole insurer on the second (100%) already gives 130% of the value. The court found double insurance and assigned half the cover to each contract. The model checks whether the case qualified. Settlement requires a full accounting by insurer. The court also applied the contractual deductibles and accounted for the payment already made to calculate what one insurer owed the other. A policy covering only the mover’s liability would protect a different interest. If the other conditions could be met, uncertainty about the number of contracts, the interest holder or the basis of the interest calls for evidence. [Shanghai Financial Court appeal judgment](https://www.hshfy.sh.cn/shfy/web/flws_view.jsp?pa=adGFoPaOoMjAyNaOpu6Y3NMPx1tUxNDe6xSZ3c3hoPTIPdcssz)

In a separate example, two insurers cover the same property, interest and event. The insurance value is RMB 1 million. The complete roster shows effective cover of RMB 800,000 and RMB 400,000. With an assessed total indemnity of RMB 600,000 and no other allocation agreement, the shares are RMB 400,000 and RMB 200,000. If a third insurer might cover the risk, the known RMB 1.2 million already establishes strict excess, but the final denominator and shares must wait for the full roster. The insurance value caps the combined indemnity even if a different split was agreed. Each policy’s effective cover must be established under Article 55 and any other applicable rules. Marine insurance requires separate assessment. [Insurance Law Article 56](../../corpus/insurance_law_2015_article_56.md) · [Model and examples](../../CnLaw/Semantics/DoubleInsurance.lean)

### What if the third party pays the injured worker’s hospital directly?

Suppose an agency refuses work-injury benefits because the worker has sued the third party that caused the injury. The third party has paid the hospital RMB 4,000 towards a verified RMB 10,000 bill. Article 8(3)’s exception covers RMB 4,000. The remaining RMB 6,000 requires a benefits assessment. The hospital’s receipt alone does not establish that the worker or relative received civil compensation. If the agency’s claim that a suit was filed is disproved, its reason contradicts the record. An uncertain suit calls for evidence, and a genuinely different reason needs separate review. None of these findings automatically awards benefits. [Article 8](../../corpus/work_injury_admin_interp.md) · [Model and examples](../../CnLaw/Semantics/ThirdPartyWorkInjury.lean)

---

**Next Reading**: Consult our companion document, [*Comparative Table of Proposed Statutory Amendments and Judicial Interpretations*](amendment-proposals.md), where quantitative defects and partial-order deadlocks are paired with universal Lean 4 patch-verification proofs and policy-option comparisons.
