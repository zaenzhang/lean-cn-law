<p><img src="site/assets/logo.svg" height="40" alt="LEAN-CHINA-LAW — 谕示裁定枢机"></p>

# Formal Verification and Legislative Analysis of PRC Law

[**Online Portal (EN)**](https://lean-cn-law.github.io/en/) | [**About Lean (Primer)**](https://lean-cn-law.github.io/en/docs/about-lean.html) | [**Phase-1 Public Report**](https://lean-cn-law.github.io/en/public/phase-1.html) | [**Phase-1 Research Report**](https://lean-cn-law.github.io/en/research/phase-1.html) | [**Phase-2 Research Report**](https://lean-cn-law.github.io/en/research/phase-2.html) | [**Roadmap**](https://lean-cn-law.github.io/en/docs/roadmap.html) | [**简体中文**](README.md)

[![CI](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law/ci.yml?branch=main&label=CI)](https://github.com/lean-cn-law/lean-cn-law/actions/workflows/ci.yml)
[![Pages](https://img.shields.io/github/actions/workflow/status/lean-cn-law/lean-cn-law.github.io/pages.yml?branch=main&label=Pages)](https://lean-cn-law.github.io/en/)
[![Lean 4.36.0](https://img.shields.io/badge/Lean-4.36.0-181830.svg)](lean-toolchain)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-1854C0.svg)](LICENSE)

LEAN-CHINA-LAW is **China's first open-source initiative to formalize statutory law in Lean 4 with machine-checked verification**, progressively building executable logical and mathematical models across PRC statutes, administrative regulations, and judicial interpretations to uncover hidden arithmetic cliffs, textual blind spots, and unintended traps, and to test legislative amendments before they take effect.

Following the completed Phase-1 pilot (`v0.1`: 6 texts, 284 articles), Stage II now covers all 1,260 articles in the seven *Civil Code* books and supplementary provisions, selected rules in the *Company Law*, *Enterprise Bankruptcy Law* and *Criminal Law* General Provisions, and 32 labor and civil judicial texts. Cumulative repository coverage now stands at **53 current corpus entries (Civil Code books and supplement counted separately), 3,055 numbered articles plus 1 unnumbered reply, 915 live in-corpus cross-references plus 1 historical location, 120 library and entry-point `.lean` files (plus one case-replay script), 910 public theorems, and 22 cataloged findings**. See [Project Status & Active Queue](docs/en/STATUS.md) for the upstream snapshot at `dbb68f9`, the [Evolution Roadmap](docs/en/ROADMAP.md) for claimable milestones, and the [Phase-2 Research Report](https://lean-cn-law.github.io/en/research/phase-2.html) for full module details.

---

## 1. What Is Lean & Legal Formalization—and Why Now?

- **What Lean 4 Is**: Lean 4 is an **interactive theorem prover** at the frontier of mathematics and verification—vividly demonstrated in late 2026 when mathematician Levent Alpöge and Claude produced a ~17-million-line Lean 4 formal proof of the **Riemann Hypothesis and Generalized Riemann Hypothesis** independently machine-verified within days, before pushing AI-assisted formalization toward the **abc conjecture** (with formal statements released ahead of full proof verification). Unlike conventional testing (which only checks samples) or standalone LLMs (which remain prone to hallucination), Lean's incorruptible kernel proves properties across **infinitely many inputs**—or pinpoints exact counterexamples hiding at a 1 RMB boundary.
- **Legal Formalization with Jurisprudential Restraint**: We translate rigid statutory mechanics (formulas, caps, tax schedules, succession tiers, cross-references) into unambiguous Lean types and functions, while explicitly flagging **open-textured clauses** (such as "serious circumstances" or "reasonable period") as human-discretion preserves—never usurping judicial equity.
- **Four-Layer Zero-Trust Architecture**: (1) **Verbatim Corpus & SHA-256 Anchoring** pinned to official PRC repositories; (2) **Normative Skeleton Proofs** verifying contiguous numbering and live internal cross-references (Phase-1 baseline: 284 articles / 90 refs; cumulative: 3,055 articles + 1 reply / 915 live in-corpus refs); (3) **Exact Arithmetic Semantics** banning floating-point math in favor of integer fen/months (`Nat`) and exact rationals (`Frac`), proving defects, positive invariants, and pre-enactment amendment patches; and (4) **Pure Lean 4.36.0 Axiom Audit** with zero Mathlib, zero `sorry`, and `#print axioms` across all 91 Phase-1 baseline and 910 cumulative public theorems.
- **Why Now (LLMs × Lean 4)**: Large language models finally break the centuries-old manual cost barrier of formalizing national codes, while Lean 4's kernel eliminates AI hallucination with mathematical certainty—unlocking **Legislative Pre-Flight Verification** and a **deterministic backbone for trustworthy Legal AI**. Read the full interactive guide: [**What Is Lean: Principles, Architecture & Vision**](https://lean-cn-law.github.io/en/docs/about-lean.html).

---

## 2. What Can This Project Do?

In plain terms, we translate the rigid rules of active PRC statutes into machine-checkable logic so a theorem prover can do four things:

- **Health-check the statute book**: Automatically verify article numbering, catch broken or outdated cross-references across laws and judicial interpretations, and check whether lower-level rules conflict with higher-level laws.
- **Uncover hidden traps**: Check eligibility rules, payment priorities, voting thresholds, and tax or severance formulas across all possible inputs to catch procedural deadlocks, missing branches, and "earn 1 RMB more, lose hundreds of thousands" cliffs.
- **Test draft amendments before they take effect**: Mathematically verify whether a proposed statutory change or judicial interpretation truly fixes the problem without breaking settled cases.
- **Build a reliable rule layer for Legal AI**: Keep machine-checkable hard rules cleanly separate from human judicial discretion, giving future Legal AI a foundation that never miscalculates or invents citations.

### A Real Example: A Defaulting Major Shareholder Loses Equity, Yet Compliant Shareholders Can Never Vote to Cancel It

Two provisions in China's 2023 revised *Company Law* each look completely reasonable on their own ([Official text in corpus](corpus/company_law.md#L259)):

- **Article 52(2)**: When a shareholder fails to pay subscribed capital on time and loses that equity ("forfeiture"), the company must transfer it or **reduce registered capital and cancel the equity** within six months; otherwise, the remaining compliant shareholders must cover the unpaid amount pro rata.
- **Article 66(3)**: Any resolution by a limited liability company to **reduce registered capital** requires approval by shareholders holding **at least two-thirds of total voting rights**.

Put the two articles together and a real gap appears: **the statute never says whether forfeited equity is removed from the voting-rights total.**

Suppose a major shareholder subscribed 40% of capital, refused to pay, and forfeited that equity—leaving compliant shareholders with 60% of voting rights. If the forfeited equity stays in the denominator, even **100% unanimous approval** by all compliant shareholders (60% < 2/3) can never pass the capital-reduction vote. If no buyer appears within six months, innocent minority shareholders are forced to pay for the defaulting shareholder's shares.

In Lean 4, we mathematically proved two things ([View Lean proofs](CnLaw/Semantics/CompanyLaw.lean#L444)):

- **The deadlock is unavoidable**: Whenever forfeited equity exceeds one-third of total voting rights and remains in the denominator, unanimous approval by compliant shareholders can never pass—no matter the capital size or ownership split.
- **The fix works universally**: Once a judicial interpretation or amendment excludes forfeited equity from the voting-rights total, unanimous approval by remaining shareholders passes for every possible ownership structure.

For more machine-verified findings and draft proposals, see the [Phase-2 Research Report](https://lean-cn-law.github.io/en/research/phase-2.html).

---

## 3. Reading Guide (From Foundations to Full Proofs)

- **Online Portal (Bilingual EN / ZH)**: [**https://lean-cn-law.github.io/en/**](https://lean-cn-law.github.io/en/)
- **Start Here (Zero-Prerequisite Primer)**: [What Is Lean: Principles, Architecture & Vision](https://lean-cn-law.github.io/en/docs/about-lean.html)
- **Public Reports Series** (accessible, illustrated, example-driven essays for general readers):
  - [Phase-1 Public Report: *When Mathematical Proof Enters Statutory Law*](https://lean-cn-law.github.io/en/public/phase-1.html)
- **Research Reports Series** (comprehensive formal audits, amendment drafts, policy trade-offs, and article-to-theorem mapping):
  - [Phase-1 Research Report: *Formal Verification and Legislative Proposals for Three Everyday PRC Statutes*](https://lean-cn-law.github.io/en/research/phase-1.html) ([Whitepaper MD](docs/en/findings-for-public.md) | [Amendment Proposals MD](docs/en/amendment-proposals.md) | [Legal Mapping MD](docs/en/legal-mapping.md))
  - [Phase 2 Research Report (v0.2): *The Civil Code, Commercial and Criminal Law, and Judicial Interpretations*](https://lean-cn-law.github.io/en/research/phase-2.html) (the seven Civil Code books and supplementary provisions, company capital, reorganization, Criminal Law General Provisions, labor and civil judicial interpretations, and reproducible boundary searches)
- **Roadmap, Status & Governance**:
  - [Project Status & Active Queue](docs/en/STATUS.md) · [Project Decisions](docs/decisions.md)
  - [Evolution Roadmap](https://lean-cn-law.github.io/en/docs/roadmap.html) ([Markdown](docs/en/ROADMAP.md))
  - [Multi-Round Independent Audit Log](https://lean-cn-law.github.io/en/docs/audit-log.html) ([Markdown](docs/en/audit-log.md))
  - [Contributing Guide](https://lean-cn-law.github.io/en/docs/contributing.html) ([Markdown](CONTRIBUTING_EN.md))

---

## 4. How to Contribute

Legal scholars, lawmakers, practitioners, and interested readers can contribute in two ways:

1. **Submit a Legal Lead or Doctrinal Review**: Open an issue using our [Legal Loophole Template](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal-loophole.md), [Legal Review Template](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=legal-review.md), or [New Statute Proposal Template](https://github.com/lean-cn-law/lean-cn-law/issues/new?template=new-statute.md).
2. **Contribute via an AI Assistant**: Copy and paste the prompt below to your AI assistant (e.g., Qwen Office / 千问办公, Workbuddy, Doubao, DeepSeek Harness, Claude Code, Codex, or Cursor)—if you already have a specific statute or idea in mind, just append it at the end:

```text
Please help me contribute to https://github.com/lean-cn-law/lean-cn-law. Clone the repository and read AGENTS.md, docs/en/STATUS.md, and docs/en/ROADMAP.md first. Avoid overlapping with work already under review, pick one high-value, concrete incremental contribution from the roadmap (such as formalizing a new statute, checking a provision's boundary logic, or reviewing an existing finding), confirm the choice with me briefly, then implement it following repository standards, pass all verification checks, and open a PR.
```

---

## 5. Related Open-Source Projects

- **[`lexifina/china-law`](https://github.com/lexifina/china-law)**: Preserves historical revisions of PRC statutes in Git, with its bug-detection directory still marked unrun.
- **[`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law)**: Formalizes U.S. federal statutory law in Lean 4.
- **[`laubeing-droid/legal-math-modeling`](https://github.com/laubeing-droid/legal-math-modeling)**: Focuses on abstract mathematical jurisprudence built on Mathlib alongside legal-practice AI tooling.
- **LEAN-CHINA-LAW (this project)**: Focuses on **lightweight pure Lean 4 (zero Mathlib) verbatim auditing of active PRC statutes, concrete defect and pre-enactment amendment proofs, and dual-track Public & Research Reports**, while remaining data-compatible with `china-law` for expansion across the full Civil Code, Company Law, Bankruptcy Law, and Criminal Law.

---

## 6. Frequently Asked Questions (Q&A)

**Q1: How can a machine handle vague legal concepts like "public order and good morals" or "serious circumstances"—and don't ordinary words also turn ambiguous in new cases?**

We never ask a machine to decide what violates "public order and good morals." In our code, those flexible judgments are left as open inputs for human judges; once a judge supplies a "yes" or "no" determination, the prover checks whether the downstream consequences (such as invalidity, restitution, or interactions with other clauses) stay logically consistent.

We also recognize that even familiar everyday words can become ambiguous in unforeseen edge cases (like the famous dispute over whether a tomato counts as a vegetable for tariff purposes), so no keyword list can cover everything in advance. Our list of flexible phrases is only a basic indicator—in the actual models, real-world classification stays an external human input, and the machine checks the reasoning and math that follow ([Discussion #20](https://github.com/lean-cn-law/lean-cn-law/issues/20)).

**Q2: How do you make sure the Lean code faithfully reflects natural-language statutes—and avoid false positives when a model misses an implicit premise?**

This is the hardest part of the project. For the Riemann Hypothesis, a reviewer can read the mathematical statement alongside its formalization and check whether they say the same thing. Doing that by hand for thousands of statutory provisions takes far more work. A statute can also leave premises unstated, so its wording has to be read alongside judicial interpretations and legislative intent.

We use **funnel-style review**. We first use AI to cross-check the translation, then publish the counterexamples, arithmetic cliffs or conflicting citations we find, together with the source provision, model assumptions and reproducible proof. Legal specialists and the open-source community can then focus on concrete questions: could this situation arise in practice? Does the provision need clarification, or did our translation miss a premise?

For example, our first model of the simultaneous-death presumption in Civil Code Article 1121 checked whether one person had other heirs. Readers pointed out that the clause calls for comparing both people. That observation gives us a direct check on the code: take the other person's circumstances into account and see whether the model can still presume that each died first. See the [review in #19](https://github.com/lean-cn-law/lean-cn-law/issues/19) and the [proposed revision in #25](https://github.com/lean-cn-law/lean-cn-law/pull/25).

**Q3: Can this project automatically decide cases or grade past court judgments?**

No, and we don't try to. Real court decisions involve evidence, fact-finding, fairness, and judicial discretion that go far beyond pure rule checking. This project focuses strictly on the **statutory text itself**—checking for logical contradictions, missing branches, arithmetic bugs, and outdated citations to support better lawmaking and legal research. That said, in Stage III review we do plan to cross-check guiding cases and publicly available anonymized judgments to **calibrate our own statutory models** (catching over-rigid false positives) and verify whether a flagged statutory edge case actually causes divergent court outcomes in practice.

**Q4: Does this only work for civil-law countries like China, or can it work in common-law systems too?**

Wherever there are written statutes, formal verification works—only the scope differs. Legal reasoning has two steps: first, *does this rule apply to this case?* and second, *if it applies, what follows?* In common-law systems, the first step relies heavily on precedent, but the second can still be checked rigorously by a machine to catch statutory contradictions and math bugs. In fact, this project was directly inspired by [`lexifina/lean-us-law`](https://github.com/lexifina/lean-us-law) for U.S. federal law.

**Q5: Can it also check conflicts between the Constitution, national laws, administrative regulations, and local rules?**

Yes—very naturally. The hierarchy of laws set out in China's *Legislation Law* is a clear tiered system that fits formal logic well. Basic hierarchy checks are already in our core library, and we plan to bring in the *Legislation Law* and multi-tier regulations for cross-level conflict checks.

**Q6: Can I contribute if I don't know Lean or coding—or if I don't have a legal background?**

Absolutely. Readers with legal backgrounds can review whether our models match statutory intent, catch false positives, and nominate new laws; engineers and mathematicians can build parsers and proofs; and even with no coding background, you can paste the prompt in Section 4 into your AI assistant to make your first contribution.

---

## 7. Contributors, License & Disclaimer

This project is co-built equally by the open-source community. We sincerely thank every contributor to formal modeling, doctrinal review, issue reporting, and statutory curation (automatically synced in alphabetical order by GitHub username; see [GitHub Contributors](https://github.com/lean-cn-law/lean-cn-law/graphs/contributors) for the live graph):

<!-- contributors:start -->
<table>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/alan-yahya">
        <img src="https://avatars.githubusercontent.com/u/67372285?v=4&amp;s=96" width="64" height="64" alt="alan-yahya" /><br />
        <sub><b>@alan-yahya</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/alexfanzong">
        <img src="https://avatars.githubusercontent.com/u/252719942?v=4&amp;s=96" width="64" height="64" alt="alexfanzong" /><br />
        <sub><b>@alexfanzong</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/asecond001">
        <img src="https://avatars.githubusercontent.com/u/45568874?v=4&amp;s=96" width="64" height="64" alt="asecond001" /><br />
        <sub><b>@asecond001</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Athanasy-uni">
        <img src="https://avatars.githubusercontent.com/u/72398914?v=4&amp;s=96" width="64" height="64" alt="Athanasy-uni" /><br />
        <sub><b>@Athanasy-uni</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/congwen-dotcom">
        <img src="https://avatars.githubusercontent.com/u/319395646?v=4&amp;s=96" width="64" height="64" alt="congwen-dotcom" /><br />
        <sub><b>@congwen-dotcom</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/crazywoola">
        <img src="https://avatars.githubusercontent.com/u/100913391?v=4&amp;s=96" width="64" height="64" alt="crazywoola" /><br />
        <sub><b>@crazywoola</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/jiashenggu">
        <img src="https://avatars.githubusercontent.com/u/32376856?v=4&amp;s=96" width="64" height="64" alt="jiashenggu" /><br />
        <sub><b>@jiashenggu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/LianghongMo">
        <img src="https://avatars.githubusercontent.com/u/119024240?v=4&amp;s=96" width="64" height="64" alt="LianghongMo" /><br />
        <sub><b>@LianghongMo</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/maix00">
        <img src="https://avatars.githubusercontent.com/u/59402841?v=4&amp;s=96" width="64" height="64" alt="maix00" /><br />
        <sub><b>@maix00</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/mengmengjiang1999">
        <img src="https://avatars.githubusercontent.com/u/37472162?v=4&amp;s=96" width="64" height="64" alt="mengmengjiang1999" /><br />
        <sub><b>@mengmengjiang1999</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/messyqokee">
        <img src="https://avatars.githubusercontent.com/u/59786486?v=4&amp;s=96" width="64" height="64" alt="messyqokee" /><br />
        <sub><b>@messyqokee</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Nimm0ny">
        <img src="https://avatars.githubusercontent.com/u/256015767?v=4&amp;s=96" width="64" height="64" alt="Nimm0ny" /><br />
        <sub><b>@Nimm0ny</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Penryn-wu">
        <img src="https://avatars.githubusercontent.com/u/317384188?v=4&amp;s=96" width="64" height="64" alt="Penryn-wu" /><br />
        <sub><b>@Penryn-wu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/picasso250">
        <img src="https://avatars.githubusercontent.com/u/1884104?v=4&amp;s=96" width="64" height="64" alt="picasso250" /><br />
        <sub><b>@picasso250</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/scruple2026">
        <img src="https://avatars.githubusercontent.com/u/281195729?v=4&amp;s=96" width="64" height="64" alt="scruple2026" /><br />
        <sub><b>@scruple2026</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/Sierror0908">
        <img src="https://avatars.githubusercontent.com/u/168181687?v=4&amp;s=96" width="64" height="64" alt="Sierror0908" /><br />
        <sub><b>@Sierror0908</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/taohuang1998th-droid">
        <img src="https://avatars.githubusercontent.com/u/269095561?v=4&amp;s=96" width="64" height="64" alt="taohuang1998th-droid" /><br />
        <sub><b>@taohuang1998th-droid</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/tongkeliu">
        <img src="https://avatars.githubusercontent.com/u/119164437?v=4&amp;s=96" width="64" height="64" alt="tongkeliu" /><br />
        <sub><b>@tongkeliu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/weartem13">
        <img src="https://avatars.githubusercontent.com/u/146886523?v=4&amp;s=96" width="64" height="64" alt="weartem13" /><br />
        <sub><b>@weartem13</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/WenjieChenfromChina">
        <img src="https://avatars.githubusercontent.com/u/159882841?v=4&amp;s=96" width="64" height="64" alt="WenjieChenfromChina" /><br />
        <sub><b>@WenjieChenfromChina</b></sub>
      </a>
    </td>
  </tr>
  <tr>
    <td align="center" width="145">
      <a href="https://github.com/xueli142">
        <img src="https://avatars.githubusercontent.com/u/186011366?v=4&amp;s=96" width="64" height="64" alt="xueli142" /><br />
        <sub><b>@xueli142</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/YinkaiYu">
        <img src="https://avatars.githubusercontent.com/u/104674783?v=4&amp;s=96" width="64" height="64" alt="YinkaiYu" /><br />
        <sub><b>@YinkaiYu</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/Zhen1999">
        <img src="https://avatars.githubusercontent.com/u/64884652?v=4&amp;s=96" width="64" height="64" alt="Zhen1999" /><br />
        <sub><b>@Zhen1999</b></sub>
      </a>
    </td>
    <td align="center" width="145">
      <a href="https://github.com/zhoukirk">
        <img src="https://avatars.githubusercontent.com/u/197412012?v=4&amp;s=96" width="64" height="64" alt="zhoukirk" /><br />
        <sub><b>@zhoukirk</b></sub>
      </a>
    </td>
  </tr>
</table>
<!-- contributors:end -->

- **License**: Code, formalizations, and documentation are licensed under **Apache License 2.0** ([`LICENSE`](LICENSE)). Verbatim PRC statutory and judicial texts in `corpus/` are public-domain state-organ documents under Article 5(1) of the PRC Copyright Law ([`NOTICE`](NOTICE)).
- **Disclaimer**: This repository is strictly for legislative research, legal scholarship, and educational purposes; it does not constitute formal legal, tax, or HR advice for any specific case.

## 8. Star History

[![GitHub stars over time](https://api.star-history.com/svg?repos=lean-cn-law/lean-cn-law&type=Date)](https://www.star-history.com/#lean-cn-law/lean-cn-law&Date)
