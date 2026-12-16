"""Fail unless Measures.lean still says what it said at tag statements-v1.

Run before every commit of step 5:

    python tools\\check_statements.py

It compares the working file with the file at the tag, character for character, in two parts.

1. Everything above the line "section Theorems" (all the definitions).
2. Every theorem statement of the tag, from the word "theorem" to its ":= by".
   Each must appear once, unchanged, at the start of a line, in the same order.

It also refuses anything in the Theorems section that could change what a statement means
without touching its text: only theorems (helpers included), comments and the section's own
opening and closing lines may start a line there. And it refuses the words the step bans
outright: admit, axiom, native_decide. It counts the sorries left and prints the number
(leaving one is allowed by the step, so that alone does not fail the check).

Exit code 0 when the file passes, 1 when it does not.
"""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TAG = "statements-v1"
FILE = "Measures.lean"
MARK = "section Theorems"
EXPECTED = 23

STATEMENT = re.compile(r"^theorem (\S+)[\s\S]*?:= by$", re.M)

# What may start a line (column 0) inside the Theorems section.
ALLOWED_STARTS = (
    "theorem ",
    "/--",
    "/-!",
    "-/",
    "--",
    "section Theorems",
    "end Theorems",
    "end Measures",
)
VARIABLE_LINE = "variable {Addr : Type} [DecidableEq Addr]"
BANNED_WORDS = ("admit", "axiom", "native_decide")


def tag_text() -> str:
    out = subprocess.run(
        ["git", "show", f"{TAG}:{FILE}"], cwd=ROOT, capture_output=True, check=True
    )
    return out.stdout.decode("utf-8").replace("\r\n", "\n")


def split(text: str, what: str) -> tuple[str, str]:
    lines = text.split("\n")
    hits = [i for i, line in enumerate(lines) if line == MARK]
    if len(hits) != 1:
        raise SystemExit(f"FAIL: {what} has {len(hits)} lines reading '{MARK}', expected 1")
    cut = hits[0]
    return "\n".join(lines[:cut]) + "\n", "\n".join(lines[cut:])


def strip_comments(text: str) -> str:
    """Drop block comments (nested) and line comments, keeping the line structure."""
    out, depth, i = [], 0, 0
    while i < len(text):
        two = text[i : i + 2]
        if two == "/-":
            depth += 1
            i += 2
        elif two == "-/" and depth:
            depth -= 1
            i += 2
        elif depth:
            out.append("\n" if text[i] == "\n" else " ")
            i += 1
        elif two == "--":
            while i < len(text) and text[i] != "\n":
                i += 1
        else:
            out.append(text[i])
            i += 1
    return "".join(out)


def main() -> int:
    old = tag_text()
    new = (ROOT / FILE).read_bytes().decode("utf-8").replace("\r\n", "\n")
    problems: list[str] = []

    old_head, old_tail = split(old, f"the file at {TAG}")
    new_head, new_tail = split(new, "the working file")

    # 1. The definitions.
    if old_head != new_head:
        a, b = old_head.split("\n"), new_head.split("\n")
        where = next((i for i, (x, y) in enumerate(zip(a, b)) if x != y), min(len(a), len(b)))
        problems.append(f"the text above '{MARK}' differs from the tag, first at line {where + 1}")

    # 2. The statements.
    statements = [(m.group(1), m.group(0)) for m in STATEMENT.finditer(old_tail)]
    if len(statements) != EXPECTED:
        problems.append(f"the tag holds {len(statements)} theorem statements, expected {EXPECTED}")
    for name, text in statements:
        if not old_tail[old_tail.index(text) + len(text) :].startswith("\n  sorry\n"):
            problems.append(f"{name}: at the tag the statement is not followed by a lone sorry")

    position = 0
    for name, text in statements:
        count = new_tail.count("\n" + text + "\n")
        if count != 1:
            problems.append(f"{name}: statement found {count} times unchanged, expected 1")
            continue
        at = new_tail.index("\n" + text + "\n")
        if at < position:
            problems.append(f"{name}: statement is out of the tag's order")
        position = at
        declared = len(re.findall(rf"^theorem {re.escape(name)}(?=[\s(\[{{:])", new_tail, re.M))
        if declared != 1:
            problems.append(f"{name}: declared {declared} times, expected 1")

    # 3. Nothing else that could change a statement's meaning.
    bare = strip_comments(new_tail)
    variable_lines = 0
    for number, line in enumerate(bare.split("\n"), 1):
        if not line or line[0] in " \t":
            continue
        if line == VARIABLE_LINE:
            variable_lines += 1
            continue
        if not line.startswith(ALLOWED_STARTS):
            problems.append(
                f"line {number} of the Theorems section starts with something other than a "
                f"theorem: {line[:60]!r}"
            )
    if variable_lines != 1:
        problems.append(f"the section's variable line appears {variable_lines} times, expected 1")
    old_bare = strip_comments(old_tail)
    if old_bare.count(VARIABLE_LINE) != 1:
        problems.append("the tag's Theorems section does not hold the expected variable line once")

    # 4. The banned words, anywhere in the file outside comments.
    whole = strip_comments(new)
    for word in BANNED_WORDS:
        n = len(re.findall(rf"(?<![A-Za-z0-9_.']){word}(?![A-Za-z0-9_'])", whole))
        if n:
            problems.append(f"the banned word '{word}' appears {n} times outside comments")

    sorries = len(re.findall(r"(?<![A-Za-z0-9_.'])sorry(?![A-Za-z0-9_'])", whole))
    helpers = len(re.findall(r"^theorem ", bare, re.M)) - len(statements)

    if problems:
        print(f"FAIL: {FILE} against tag {TAG}")
        for p in problems:
            print("  " + p)
        return 1
    print(
        f"OK: {FILE} matches tag {TAG}: the definitions are unchanged and all "
        f"{len(statements)} statements are unchanged. Helper theorems: {helpers}. "
        f"Sorries left: {sorries}."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
