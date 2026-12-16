# What Aristotle's run 4 returned

Checked on 2026-12-16. Run 4 asked for property 25 of `rust/core/REQUIREMENTS.md`, for all
twenty functions it names, as a continuation of project `67dd2972-1021-5c6f-adb3-75ca2a463f3b`.
It ran from 14:12 to 14:21 UTC and used 5.63 credits. It asked no question.

The summary, the properties table and the new formal statements (`spec/`) are in
`verification/aristotle/run-4/`.

## The table

All twenty are Proved, one statement a function, in `Spec/Property25.lean`: `entry_flow`,
`entry_median_days`, `frozen_wallets`, `any_frozen`, `freeze_time`, `days_listing_to_freeze`,
`cash_out_amount`, `cash_out_share`, `outside_out`, `entered`, `total_in`, `total_out`,
`out_before`, `out_from`, `in_after_listing`, `intra_in`, `intra_out`, `balance_now`,
`balance_at`, `has_flow`.

| Functions | Bound used |
|---|---|
| `entry_flow` | `ws` within the bound |
| the eleven row functions from `cash_out_amount` to `intra_out` | `ts` within the bound |
| `balance_now`, `balance_at` | `ts` and `evs` within the bound |
| `entry_median_days`, `frozen_wallets`, `any_frozen`, `freeze_time`, `days_listing_to_freeze`, `has_flow` | none: they hold for every input |

The last row says more than the requirement, which asks for the bound throughout. Where a bound
is used, the statement also proves that the reordered input is within it.

## Sources and files

The four sources of `rust/core` and the `harness/` crate of run 2 came back with the same
sha256. `Spec/Model.lean` and every earlier `Spec` file are byte for byte those of run 3, so
`Bridge.lean` applies unchanged. New: `Spec/Property25.lean`. Changed: `Spec/BUILD.md`. The
file has no `sorry`, `admit` or `axiom`.

## "Reordered wallets"

Aristotle wrote the hypothesis on `ws2` as `WalletsReordered ws ws2`: there is a reordering `ws1`
of `ws`, and `ws2` matches `ws1` wallet by wallet with the same listing time and with the rows
and the events each reordered. `WalletInput` in `Spec/Model.lean` has exactly three fields
(`transfers`, `listing`, `events`), so this is the requirement's wording in full: wallets
reordered, then rows and events inside each wallet, each wallet keeping its listing time.

## Assumptions

The same as runs 0 to 3: a program that started normally, objects under 2^56 bytes, and results
that hold if the call returns. `entry_median_days` may unwind on a failed allocation when a
wallet has a freeze time, so its equation describes calls that return; the other 19 are proved
never to unwind. No new assumption.

## Against the requirements

Read in full for `entry_flow`, `entry_median_days` and `balance_now`: each is the contract of the
function plus the equation of the requirement on the exact models, with the requirement's
hypotheses or fewer. Property 25 has no Lean theorem in `Measures.lean`, so `Bridge.lean` does
not reach it; for `entry_flow` it says more than theorem 16, which reorders the wallets only.
