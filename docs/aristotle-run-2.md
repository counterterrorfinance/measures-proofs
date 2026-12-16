# What Aristotle's run 2 returned

Checked on 2026-12-16. Run 2 asked for properties 2, 3, 4, 5, 6, 7, 8, 10 and 18 of
`rust/core/REQUIREMENTS.md`, as a continuation of project `67dd2972-1021-5c6f-adb3-75ca2a463f3b`.
It ran from 13:03 to 13:55 UTC and used 52.51 credits. It asked no question.

The summary, the properties table, the new and changed formal statements (`spec/`) and the
added crate (`harness/`) are in `verification/aristotle/run-2/`.

## The table

All nine are Proved, each in `Spec/Properties2to18.lean`:

| Property | Statement |
|---|---|
| 2 | `out_after_listing == out_from` at the listing time |
| 3 | the balance now splits at the listing time |
| 4 | inflow is inflow from the cluster plus inflow from outside |
| 5 | outflow is outflow to the cluster plus outflow outside |
| 6 | entry inflow plus the wallets' intra inflow is the wallets' inflow |
| 7 | the same for outflow |
| 8 | counted outflow at most what entered, with the four hypotheses |
| 10 | entry outflow at most what entered from outside, with the five hypotheses |
| 18 | cash-out of distinct services at most the outflow outside the cluster |

## Sources and files

The four sources of `rust/core` came back with the same sha256. `Spec/Model.lean` is byte for
byte the file of runs 0 and 1, so `Bridge.lean` applies unchanged. New: `Spec/Properties2to18.lean`
and `Spec/ContractsHarness.lean`. Changed: `Spec/Rust.lean` (regenerated with the names of the
new calls) and `Spec/BUILD.md`.

**A crate was added.** To verify `net`, `destroyed_where`, `total` and `sum_nat` with exactly the
closures written in properties 3, 4, 6 and 7, Aristotle added a crate `harness/` that calls the
unchanged `measures_core` through its public API, seven functions, one call each. I read every
closure against `REQUIREMENTS.md`: each is the closure the property writes. Aristotle's
documentation says it may add such a crate. Its summary says the
code verified from this run on is `measures_core` built as a dependency of that crate, the only
difference being the source path in panic locations, and that it checked every earlier result
again against this build: all still hold, with no statement changed.

## Assumptions

The same four as runs 0 and 1: release build on x86-64 Linux, objects under 2^56 bytes, a program
that started normally, and results that hold if the call returns. No new assumption.

## Against the requirements and the theorems

Read for 3, 8 and 18 in full and for the others by their summary lines: each `propertyN_spec` is
the contracts of the functions named plus the equation or inequality of the requirement on the
exact models, with the hypotheses the requirement states and no others (18 keeps
`services.Nodup`). The model-level forms of these statements are proved from `Measures.lean`
through `Bridge.lean` (`Bridge.property2` to `Bridge.property10`, `Bridge.property18`).
