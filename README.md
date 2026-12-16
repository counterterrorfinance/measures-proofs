# Measures proofs

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25308317.svg)](https://doi.org/10.5281/zenodo.25308317)

Machine-checked proofs of the wallet measures of Counter Terror Finance Labs, method 1.1.0.

The measures say, for a wallet or a group of linked wallets, what came in, what went out before
and after a listing time, what share of it left before the freeze, what went to cash-out
services, and how many days passed from listing to freeze. This repository states them
formally and proves what they guarantee, so that anyone can check the guarantees without
trusting the lab.

## What is proved

**In Lean (all 23 theorems, proved and checked here).** `Measures.lean` defines every measure
and states 23 theorems about them: the splits add up, a share is never above 1, an entry's
figures agree with its wallets' figures, the order of the input never changes a result, cash-out
never passes the outflow outside the cluster, and the day count and the median are what they
say. All 23 are proved. Each depends only on Lean's three standard axioms (`propext`,
`Classical.choice`, `Quot.sound`): no `sorry`, no new axiom, no `native_decide`.
`docs/lean-proofs.md` has one line per theorem with its hypotheses in plain words.

**The statements were fixed before the proofs.** The tag `statements-v1` holds `Measures.lean`
with every proof left as `sorry`, as fixed on 15 December 2026. The check below fails if any
definition or statement differs from the tag by one character, and it also compares the full
types Lean reads for the 23 theorems at the tag and now.

**The bridge: Aristotle's model is the specification (proved here).** Aristotle proves that
each Rust function returns exactly the value of a model function in `Spec/Model.lean`, which it
writes and returns. `Bridge.lean` proves, in Lean, that every model function equals its
`Measures.lean` counterpart on the same input (with the hypothesis that amounts are below 2^127
where the model clamps, which the 2^112 bound gives), and derives the model-level form of all 23
theorems from the theorems of `Measures.lean`. `Spec/Model.lean` is byte for byte the file
Aristotle returned. So the link between what Aristotle verified and the specification is checked
by Lean's kernel; no one's reading is needed for it. `docs/bridge.md` lists every bridge theorem.

**In Rust (verified property by property).** `rust/core` is the same measures in Rust, one
function per Lean definition, with no dependency, no `unsafe` and no float.
`rust/core/REQUIREMENTS.md` states 25 properties: the 23 theorems in plain words, plus "no
panic, no overflow within the bound" (property 24) and "no result depends on the order of the
rows" (property 25). Aristotle, a formal verification service run by Harmonic, verified them in
six runs. Properties 1 to 23 and 25 are proved as written. Of property 24, no panic is proved
for every function but the two medians, and exact results within the bound for every function.
One part was refuted as first worded and proved once the wording was corrected (run 5). Two
parts are unresolved: that every call returns, and that the two medians cannot panic when
memory allocation fails. `verification/aristotle/`
holds what each run returned, and `docs/aristotle-run-<n>.md` reads each run against the
requirements. The project itself is open to view and download on Aristotle, with every property, its status and
the log of each run: https://aristotle.harmonic.fun/projects/67dd2972-1021-5c6f-adb3-75ca2a463f3b

| Run | Properties | Result |
|---|---|---|
| 0 | 1 and 24 | Property 1 proved. Property 24: no panic and exact results proved for the 51 functions without a closure; exactness of `sum_nat` and `sum_int` with any closure refuted (the wording, since changed, did not bound what the closure returns); termination and no panic for the two medians unresolved. |
| 1 | 9, 11, 12, 13, 14 | All five proved as written (`docs/aristotle-run-1.md`). |
| 2 | 2 to 8, 10, 18 | All nine proved as written (`docs/aristotle-run-2.md`). For the closures of properties 3, 4, 6 and 7, Aristotle added a crate that calls the unchanged code with exactly those closures (`verification/aristotle/run-2/harness`). |
| 3 | 15 to 17, 19 to 23 | All eight proved as written (`docs/aristotle-run-3.md`). |
| 4 | 25 | Proved for all twenty functions it names (`docs/aristotle-run-4.md`). Six of them hold with no bound at all. |
| 5 | 24, `sum_nat` and `sum_int`, corrected wording | Both proved, for any input (`docs/aristotle-run-5.md`). |

