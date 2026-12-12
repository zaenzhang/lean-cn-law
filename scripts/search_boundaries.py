"""Search integer rule models with Z3 and emit Lean witnesses against the library."""
import argparse
import hashlib
import json
from pathlib import Path

import z3

ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "CnLaw/Generated/BoundaryWitnesses.lean"
POLICY_URL = "https://fgk.chinatax.gov.cn/zcfgk/c102416/c5211524/content.html"
VOTE_EDITION = "06a35b0c02323123b49267574ecbd72ace1f99b8d6d6a98d4744f61f531717ce"


def solve(query):
    """Return a model or exhaustion. Never interpret an inconclusive run as exhaustion."""
    status = query.check()
    if status == z3.sat:
        return query.model()
    if status == z3.unsat:
        return None
    raise RuntimeError(f"Z3 could not finish the query: {query.reason_unknown()}")


def vote_query(query):
    members, attending, yes = z3.Ints("members attending yes")
    # Search contested votes with at least 2/3 attendance.
    query.add(members > 0, attending <= members, 3 * attending >= 2 * members,
              yes >= 0, yes < attending, 2 * yes > attending, 2 * yes <= members)
    return members, attending, yes


def vote_witness():
    query = z3.Optimize()
    members, attending, yes = vote_query(query)
    for count in (members, attending, yes):
        query.minimize(count)
    model = solve(query)
    if model is None:
        raise ValueError("No vote separates the two denominators")
    return tuple(model[count].as_long() for count in (members, attending, yes))


def bonus_net(gross):
    # 2023 Notice 30, monthly table: upper monthly yuan, percent, monthly quick deduction (yuan).
    rates = [(3_000, 3, 0), (12_000, 10, 210), (25_000, 20, 1_410),
             (35_000, 25, 2_660), (55_000, 30, 4_410), (80_000, 35, 7_160)]
    tax = (gross * 45) / 100 - 1_516_000
    for monthly, rate, deduction in reversed(rates):
        tax = z3.If(gross <= monthly * 12 * 100, (gross * rate) / 100 - deduction * 100, tax)
    return gross - tax


def bonus_witnesses():
    gross = z3.Int("gross_fen")
    query = z3.Solver()
    query.add(gross >= 0, bonus_net(gross + 1) < bonus_net(gross))
    witnesses = []
    while (model := solve(query)) is not None:
        value = model[gross].as_long()
        witnesses.append(value)
        query.add(gross != value)
    return sorted(witnesses)


def lean_bools(variables, conditions):
    solver = z3.Solver()
    solver.add(*conditions)
    model = solve(solver)
    if model is None:
        raise ValueError("Expected a rule-pair witness")
    return tuple(str(z3.is_true(model.eval(v))).lower() for v in variables)


def rule_pair_certificates():
    editions = {
        "labor_contract_law": "cb6a849c083e0464424b755966ed0f9e1d1e2838b7a6a403de567d6987101428",
        "civil_code_succession": "695f35a7f487e009ac2785a7f40c54d88856bd7bc55ef5f033f1a3a53a7e6f95",
    }
    for corpus, expected in editions.items():
        if hashlib.sha256((ROOT / f"corpus/{corpus}.md").read_bytes()).hexdigest() != expected:
            raise ValueError(f"Review the rule pair against the changed {corpus} edition")
    term, pregnant = z3.Bools("term_reached pregnant")
    ordinary = term
    extended = z3.And(term, pregnant)
    active_expiry = z3.And(ordinary, z3.Not(pregnant))
    reached, protected = lean_bools((term, pregnant), (ordinary, extended, z3.Not(active_expiry)))
    mutual, same, unknown, a, b = z3.Bools("mutual same_event order_unknown a_other b_other")
    gate = z3.And(mutual, same, unknown)
    legacy_ab = z3.And(gate, z3.Not(a))
    legacy_ba = z3.And(gate, z3.Not(b))
    m, s, u, first, second = lean_bools((mutual, same, unknown, a, b), (legacy_ab, legacy_ba))
    return f"""open CnLaw.Semantics.ExceptionCases

/-- Fixed-term contract, 2012 edition, Arts. 42(4), 44(1), 45; same parties and day. -/
theorem expiry_exception_witness :
    let f : ExpiryFacts := ⟨{reached}, {protected}⟩
    expiryRule.active f = false ∧ extensionRule.active f = true ∧
    expiryCheck f = .onlyRight ∧ unlinkedExpiry f .neither = .conflict ∧
    unlinkedExpiry f .right = .onlyRight := by decide

/-- Civil Code, Art. 1121(2), effective 2021-01-01. Both orders arise in the archived
unilateral model. The corrected pair supplies no strict order for these same facts. -/
theorem archived_and_corrected_witness :
    let f : DisasterFacts := ⟨⟨"A", {first}, 1⟩, ⟨"B", {second}, 1⟩, {m}, {s}, {u}⟩
    orderCheck CnLaw.Semantics.Succession.diesBeforeLiteral f = .conflict ∧
    orderCheck pairedEarlier f = .noEffect := by decide
"""


