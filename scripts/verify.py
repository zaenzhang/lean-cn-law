#!/usr/bin/env python3
"""Unified end-to-end verification script for lean-cn-law.

Runs:
1. Corpus SHA-256 checksum verification against `corpus/manifest.json`
2. Skeleton & results/ synchronization check (`build_skeleton.py --check`)
3. Balanced lexer scan for zero `sorry` / `admit` / custom `axiom` declarations
4. Completeness check: every SEMANTIC_FAULTS `lean_decl` & every public theorem in `CnLaw/`
   appears in `CnLaw/AxiomAudit.lean`
5. Full Lean 4.36.0 build (`lake build`)
6. Executable audit and six-case judgment replay
7. Kernel axiom audit (`lake env lean CnLaw/AxiomAudit.lean`) asserting no `sorryAx` or errors
"""

from __future__ import annotations

import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "scripts"))


def run_cmd(cmd: list[str], cwd: pathlib.Path = ROOT, *, input_text: str | None = None) -> str:
    print(f"+ {' '.join(cmd)}")
    proc = subprocess.run(
        cmd,
        cwd=cwd,
        input=input_text,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    print(proc.stdout, end="" if proc.stdout.endswith("\n") else "\n")
    if proc.returncode != 0:
        raise RuntimeError(f"Command failed with exit code {proc.returncode}: {' '.join(cmd)}")
    return proc.stdout


def lean_cmd(inner: str) -> list[str]:
    if os.name == "nt":
        wsl_root = "/mnt/" + ROOT.drive[0].lower() + ROOT.as_posix()[2:]
        return [
            "wsl",
            "bash",
            "-lc",
            f'export PATH="$HOME/.elan/bin:$PATH"; cd "{wsl_root}" && {inner}',
        ]
    return ["bash", "-lc", f'export PATH="$HOME/.elan/bin:$PATH"; {inner}']


def strip_lean_comments_and_strings(text: str) -> str:
    """Remove nested Lean block comments `/- ... -/`, `--` line comments, and string literals."""
    out: list[str] = []
    n = len(text)
    i = 0
    block_depth = 0
    in_line_comment = False
    in_string = False

    while i < n:
        ch = text[i]
        nxt = text[i + 1] if i + 1 < n else ""

        if in_line_comment:
            if ch == "\n":
                in_line_comment = False
                out.append("\n")
            i += 1
            continue

        if block_depth > 0:
            if ch == "/" and nxt == "-":
                block_depth += 1
                i += 2
            elif ch == "-" and nxt == "/":
                block_depth -= 1
                i += 2
            else:
                if ch == "\n":
                    out.append("\n")
                i += 1
            continue

        if in_string:
            if ch == "\\" and i + 1 < n:
                i += 2
            elif ch == '"':
                in_string = False
                out.append('"')
                i += 1
            else:
                if ch == "\n":
                    out.append("\n")
                i += 1
            continue

        if ch == "-" and nxt == "-":
            in_line_comment = True
            i += 2
            continue
        if ch == "/" and nxt == "-":
            block_depth = 1
            i += 2
            continue
        if ch == '"':
            in_string = True
            out.append('"')
            i += 1
            continue

        out.append(ch)
        i += 1

    return "".join(out)


def verify_corpus_checksums() -> None:
    manifest = json.loads((ROOT / "corpus" / "manifest.json").read_text(encoding="utf-8"))
    corpora = manifest.get("corpora", [])
    texts = corpora + manifest.get("historical_editions", [])
    for c in texts:
        p = ROOT / c["local_file"]
        if not p.exists():
            raise RuntimeError(f"Missing corpus file: {c['local_file']}")
        actual = hashlib.sha256(p.read_bytes()).hexdigest()
        expected = c.get("sha256", "")
        if actual != expected:
            raise RuntimeError(
                f"Checksum mismatch for {c['local_file']}: expected {expected}, got {actual}"
            )
    print(f"Verified SHA-256 checksums for {len(texts)} current and historical corpus files.")
    from civil_sources import verify_civil_corpus

    verify_civil_corpus(ROOT, corpora)


def collect_public_theorems(lean_file: pathlib.Path) -> list[str]:
    stripped = strip_lean_comments_and_strings(lean_file.read_text(encoding="utf-8"))
    block_stack: list[tuple[str, str]] = []
    public_thms: list[str] = []

    ns_re = re.compile(r"^\s*namespace\s+([A-Za-z0-9_.']+)\s*$")
    sec_re = re.compile(r"^\s*section(?:\s+([A-Za-z0-9_.']+))?\s*$")
    mutual_re = re.compile(r"^\s*mutual\s*$")
    end_re = re.compile(r"^\s*end(?:\s+([A-Za-z0-9_.']+))?\s*$")
    thm_re = re.compile(
        r"^\s*(?:(?:protected|noncomputable|unsafe|partial)\s+|@\[[^\]]*\]\s+)*(?:theorem)\s+([A-Za-z0-9_.']+)"
    )
    priv_thm_re = re.compile(
        r"^\s*(?:@\[[^\]]*\]\s+)*private\s+(?:(?:protected|noncomputable)\s+)*theorem\s+"
    )

    for line in stripped.splitlines():
        m_ns = ns_re.match(line)
        if m_ns:
            block_stack.append(("ns", m_ns.group(1)))
            continue
        m_sec = sec_re.match(line)
        if m_sec:
            block_stack.append(("sec", m_sec.group(1) or ""))
            continue
        if mutual_re.match(line):
            block_stack.append(("mutual", ""))
            continue
        m_end = end_re.match(line)
        if m_end:
            end_name = m_end.group(1)
            if block_stack:
                if end_name is None:
                    block_stack.pop()
                else:
                    for idx in range(len(block_stack) - 1, -1, -1):
                        _, bname = block_stack[idx]
                        if bname == end_name or (bname and bname.endswith("." + end_name)):
                            del block_stack[idx:]
                            break
            continue
        if priv_thm_re.match(line):
            continue
        m_thm = thm_re.match(line)
        if m_thm:
            name = m_thm.group(1)
            prefix = ".".join(bname for bkind, bname in block_stack if bkind == "ns" and bname)
            full_name = f"{prefix}.{name}" if prefix else name
            public_thms.append(full_name)

    return public_thms


def check_no_sorry_or_custom_axiom() -> tuple[list[str], dict[str, set[str]]]:
    lean_files = sorted((ROOT / "CnLaw").rglob("*.lean")) + [
        ROOT / "CnLaw.lean", ROOT / "Main.lean", ROOT / "scripts" / "replay_judgments.lean"
    ]
    bad_hits: list[str] = []
    all_public_theorems: list[str] = []
    file_to_theorems: dict[str, set[str]] = {}
    sorry_pat = re.compile(r"\b(sorry|admit|native_decide)\b")
    axiom_pat = re.compile(r"(?:^|\s)(?:(?:private|protected|noncomputable|@\[[^\]]*\])\s+)*axiom\s+")

    for f in lean_files:
        raw = f.read_text(encoding="utf-8")
        cleaned = strip_lean_comments_and_strings(raw)
        if sorry_pat.search(cleaned):
            bad_hits.append(f"{f.relative_to(ROOT)}: contains sorry/admit/native_decide")
        if axiom_pat.search(cleaned):
            bad_hits.append(f"{f.relative_to(ROOT)}: contains custom axiom declaration")
        if f != ROOT / "CnLaw" / "AxiomAudit.lean":
            thms = collect_public_theorems(f)
            all_public_theorems.extend(thms)
            file_to_theorems[f.relative_to(ROOT).as_posix()] = set(thms)

    if bad_hits:
        raise RuntimeError("Forbidden proof placeholders found:\n  " + "\n  ".join(bad_hits))
    print(f"Verified {len(lean_files)} Lean files: 0 sorry/admit, 0 custom axiom declarations.")
    return all_public_theorems, file_to_theorems


def verify_axiom_audit_and_fault_decls(
    public_theorems: list[str],
    file_to_theorems: dict[str, set[str]],
) -> None:
    audit_text = (ROOT / "CnLaw" / "AxiomAudit.lean").read_text(encoding="utf-8")
    audited = set(re.findall(r"^\s*#print axioms\s+([A-Za-z0-9_.']+)", audit_text, flags=re.MULTILINE))

    missing_audit = [thm for thm in public_theorems if thm not in audited]
    if missing_audit:
        raise RuntimeError(
            "Public theorems missing from CnLaw/AxiomAudit.lean:\n  " + "\n  ".join(missing_audit)
        )

    from build_skeleton import SEMANTIC_FAULTS  # noqa: E402

    missing_fault_decls = []
    for f in SEMANTIC_FAULTS:
        decl = f["lean_decl"]
        lfile = f["lean_file"]
        if lfile not in file_to_theorems or decl not in file_to_theorems[lfile]:
            missing_fault_decls.append(f"{decl} (expected in {lfile})")
    if missing_fault_decls:
        raise RuntimeError(
            "SEMANTIC_FAULTS declarations missing from declared Lean files:\n  "
            + "\n  ".join(missing_fault_decls)
        )
    print(
        f"Verified AxiomAudit.lean coverage ({len(public_theorems)} public theorems) "
        f"and {len(SEMANTIC_FAULTS)} SEMANTIC_FAULTS declarations."
    )


def verify_axiom_output_allowlist(audit_out: str) -> None:
    allowed_axioms = {"propext", "Classical.choice", "Quot.sound"}
    # Collapse multi-line "depends on axioms: [...]" blocks from Lean output
    for match in re.finditer(r"depends on axioms:\s*\[([^\]]*)\]", audit_out, flags=re.DOTALL):
        items = [x.strip() for x in match.group(1).split(",") if x.strip()]
        disallowed = [x for x in items if x not in allowed_axioms]
        if disallowed:
            raise RuntimeError(f"Disallowed axioms detected: {disallowed}")


def main() -> int:
    from tax_schedules import comprehensive_schedule_check

    verify_corpus_checksums()
    run_cmd([sys.executable, "-m", "unittest", "discover", "-s", "scripts/tests"])
    run_cmd([sys.executable, "scripts/build_skeleton.py", "--check"])
    run_cmd([sys.executable, "scripts/sync_contributors.py", "--check"])
    run_cmd([sys.executable, "-m", "unittest", "discover", "-s", "scripts", "-p", "test_*.py"])
    public_theorems, file_to_theorems = check_no_sorry_or_custom_axiom()
    verify_axiom_audit_and_fault_decls(public_theorems, file_to_theorems)
    run_cmd(lean_cmd("lake build"))
    corpus = (ROOT / "corpus" / "income_tax_law.md").read_text(encoding="utf-8")
    run_cmd(lean_cmd("lake env lean --stdin"), input_text=comprehensive_schedule_check(corpus))
    print("Verified both income-tax schedules and the Lean comprehensive-income formula.")
    run_cmd(lean_cmd("lake exe cnlaw-audit"))
    run_cmd(lean_cmd("lake env lean --run scripts/replay_judgments.lean"))
    audit_out = run_cmd(lean_cmd("lake env lean CnLaw/AxiomAudit.lean"))
    if "sorryAx" in audit_out:
        raise RuntimeError("Axiom audit detected sorryAx!")
    if "error:" in audit_out:
        raise RuntimeError("Axiom audit reported errors!")
    verify_axiom_output_allowlist(audit_out)
    print("\nALL VERIFICATION CHECKS PASSED SUCCESSFULLY.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
