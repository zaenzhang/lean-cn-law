"""Use the original pinned Zhang review workspace, not a rebuilt look-alike."""
from hashlib import sha256
import json
from pathlib import Path
import re

TEMPLATE = Path("docs/review/zhang-cross-review.html")
TEMPLATE_SHA256 = "2dd164b0227467248aa9218032c7b45c825972601f75de1bedabeab3334d0a5b"
CROSS_DATA = re.compile(r'(<script type="application/json" id="cross-data">)(.*?)(</script>)', re.S)
CSS_RULE = re.compile(r"^([^\n{}]+)\{([^{}]*)\}", re.M)


def compact(obj):
    return json.dumps(obj, ensure_ascii=False, sort_keys=True, separators=(",", ":"))


def safe(obj):
    return compact(obj).replace("<", r"\u003c")


def draft_editor_styles(original):
    """Apply the pinned form's ID selectors to its isolated draft DOM clone."""
    css = original.split("<style>", 1)[1].split("</style>", 1)[0]
    rules = []
    for head, body in CSS_RULE.findall(css):
        selectors = [s.strip() for s in head.split(",") if "#comments" in s or "#review-comment-" in s]
        if selectors:
            rules.append(", ".join(s.replace("#comments", "#formalization-editor")
                                  .replace("#review-comment-", "#fr-review-comment-") for s in selectors)
                         + "{" + body + "}")
    return "<style>" + "\n".join(rules) + "</style>"


def material(data):
    laws = {}
    index = {}
    for i, group in enumerate(data["groups"]):
        loc = group["location"]
        law, edition = loc["law"], loc["edition"]
        # Corpus IDs remain authoritative; the display name is not a join key.
        name = group.get("lawTitle") or ("宪法" if law == "cn_01_001" else law)
        batch_id = "draft-" + re.sub(r"[^a-z0-9]+", "-", law.lower()).strip("-")
        batch_id = batch_id[:38] + "-" + sha256(compact(law).encode()).hexdigest()[:8]
        article = str(loc["article"]) + (f'之{loc["suffix"]}' if loc["suffix"] else "")
        quote = "\n".join(p["text"] for p in (group["source"] or {}).get("paragraphs", []))
        qid = "draft-" + sha256(compact(loc).encode()).hexdigest()[:24]
        packet = {"id": qid, "key": sha256(compact([loc, group["reviewQuestions"]]).encode()).hexdigest()[:24],
                  "edition": data["sourceRef"], "sourceEdition": edition, "group": "premises", "quote": quote,
                  "dep": edition, "title": f"《{name}》第{article}条", "summary": "",
                  "headline": "", "aliases": [], "choices": {"yes": "原文支持", "no": "原文不支持",
                    "depends": "取决于条件", "unknown": "材料不足"}}
        batch = laws.setdefault(batch_id, ([], name))
        batch[0].append(packet)
        index[qid] = i
    # One native batch per law. Zhang's original tree then groups rows by edition.
    for rows, _ in laws.values():
        rows.sort(key=lambda r: r["sourceEdition"], reverse=True)
    batches = [
        {"id": k, "demo": True, "questions": rows, "prompts": {},
         "replay": {"annotations": [], "participants": [], "round": 1},
         "sha256": sha256(compact(rows).encode()).hexdigest(),
         "displayName": title} for k, (rows, title) in sorted(laws.items(), key=lambda kv: (kv[1][1]!="宪法", kv[1][1]))
    ]
    return {"portable": True, "batches": batches, "stale": []}, index


def render_zhang(root, data, en):
    original = (root / TEMPLATE).read_text(encoding="utf-8")
    if sha256(original.encode("utf-8")).hexdigest() != TEMPLATE_SHA256:
        raise ValueError("Pinned Zhang portable reference differs")
    catalogue, index = material(data)
    html, count = CROSS_DATA.subn(lambda m: m[1] + safe(catalogue) + m[3], original, count=1)
    if count != 1:
        raise ValueError("Zhang portable bundle no longer exposes the pinned cross-data slot")
    # Only the pinned router can authorize the current draft. Recheck the
    # canonical hash synchronously, including before hashchange is delivered.
    route = "  function route() {"
    if html.count(route) != 1:
        raise ValueError("Expected one Zhang workspace router")
    html = html.replace(route, """  byID("cr-content").confirmedQuestion = () =>
    current && location.hash === shareHash(current.batch, current.question)
      ? current.question.id : null;

""" + route, 1)
    if en:
        html = html.replace('<html lang="zh-CN">', '<html lang="en">', 1)
    # Share the pinned statistics stylesheet, including its responsive rules.
    start = html.index("<style>") + len("<style>")
    end = html.index("</style>", start)
    css = re.sub(r"#cr-stats(?:-[a-z]+)?\b",
                 lambda m: f":is({m[0]},{m[0].replace('#cr-', '#fr-', 1)})", html[start:end])
    html = html[:start] + css + html[end:]
    payload = '<script type="application/json" id="formalization-data">' + safe(data) + '</script>'
    bridge = '<script type="application/json" id="formalization-cross-index">' + safe(index) + '</script>'
    urls_prefix = "../" if en else ""
    def asset(name):
        path = Path("assets") / name
        revision = sha256((root / "site" / path).read_text(encoding="utf-8").encode()).hexdigest()[:12]
        return f"{urls_prefix}{path.as_posix()}?v={revision}"

    scripts = (draft_editor_styles(original) +
               f'<link rel="stylesheet" href="{asset("formalization-cross.css")}">'
               f'<script src="{asset("formalization-cross.js")}"></script>'
               f'<script src="{asset("formalization-review.js")}"></script>')
    return html.replace("</body>", payload + bridge + scripts + "</body>", 1)
