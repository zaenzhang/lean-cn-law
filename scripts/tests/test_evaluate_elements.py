import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import evaluate_elements as e


class ElementTests(unittest.TestCase):
    law = "cn_01_001"
    slot = (law, "3-1", 2)
    laws = {law: {"department": "测试"}}
    rule = ["CnLaw.NKind.duty", "甲", ["条件"], [], "十日内", "", "甲应当"]
    row = {"law_id": law, "title": "测试法", "article": "3-1", "para": 2, "split": "core", "text": "甲应当履行。",
           "effective_date": "2000-01-01", "fields": {"who": ["甲"], "when": [], "cond": ["前提"]}}

    def test_counts_and_abstentions(self):
        groups, errors = e.evaluate([self.row], {self.slot: [self.rule, self.rule]}, self.laws)
        scores = groups["core"]["fields"]
        self.assertNotIn("kind", scores)
        self.assertEqual(scores["who"]["tp"], 1)
        self.assertEqual(scores["when"]["fp"], 1)
        self.assertIsNone(scores["when"]["recall"])
        self.assertEqual(scores["cond"]["presence_precision"], "1/1")
        self.assertEqual(scores["cond"]["fp"], 1)
        self.assertEqual(scores["cond"]["fn"], 1)
        self.assertEqual(len(errors), 2)

    def test_no_prediction_is_not_omitted(self):
        summary, _ = e.evaluate([self.row], {}, self.laws)
        self.assertEqual(summary["core"]["uncovered_paragraphs"], 1)
        self.assertEqual(summary["core"]["fields"]["who"]["fn"], 1)

    def test_no_partial_string_credit_for_exact_match(self):
        a = e.Score()
        a.record({"5万元"}, {"5万元以上"})
        self.assertEqual(a.tp, 0)
        self.assertEqual(a.literal_hits, 1)
        for pred in ("15万元", "1.5万元", "2,005万元"):
            self.assertFalse(e.fragment("5万元", pred))
        self.assertFalse(e.fragment("五十万元", "一百五十万元"))
        self.assertTrue(e.fragment("五十万元", "不得少于五十万元"))
        self.assertEqual(e.compact("第  二\n款"), "第二款")

    def test_quote_and_identity_checks(self):
        for rows in ([self.row]*2, [{**self.row, "text": "不同款"}], [{**self.row, "para": True}],
                     [{**self.row, "article": "03-1"}], [{**self.row, "fields": {"kind": ["missing"]}}],
                     [{**self.row, "fields": {"who": ["甲", "甲 "]}}]):
            with self.assertRaises(ValueError):
                e.evaluate(rows, {self.slot: [self.rule]}, self.laws)

    def test_external_reviews_must_cover_whole_batch(self):
        label = {**self.row, "fields": {f: [] for f in e.FIELDS}, "review_id": "test"}
        self.assertEqual(e.reviewed([self.row], [label])[0]["fields"]["who"], [])
        for batch in ([], [self.row], [label, label], [{**label, "text": "乙"}],
                      [{**label, "effective_date": "2001-02-03"}]):
            with self.assertRaises(ValueError):
                e.reviewed([self.row], batch)

    def test_external_reviews_preserve_title_and_spans(self):
        fields = {f: [] for f in e.FIELDS}
        fields.update(kind=["duty"], who=["甲"])
        label = {**self.row, "fields": fields, "review_id": "test"}
        self.assertEqual(e.reviewed([self.row], [label])[0]["fields"], fields)
        for key in ("title", "fields", "text", "effective_date"):
            with self.subTest(missing=key), self.assertRaises(ValueError):
                e.reviewed([self.row], [{k: v for k, v in label.items() if k != key}])
        with self.assertRaises(ValueError):
            e.reviewed([self.row], [{**label, "title": "另一部法"}])
        for field in ("who", "cond", "exc", "when", "amt"):
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, field):
                e.reviewed([self.row], [{**label, "fields": {**fields, field: ["甲", "乙"]}}])
        for fragment in ("甲 应当", "甲行"):
            with self.subTest(fragment=fragment), self.assertRaisesRegex(ValueError, "cond"):
                e.reviewed([self.row], [{**label, "fields": {**fields, "cond": [fragment]}}])

    def test_compiled_ledger_reconciliation(self):
        coverage = {"by_kind": {"duty": 1}, "totals": {"paragraphs_covered": 1, "norms_compiled": 1}}
        dump = json.dumps([self.law, 3, 1, "2", [self.rule]]).encode() + b"\n"
        self.assertEqual(e.read_export(dump, self.laws, coverage), {self.slot: [self.rule]})
        for data in (b"", dump + dump, dump.replace(b"duty", b"power")):
            with self.assertRaises(ValueError):
                e.read_export(data, self.laws, coverage)

    def test_committed_ledgers(self):
        summary = json.loads((e.OUT / "summary.json").read_bytes())
        ref = e.REF.read_bytes()
        laws = {r["law_id"]: r for r in json.loads(e.INDEX.read_bytes())["statutes"]}
        rows = e.load_reference(ref, laws)
        self.assertEqual(summary["source_sha256"], e.sha256(ref).hexdigest())
        self.assertEqual(summary["rules"], 48546)
        self.assertEqual(summary["groups"]["core"]["paragraphs"], 1800)
        self.assertEqual(sum(summary["groups"][s]["paragraphs"] for s in ("core", "supplement")), len(rows))
        self.assertEqual(e.render(summary).encode(), e.REPORT.read_bytes())
        errors = [json.loads(l) for l in (e.OUT / "differences.jsonl").read_bytes().splitlines()]
        actual = e.Counter((r["split"], r["field"]) for r in errors)
        for group in ("core", "supplement"):
            for name, s in summary["groups"][group]["fields"].items():
                self.assertEqual(s["n"] - s["exact"], actual[group, name])

        core = next(row for row in rows if row["split"] == "core")
        unpredicted, _ = e.evaluate([core], {}, laws)
        self.assertEqual(unpredicted["core"]["uncovered_paragraphs"], 1)

    def test_reference_location_must_exist_and_match_source_path(self):
        laws = {r["law_id"]: r for r in json.loads(e.INDEX.read_bytes())["statutes"]}
        rows = [json.loads(line) for line in e.REF.read_bytes().splitlines()]
        core = next(i for i, row in enumerate(rows) if row["split"] == "core")
        supplement = next(i for i, row in enumerate(rows) if row["split"] == "supplement")
        self.assertEqual(e.location(rows[core]), ("cn_03_001", "1221", 1))
        target = e.read_sections(e.ROOT, laws["cn_03_001"])["1222"]
        self.assertIn(1, target[0])
        for i, change, error in (
            (core, {"article": "999999"}, "unknown reference article or paragraph.*999999"),
            (core, {"article": "1221-999999"}, "unknown reference article or paragraph.*1221-999999"),
            (core, {"para": 999999}, "unknown reference article or paragraph.*999999"),
            (supplement, {"para": 999999}, "unknown reference article or paragraph.*999999"),
            (core, {"article": "1222"}, "reference source path mismatch.*1222"),
        ):
            with self.subTest(split=rows[i]["split"], change=change):
                mutated = rows.copy()
                mutated[i] = {**rows[i], **change}
                source = "\n".join(map(json.dumps, mutated)).encode()
                with self.assertRaisesRegex(ValueError, error):
                    e.load_reference(source, laws)
