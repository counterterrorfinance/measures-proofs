# The 23 theorems, proved in Lean

Date: 15 December 2026. Lean v4.36.0 with Mathlib v4.36.0.

## Result

**23 of 23 theorems are proved. None is open. No sorry is left.**

- `lake build`: exit 0, 0 errors, 0 sorries.
- No statement and no definition changed. No statement was found false.
- Not used anywhere: `sorry`, `admit`, a new axiom, `native_decide`.
- Every one of the 23 depends only on `propext`, `Classical.choice` and `Quot.sound`.

## How it was checked

One command runs all of it:

    python3 scripts/check.py

| Check | What it shows | Result |
|---|---|---|
| 1. The text (`tools/check_statements.py`) | Everything above `section Theorems`, and each of the 23 statements up to its `:= by`, is the same as at tag `statements-v1`, character for character. Nothing but theorems and comments starts a line in the Theorems section. The banned words are absent. | pass |
| 2. The build | `lake build`. | exit 0, 0 errors, 0 sorries |
| 3. The axioms | `#print axioms` for each of the 23. A hidden sorry would show as `sorryAx`. | 23 printed, all within the three allowed |
| 4. The meaning | The file at the tag is built in a scratch folder. Lean prints the full type of each of the 23 theorems, every instance and implicit argument written out, from that build and from this one. | 23 types, 13,078 characters, the same text |
| 5. The replay | `leanchecker`, which comes with the pinned Lean, sends every declaration of the built module through the kernel once more. | exit 0 |

The statement check has its own tests, `tools/test_check_statements.py`: 22 passed. They show
that it fails on a changed statement, an added hypothesis, a changed definition, a removed or
doubled statement, a line that could change a meaning (`variable`, `omit`, `open`, `attribute`,
`def`, `notation`, `set_option`, `instance`), `admit`, `native_decide` and a new axiom, and that
it counts a sorry.

The 11 statement tests against the engine were run again: 11 passed. The engine and those
tests are not part of this repository (see `docs/testing-against-the-engine.md`).

## The 23 theorems

"None" under hypotheses means the theorem holds for every asset, every list of rows, every
cluster and every time.

| No. | Theorem | State | Axioms printed | Hypotheses in plain words |
|---|---|---|---|---|
| 1 | `outBefore_add_outFrom` | proved | propext, Quot.sound | None. |
| 2 | `outAfterListing_eq_outFrom` | proved | propext, Quot.sound | None. |
| 3 | `balanceNow_eq_balanceAt_add` | proved | propext, Classical.choice, Quot.sound | The listing time is at or before the cutoff. |
| 4 | `totalIn_eq_intra_add_outside` | proved | propext, Classical.choice, Quot.sound | None. |
| 5 | `totalOut_eq_intra_add_outside` | proved | propext, Classical.choice, Quot.sound | None. |
| 6 | `entryTotalIn_add_intra` | proved | propext, Classical.choice, Quot.sound | None. |
| 7 | `entryTotalOut_add_intra` | proved | propext, Classical.choice, Quot.sound | None. |
| 8 | `totalOut_le_entered` | proved | propext, Classical.choice, Quot.sound | The asset is other than spam. Every row is well formed. The balance now is 0 or more. |
| 9 | `outBefore_le_totalOut` | proved | propext, Quot.sound | None. |
| 10 | `entryTotalOut_le_entryEntered` | proved | propext, Classical.choice, Quot.sound | The asset is other than spam. Every row of every wallet is well formed. Over all transfer rows of the asset, exclusions included, the wallets received no more from the cluster than they sent to it. The wallets' balances now add up to 0 or more. |
| 11 | `entryOutBefore_le_entryTotalOut` | proved | propext, Classical.choice, Quot.sound | None. |
| 12 | `entryOutBeforeFreeze_le_entryTotalOut` | proved | propext, Classical.choice, Quot.sound | None. |
| 13 | `entry_bound_needs_cluster_condition` | proved | propext, Classical.choice, Quot.sound | None. It is a witness: see below. |
| 14 | `share_bounds` | proved | propext, Classical.choice, Quot.sound | The whole is above 0. The part is at most the whole. |
| 15 | `walletFlow_perm` | proved | propext, Classical.choice, Quot.sound | The second list of rows holds the same rows in another order. The same for the events. |
| 16 | `entryFlow_perm` | proved | propext, Classical.choice, Quot.sound | The second list of wallets holds the same wallets in another order. |
| 17 | `excludedCount_perm` | proved | propext, Quot.sound | The second list of rows holds the same rows in another order. |
| 18 | `cashOut_sum_le_outsideOut` | proved | propext, Classical.choice, Quot.sound | The list of services names no service twice. |
| 19 | `daysBetween_neg_iff` | proved | propext, Classical.choice, Quot.sound | None. |
| 20 | `daysBetween_floor` | proved | propext, Classical.choice, Quot.sound | None. |
| 21 | `median_perm` | proved | propext, Classical.choice, Quot.sound | The second list holds the same values in another order. |
| 22 | `median_two_mul_int` | proved | propext, Classical.choice, Quot.sound | The median exists, so the list has at least one value. |
| 23 | `median_between` | proved | propext, Classical.choice, Quot.sound | The median exists, so the list has at least one value. |

