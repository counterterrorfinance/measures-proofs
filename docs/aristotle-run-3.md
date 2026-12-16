# What Aristotle's run 3 returned

Checked on 2026-12-16. Run 3 asked for properties 15, 16, 17, 19, 20, 21, 22 and 23 of
`rust/core/REQUIREMENTS.md`, as a continuation of project `67dd2972-1021-5c6f-adb3-75ca2a463f3b`.
It ran from 13:57 to 14:10 UTC and used 6.93 credits. It asked no question.

The summary, the properties table and the new formal statements (`spec/`) are in
`verification/aristotle/run-3/`.

## The table

All eight are Proved, each in `Spec/Properties15to23.lean`:

| Property | Statement |
|---|---|
| 15 | `wallet_flow` is the same for any reordering of the rows and of the events |
| 16 | `entry_flow` is the same for any reordering of the wallets |
| 17 | `excluded_count` is the same for any reordering of the rows (no bound needed) |
| 19 | the day count is negative exactly when the freeze came before the listing |
| 20 | the day count is the whole days from listing to freeze, rounded down, for any `u64` |
| 21 | the median is the same for any reordering of the values |
| 22 | the median is `None` exactly for no values; otherwise twice the middle value, or the sum of the two middle values |
| 23 | twice some value is at most the median, and twice some value is at least it |

## Sources and files

The four sources of `rust/core` came back with the same sha256. `Spec/Model.lean` and every
earlier `Spec` file are byte for byte those of run 2, so `Bridge.lean` applies unchanged. New:
`Spec/Properties15to23.lean`. Changed: `Spec/BUILD.md`. The `harness/` crate of run 2 is
unchanged and no code was added. The file has no `sorry`, `admit` or `axiom`.

## Assumptions

The same as runs 0 to 2: release build on x86-64 Linux, a program that started normally, objects
under 2^56 bytes, and results that hold if the call returns. The summary names one case of the
last: `median` copies its input, so on a failed allocation it may unwind; "otherwise it is
`Some(m)`" in property 22 describes calls that return. This is the open part of property 24.

## Against the requirements and the theorems

Read in full for 15, 20, 22 and 23: each is the contract of the function plus the statement of
the requirement on the exact models, with the hypotheses the requirement states and no others.
Property 15 also proves that the reordered input is within the bound. Property 20 holds for
every `u64` pair, as the requirement says, with no bound on the times. Property 22 also proves
that a sorted reordering exists and that the positions read are in the list, so its condition
on `s` is never empty. The model-level forms are proved from `Measures.lean` through
`Bridge.lean`.