## How the three versions are tied

The measures exist three times: the lab's engine (Python, kept private), the Lean specification,
and the Rust port.

- **Lean and the engine, by test.** 15,000 generated cases, 3,712,121 values compared, 0
  different. The comparison caught each of 33 deliberately wrong copies of the specification.
  `docs/testing-against-the-engine.md`.
- **Rust and the engine, by test.** The same cases, 0 different; 41 of 42 wrong copies caught
  (the 42nd is caught by a harness test). `docs/rust-port.md`.
- **Rust and its properties, by proof.** Aristotle's runs, above.
- **Aristotle's model and the specification, by proof.** `Bridge.lean`.
- **Lean, by proof.** The 23 theorems.

Only the Lean theorems, the bridge and the Aristotle results are proofs. The ties to the engine are tests:
they show agreement on the cases tried and nothing for other inputs.

## Check it yourself

You need git, [elan](https://github.com/leanprover/elan) and Python 3.9 or later, on Linux or
macOS. The Lean version (v4.36.0) and Mathlib (v4.36.0) are pinned in this repository.

    git clone https://github.com/counterterrorfinance/measures-proofs
    cd measures-proofs
    lake exe cache get        # Mathlib's published build, about 5 GB
    python3 scripts/check.py

It runs six checks: the statements against the tag, `lake build` with no error and no sorry,
the axioms of each theorem, the full types at the tag and now, a replay of the whole module
through Lean's kernel with `leanchecker`, and the bridge (the model file is the one returned,
it builds, and every bridge declaration rests on the three standard axioms only). The automatic build of this repository runs the same
script on every push.

The Rust port: `cd rust/harness && cargo test --release` (Rust 1.100.1, pinned).

## What this does not cover

- The tests against the engine cover only the cases generated.
- The proofs are about the definitions. Whether real data is well formed, and whether a real
  entry meets the cluster condition of theorem 10, are questions about data.
- Left out of the specification on purpose: the window and first block of a wallet, the float
  a share is written as, withheld assets, how rows are built from the chain, and the checks of
  the export.
- Mathlib is trusted as published; `leanchecker` replays this module only.
- Aristotle's proofs are checked on Harmonic's side. It returns the formal statements and keeps the
  proof source, so those proofs cannot be rebuilt from this repository. The project page above
  shows the same results as Harmonic records them.

## Layout

| Path | What it is |
|---|---|
| `Measures.lean` | The specification and the 23 proved theorems. |
| `CaseFigures.lean` | A program that prints every figure of the specification for cases given as JSON lines; used for the comparison with the engine. |
| `scripts/check.py` | The six checks. |
| `Spec/Model.lean`, `Bridge.lean` | Aristotle's model as returned, and the proof that it equals the specification. |
| `tools/check_statements.py` | The statement check against the tag, with its tests. |
| `rust/core` | The Rust port and `REQUIREMENTS.md`. |
| `rust/harness` | Reads cases, prints figures, and holds the Rust tests. |
| `verification/aristotle/` | What each Aristotle run returned. |
| `docs/` | Working records of each step. |

## Licence

Apache License 2.0, see `LICENSE`. Copyright 2026 Counter Terror Finance Labs.

Aristotle is a service of Harmonic. This repository is not affiliated with or endorsed by
Harmonic; the files under `verification/aristotle/` are the lab's results from its runs.

## Cite

Counter Terror Finance Labs. Measures proofs: machine-checked proofs of the wallet measures, method 1.1.0. Zenodo. https://doi.org/10.5281/zenodo.25308317

That DOI always points to the latest release. Release v1.0.0 has its own DOI, https://doi.org/10.5281/zenodo.25308318.