A row is well formed (`WellFormed`) when three things hold: only a row of the spam asset is
excluded as spam; a row that is other than a transfer is TRX and names no counterparty; a row
in is a transfer, a reward or an unstake.

## How the proofs go

All proofs are in `Measures.lean`, in the Theorems section, with 36 helper lemmas placed before
theorem 1. A helper file `Lemmas.lean` was not possible: it would need the definitions, and
`Measures.lean` could then import it only by changing its first line.

- **Splits (1, 2, 4, 5, 9).** One helper, `sum_filter_split`: a filtered sum splits in two when
  its filter splits in two parts that never overlap. The listing split uses "before the limit"
  against "at the limit or later"; the cluster split uses "counterparty in the cluster" against
  the opposite.
- **Balance (3).** The same helper, used three times: on the rows, on the destroy events (this
  is where the listing time at or before the cutoff is needed), and with the fact that the
  destroyed term of a sum is the sum of the destroyed terms.
- **Tables (6, 7, 11, 12).** The wallet facts, added up wallet by wallet.
- **Wallet bound (8).** Helper `row_bound` checks every shape of row, 360 cases: for a well
  formed row of an asset other than spam, what the row adds to the balance is at most what it
  adds to the entered value less what it adds to the counted outflow. Added up over the rows:
  the net of the rows plus the counted outflow is at most the entered value. The destroyed
  term only lowers the balance, so a balance of 0 or more gives the bound.
- **Entry bound (10).** Helper `row_bound_entry`, 720 cases, keeps the rows to and from the
  cluster apart. Added up over rows and wallets (`entry_bound_aux`): balances now, plus
  outflow outside the cluster, plus all transfers paid out to the cluster, is at most what
  entered from outside, plus all transfers paid in by the cluster. With the cluster condition
  and a balance of 0 or more, the bound follows.
- **Witness (13).** Cluster: the one address 7. One wallet, three USDT transfer rows with no
  exclusion: 1 in from address 5, 100 in from address 7, 101 out to address 6. No event,
  cutoff 0. The rows are well formed, the balance is 0, 1 entered from outside and 101 went
  out. Lean computes this by `decide`, inside the kernel.
- **Share (14).** Helper `roundHalfEven_spec`: the rounding returns the whole number below its
  input or the one above, and never moves more than one half. The rest is arithmetic on
  fractions.
- **Order (15, 16, 17, 21).** A filter, a map, a sum, a length, "any" and the least value of a
  list do not depend on the order. For the median: two lists with the same values sort to the
  same list (`sorted_eq_of_perm`).
- **Cash-out (18).** By induction on the list of services (`cashOut_any_bound`): the items of
  different services cover rows that never overlap, because a counterparty has one label.
- **Days (19, 20).** The day count is whole division by 86,400,000, which rounds down for a
  divisor above 0. Lean's `omega` does the rest.
- **Median (22, 23).** Helper `median_cases`: a median is a value of the list, or half the sum
  of two values of the list.

## Notes

1. **Nothing refuted, nothing changed.** Every hypothesis in theorems 3, 8, 10, 14 and 18 is
   used by its proof. That each one is needed is not proved; theorem 13 does that for the
   cluster condition only.
2. **Order of rows inside an entry.** Theorem 16 is about the order of the wallets. Theorem 15
   is about the order of the rows of one wallet's own flow. No statement among the 23 says
   that an entry flow stays the same when the rows inside one of its wallets are reordered.
   The helper lemmas here would prove it. The Rust port asks for "result independent of input
   row order" as an extra property (property 25 of `rust/core/REQUIREMENTS.md`); the same in Lean for an entry
   would be a 24th statement. None has been added.
3. **An unused assumption.** Some statements, and 13 helper lemmas, take the assumption that
   two addresses can be compared (`[DecidableEq Addr]`) without using it. It was so at the
   tag. Lean's linter prints a note for the 13 helpers. The note is advice and no error.
   Removing it from the helpers moves the note onto theorems 1, 3 and 17, where only a line
   in front of a fixed statement would clear it, so it stays.

## What was not checked

- **A second kernel.** The toolchain also holds `lean4lean`. It could not read the built
  module ("incompatible header"), so it checked nothing. Why was not looked into.
- **Mathlib is trusted as published.** `leanchecker` replayed the `Measures` module only.
  Mathlib comes from its published cache and was not replayed.
- **The comparison with the engine was not run again.** It compares the definitions with the
  engine. Checks 1 and 4 show the definitions are the same as at the tag, so its result stands.
- **These are proofs about the Lean definitions.** Whether the engine's real rows are well
  formed, and whether a real entry meets the cluster condition of theorem 10, are questions
  about data. Nothing here answers them. The tie between Lean and the engine is `docs/testing-against-the-engine.md`.
- **The 13 linter notes** in point 3 are still printed by the build.
