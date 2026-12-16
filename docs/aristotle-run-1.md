# What Aristotle's run 1 returned

Checked on 2026-12-16. Run 1 asked for properties 9, 11, 12, 13 and 14 of
`rust/core/REQUIREMENTS.md`, as a continuation of project `67dd2972-1021-5c6f-adb3-75ca2a463f3b`.
It ran from 12:16 to 12:27 UTC and used 9.99 credits. It asked no question.

The summary, the properties table, the new formal statements (`spec/`) and the reproducer are
in `verification/aristotle/run-1/`.

## The table

| Property | Status | Formal statement |
|---|---|---|
| 9, `out_before <= total_out` | Proved | `spec/Properties9to14.lean`, `property9_spec` |
| 11, entry out before listing at most the entry outflow | Proved | `property11_spec` |
| 12, entry out before freeze at most the entry outflow | Proved | `property12_spec` |
| 13, property 10 fails without the cluster condition | Proved | `property13_spec`, with the input of the requirements and its figures 0, 1 and 101 |
| 14, share bounds | Proved | `property14_spec` |

## Sources and files

The four sources came back with the same sha256 as `rust/core`. Every file of `Spec/` that run 0
returned came back byte for byte the same; `spec/Properties9to14.lean` is new and `Spec/BUILD.md`
lists it. A second reproducer, `reproducers/property13_input`, runs the crate on the input of
property 13 (a test, outside the proof).

## Assumptions

The same as run 0 for functions without an outside closure: release build on x86-64 Linux,
objects under 2^56 bytes, a program that started normally, and results that hold if the call
returns. No new assumption. No outside closure is involved in these five.

## Against the requirements and the theorems

Each `propertyN_spec` is the contracts of the functions the property names, and the inequality of
the requirement on the exact models, binder for binder, with the hypotheses the requirement
states (property 9 uses `RowsWithinBound`, the rows-only form of the bound, as the requirement
says for rows passed with no events).

The tie between the models and `Measures.lean` is no longer by reading: `Bridge.lean` proves every model function equal to its `Measures`
counterpart on encoded input, and proves the model-level form of all 23 theorems from the
`Measures` theorems. `docs/bridge.md` has the details. Property 13 is computed on the model by
`decide` and moved to `Measures`, since an existence theorem gives no witness to take out.
