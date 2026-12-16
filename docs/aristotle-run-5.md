# What Aristotle's run 5 returned

Checked on 2026-12-16. Run 5 asked for one part of property 24 of `rust/core/REQUIREMENTS.md`:
the second half (no overflow within the bound, every result exact) for `sum_nat` and `sum_int`,
under the corrected wording, as a continuation of project `67dd2972-1021-5c6f-adb3-75ca2a463f3b`.
It ran from 16:25 to 16:38 UTC and used 8.00 credits. It asked no question.

The summary and the properties table of the run are in `verification/aristotle/run-5/`.

## Why this part was sent again

Run 0 refuted this part as first worded. That wording asked for exact results from `sum_nat` and
`sum_int` with any closure, and put no limit on what the closure returns: two empty wallets and a
closure returning `u128::MAX` (or `i128::MAX`) make the saturating sum reach its limit. The code
saturates by design, so the fault was the wording. The requirement now has two added hypotheses:
for `sum_nat(ws, f)`, the values `f(w)` add up to less than `u128::MAX`; for `sum_int(ws, f)`,
taken in the order of `ws`, every partial sum of the values `f(w)` is greater than `i128::MIN` and
less than `i128::MAX`.

## The table

| Part | Status | Formal statement returned |
|---|---|---|
| 24, exact within the bound: `sum_nat`, corrected wording | Proved | none: prose in the properties table |
| 24, exact within the bound: `sum_int`, corrected wording | Proved | none: prose in the properties table |

The row of run 0 for the first wording stays Refuted in the project, as a record of that wording.

Read against the requirement, the hypotheses and the statement are those written. Two points go
further: both results hold for any `ws`, within the bound or not; and "the values `f(w)`" is read
as the values the closure returned during the call, since a closure may answer differently from
call to call. Aristotle also showed that the premises are met by the closures inside
`entry_total_in` and `entry_balance_now` and by a call with no wallets, so the results are not
empty.

## Assumptions

The same as run 0 accepted for the closure functions; nothing was added:

1. Closures that change interior-mutable state stored inside the closure value itself are not
   covered.
2. The standard slice iteration behaves as documented.
3. The calling program's build is well formed, with the same layouts and statically dispatched
   calls for this crate's types and the standard types as this crate's own build.
4. The results describe the value a call returns, if it returns.

## Sources and files

The four sources of `rust/core` came back with the same sha256 as sent, and every returned file
is byte for byte the one of run 4. `Spec/Model.lean` is unchanged, so `Bridge.lean` applies as
before. Like run 0's results for `total`, `count_rows`, `net` and `destroyed_where`, these two
are prose in the properties table with no Lean statement, and are checked on Harmonic's side
only.

## Where property 24 stands

Proved: no panic for every public function except the two medians; exact results within the
bound for every public function, the six that take a closure included. Unresolved: that every
call returns, and that `median` and `entry_median_days` cannot panic when allocation fails.
