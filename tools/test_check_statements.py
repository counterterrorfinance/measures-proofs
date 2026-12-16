"""Tests of tools/check_statements.py: it passes the working file and fails each kind of change
it exists to catch. Each test works on a changed copy in a temporary folder; the repository's
Measures.lean is only read.

    python -m pytest tools\\test_check_statements.py -q
"""
from __future__ import annotations

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_statements as cs  # noqa: E402

REAL = (cs.ROOT / cs.FILE).read_bytes().decode("utf-8").replace("\r\n", "\n")
TAG_TEXT = cs.tag_text()


def run(text: str, tmp_path, monkeypatch, capsys) -> tuple[int, str]:
    (tmp_path / cs.FILE).write_bytes(text.encode("utf-8"))
    monkeypatch.setattr(cs, "ROOT", tmp_path)
    monkeypatch.setattr(cs, "tag_text", lambda: TAG_TEXT)
    code = cs.main()
    return code, capsys.readouterr().out


def change(old: str, new: str, text: str = REAL) -> str:
    assert text.count(old) == 1, f"{old!r} found {text.count(old)} times"
    return text.replace(old, new)


def test_the_working_file_passes(tmp_path, monkeypatch, capsys):
    code, out = run(REAL, tmp_path, monkeypatch, capsys)
    assert code == 0, out
    assert "all 23 statements are unchanged" in out


def test_the_tagged_file_passes_and_counts_its_sorries(tmp_path, monkeypatch, capsys):
    code, out = run(TAG_TEXT, tmp_path, monkeypatch, capsys)
    assert code == 0, out
    assert "Sorries left: 23." in out


def test_one_character_of_a_statement(tmp_path, monkeypatch, capsys):
    text = change("    outBefore a limit ts + outFrom a limit ts = totalOut a ts := by",
                  "    outBefore a limit ts + outFrom a limit ts ≤ totalOut a ts := by")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and "outBefore_add_outFrom" in out


def test_a_hypothesis_added_to_a_statement(tmp_path, monkeypatch, capsys):
    text = change("theorem outBefore_le_totalOut (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) :",
                  "theorem outBefore_le_totalOut (a : Asset) (limit : ℕ) (ts : List (Transfer Addr))\n"
                  "    (h : ts = []) :")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and "outBefore_le_totalOut" in out


def test_a_definition_changed(tmp_path, monkeypatch, capsys):
    text = change("  total (fun t => isCounted a t && isOut t && decide (limit ≤ t.time)) ts",
                  "  total (fun t => isCounted a t && isOut t && decide (limit < t.time)) ts")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and "above 'section Theorems' differs" in out


def test_a_statement_removed(tmp_path, monkeypatch, capsys):
    start = REAL.index("theorem excludedCount_perm")
    end = REAL.index("/-! ## 5. Cash-out never passes")
    code, out = run(REAL[:start] + REAL[end:], tmp_path, monkeypatch, capsys)
    assert code == 1 and "excludedCount_perm" in out


def test_a_statement_declared_twice(tmp_path, monkeypatch, capsys):
    text = change("\nend Theorems\n",
                  "\ntheorem outBefore_le_totalOut : True := by\n  trivial\n\nend Theorems\n")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and "declared 2 times" in out


@pytest.mark.parametrize("line", [
    "variable (hfalse : False)",
    "omit [DecidableEq Addr] in",
    "open Classical in",
    "attribute [local simp] total",
    "def total := 0",
    "local notation \"totalOut\" => totalIn",
    "set_option maxRecDepth 10000 in",
    "private theorem extra : True := trivial",
    "instance : Inhabited Nat := ⟨0⟩",
])
def test_a_line_that_could_change_a_meaning(line, tmp_path, monkeypatch, capsys):
    text = change("/-! ## 1. The listing split adds up -/\n",
                  line + "\n\n/-! ## 1. The listing split adds up -/\n")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and "starts with something other than a theorem" in out


@pytest.mark.parametrize("word", ["admit", "native_decide"])
def test_a_banned_tactic(word, tmp_path, monkeypatch, capsys):
    text = change("  have h := outBefore_add_outFrom a limit ts\n  omega", "  " + word)
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and f"banned word '{word}'" in out


def test_a_new_axiom(tmp_path, monkeypatch, capsys):
    text = change("\nend Theorems\n", "\naxiom easy : False\n\nend Theorems\n")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 1 and "banned word 'axiom'" in out


def test_a_sorry_left_is_counted_and_does_not_fail(tmp_path, monkeypatch, capsys):
    text = change("  have h := outBefore_add_outFrom a limit ts\n  omega", "  sorry")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 0 and "Sorries left: 1." in out


def test_the_words_inside_a_comment_do_not_count(tmp_path, monkeypatch, capsys):
    text = change("/-! ## 1. The listing split adds up -/\n",
                  "/-! ## 1. The listing split adds up -/\n\n"
                  "/- no axiom, no sorry and no native_decide here\nvariable (x : Nat)\n-/\n"
                  "-- admit is not used\n")
    code, out = run(text, tmp_path, monkeypatch, capsys)
    assert code == 0 and "Sorries left: 0." in out


def test_a_second_section_line(tmp_path, monkeypatch, capsys):
    text = change("\nend Theorems\n", "\nend Theorems\n\nsection Theorems\n\nend Theorems\n")
    with pytest.raises(SystemExit) as stop:
        run(text, tmp_path, monkeypatch, capsys)
    assert "expected 1" in str(stop.value)