def certificates():
    digest = hashlib.sha256((ROOT / "corpus/legislation_law.md").read_bytes()).hexdigest()
    if digest != VOTE_EDITION:
        raise ValueError("Review the voting model against the changed Legislation Law edition")
    members, attending, yes = vote_witness()
    amounts = bonus_witnesses()
    if not amounts:
        raise ValueError("No adjacent bonus inversion found")
    statements = [f"bonusSeparateNetFen {n + 1} < bonusSeparateNetFen {n}" for n in amounts]
    conjunction = " ∧\n    ".join(statements)
    return f"""-- Generated by scripts/search_boundaries.py. Regenerate from the search models.
import CnLaw.Semantics.Legislation.Procedure
import CnLaw.Semantics.IncomeTax
import CnLaw.Semantics.ExceptionCases
import CnLaw.Semantics.NationalSweepDiscoveries
import CnLaw.Semantics.LaborDispatchRatio
import CnLaw.Semantics.AdministrativePenaltyLimitation

namespace CnLaw.Search
open CnLaw.Semantics.Legislation CnLaw.Semantics.IncomeTax

/-- Legislation Law (2023), Arts. 27, 44 and 52. Corpus SHA-256: {digest}. -/
theorem vote_denominator_witness :
    {members} > 0 ∧ {attending} ≤ {members} ∧ 2 * {members} ≤ 3 * {attending} ∧
    {yes} < {attending} ∧ {attending} < 2 * {yes} ∧ wholeBodyVote {members} {attending} {yes} = some false := by decide

/-- Finance Ministry and State Taxation Administration Notice 30 (2023), part I
and its monthly schedule, under separate taxation. {POLICY_URL} -/
theorem adjacent_bonus_inversions :
    {conjunction} := by decide

{rule_pair_certificates()}
{pilot_replay()}
end CnLaw.Search
"""


INSURANCE_URL = "https://www.nfra.gov.cn/cn/view/pages/rulesDetail.html?docId=879931"
PILOT = ROOT / "scripts/boundary_pilot.json"


def fine_cap(gain):
    return z3.If(gain < 5_000_000, 30_000_000, 5 * gain)


def pilot_replay():
    rows = search_batch(read_rules(PILOT))
    if [r["input"]["model"] for r in rows] != ["bonus", "insurance", "dispatch", "limitation"] or [
        r["status"] for r in rows
    ] != ["counterexample", "counterexample", "boundary", "boundary"]:
        raise ValueError("expected two inversions and two ordinary transitions")
    bonus, fine, dispatch, day = [next(iter(r["witness"].values())) for r in rows]
    lines = ["open CnLaw.Semantics.NationalSweepDiscoveries CnLaw.Semantics.LaborDispatchRatio",
             "open CnLaw.Semantics.AdministrativePenaltyLimitation", ""]
    for label, center, formula, lean in [
        ("Notice 30 (2023), separate taxation", bonus, bonus_net, "bonusSeparateNetFen"),
        ("Insurance Law (2015), Art. 159, cap only", fine + 1, fine_cap, "insuranceArt159MaxFineFen"),
    ]:
        lines.append(f"-- {label}, integer fen")
        for n in range(center - 1, center + 2):
            value = z3.simplify(formula(z3.IntVal(n))).as_long()
            lines.append(f"example : {lean} {n} = {value} := by decide")
        lines.append("")
    lines.append("-- Dispatch Art. 4, fixed workforce of 100")
    for n in range(dispatch - 1, dispatch + 2):
        tag = "withinCap" if n <= dispatch else "aboveCap"
        lines.append(f"example : assess .ordinary (some ⟨{100-n}, {n}, 0, 0⟩) = "
                     f".{tag} ⟨{n}, 100, by decide⟩ := by decide")
    lines.extend(["example : assess .outsideModel none = .outsideModel := by decide",
                  "example : assess .ordinary none = .requiresReview := by decide", "",
                  "-- Administrative Penalty Law Art. 36, model days only"])
    for n in range(day - 1, day + 2):
        result = "true" if n <= day else "false"
        lines.append(f"example : limitationVerdict false false false 0 {n} = some {result} := by decide")
    lines.append(f"example : limitationVerdict true false false 0 {day} = none := by decide")
    return "\n".join(lines) + "\n"


