# Measures proofs: statement of record

This commit holds `Measures.lean` as it was fixed on 15 December 2026: every definition of the
measures and 23 theorems about them, each proof left as `sorry`. The tag `statements-v1` marks
it. Later commits add the proofs and may not change any definition or theorem statement;
`tools/check_statements.py` enforces that, character for character.