def bounded_query(rule):
    """Build only registered predicates. Metadata is part of the input contract."""
    if not isinstance(rule, dict) or set(rule) != {"model", "source", "unit", "condition", "domain"}:
        raise ValueError("expected model, source, unit, condition and domain")
    domain = rule["domain"]
    if (not isinstance(domain, list) or len(domain) != 2 or
            any(type(n) is not int for n in domain)):
        raise ValueError("expected two integer endpoints")
    lo, hi = domain
    query = z3.Optimize()
    if rule["model"] == "bonus":
        expected = (POLICY_URL, "fen", "separate")
        if not 0 <= lo < hi:
            raise ValueError("need two adjacent nonnegative amounts")
        gross = z3.Int("gross_fen")
        query.add(lo <= gross, gross + 1 <= hi, bonus_net(gross + 1) < bonus_net(gross))
        variables = (gross,)
    elif rule["model"] == "insurance":
        expected = (INSURANCE_URL, "fen", "art159_unlicensed_broker")
        if not 0 <= lo < hi:
            raise ValueError("need two adjacent nonnegative gains")
        gain = z3.Int("gain_fen")
        query.add(lo <= gain, gain + 1 <= hi, fine_cap(gain + 1) < fine_cap(gain))
        variables = (gain,)
    elif rule["model"] == "dispatch":
        expected = ("labor_dispatch_interim_rules:4", "person", "ordinary_total_100")
        if not 0 <= lo < hi <= 100:
            raise ValueError("need adjacent counts in a workforce of 100")
        count = z3.Int("dispatched")
        query.add(lo <= count, count + 1 <= hi, 10 * count <= 100, 10 * (count + 1) > 100)
        variables = (count,)
    elif rule["model"] == "limitation":
        expected = ("administrative_penalty_law:36", "day", "ordinary_single_act")
        if not 1 <= lo < hi:
            raise ValueError("need adjacent days after occurrence")
        day = z3.Int("elapsed_days")
        query.add(lo <= day, day + 1 <= hi, day <= 730, day + 1 > 730)
        variables = (day,)
    elif rule["model"] == "vote":
        expected = (VOTE_EDITION, "person", "contested_two_thirds_attendance")
        if not 1 <= lo <= hi:
            raise ValueError("expected a positive membership interval")
        variables = vote_query(query)
        query.add(lo <= variables[0], variables[0] <= hi)
    else:
        raise ValueError("unregistered model")
    for field, value in zip(("source", "unit", "condition"), expected):
        if rule[field] != value:
            raise ValueError(f"unverified {field}")
    for variable in variables:
        query.minimize(variable)
    return query, variables


def search_batch(rules):
    if not isinstance(rules, list) or not rules:
        raise ValueError("expected a nonempty array")
    vote_verified = None
    rows = []
    for index, rule in enumerate(rules):
        row = {"index": index, "input": rule}
        rows.append(row)
        try:
            query, variables = bounded_query(rule)
        except ValueError as exc:
            row.update(status="insufficient", reason=str(exc))
            continue
        if rule["model"] == "vote":
            if vote_verified is None:
                try:
                    data = (ROOT / "corpus/legislation_law.md").read_bytes()
                    vote_verified = hashlib.sha256(data).hexdigest() == VOTE_EDITION
                except OSError:
                    vote_verified = False
            if not vote_verified:
                row.update(status="insufficient", reason="missing or changed Legislation Law edition")
                continue
        try:
            model = solve(query)
        except RuntimeError as exc:
            row.update(status="unknown", reason=str(exc))
            continue
        transition = rule["model"] in ("dispatch", "limitation")
        if model is None:
            row.update(status="no_boundary" if transition else "no_counterexample")
        else:
            row.update(status="boundary" if transition else "counterexample",
                       witness={str(v): model.eval(v).as_long() for v in variables})
    return rows


def unique_fields(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("duplicate JSON field")
    return result


def reject_number(token):
    raise ValueError(f"expected integer JSON numbers, got {token}")


def read_rules(path):
    return json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique_fields,
                      parse_float=reject_number, parse_constant=reject_number)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--batch", type=Path, help="search a JSON array and print ordered JSON results")
    mode.add_argument("--check", action="store_true", help="compare with the committed Lean witnesses")
    args = parser.parse_args()
    if args.batch is not None:
        try:
            rules = read_rules(args.batch)
            print(json.dumps(search_batch(rules), sort_keys=True, indent=2))
        except (OSError, ValueError) as exc:
            parser.error(str(exc))
        return
    result = certificates()
    if args.check:
        if not OUTPUT.is_file() or OUTPUT.read_bytes() != result.encode("utf-8"):
            parser.exit(1, "Search witnesses differ. Run scripts/search_boundaries.py to regenerate.\n")
        print("Boundary search reproduced the committed Lean witnesses.")
    else:
        OUTPUT.write_text(result, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
