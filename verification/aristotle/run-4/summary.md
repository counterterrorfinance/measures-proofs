I proved property 25 for all twenty functions it names, each one separately, on the unchanged code. None of them turned out to be false, so there are no counterexamples. No source file was changed and I did not touch properties 1 to 24. The full project builds cleanly, and the proofs use no unproved steps and only Lean's standard axioms.

The proofs are about a formal model of the crate's code and of the standard-library behaviour it relies on. The trusted base is that this model matches the real build: the release build on x86-64, with `measures_core` compiled as a dependency of the `harness/` crate, as for properties 2–23. I wrote no new harness code; none of these functions takes a closure from the caller.

**What is proved.** For each function, under the hypotheses below, it returns the same value on the reordered input as on the original. All other arguments (`a`, `cluster`, `labels`, `s`, `limit`, `listing`, `cutoff`) can be any value and are the same in both calls.

- **Reordering:** a reordering of a slice means the same elements, each the same number of times, in any order.
- **Reordered wallets:** I wrote down what "`ws2` is made from `ws`" means as `WalletsReordered`. First the wallets are reordered. Then, wallet by wallet, the listing time stays the same and the rows and the events are each reordered. A wallet has only these three fields, so nothing else is left out.

**Which bound each function needed.**

| Functions | Bound hypothesis used |
|---|---|
| `entry_flow` | `ws` within the bound; it follows that `ws2` is too |
| `cash_out_amount`, `cash_out_share`, `outside_out`, `entered`, `total_in`, `total_out`, `out_before`, `out_from`, `in_after_listing`, `intra_in`, `intra_out` | rows `ts` within the bound (amounts add up to less than 2^112); it follows that `ts2` is too |
| `balance_now`, `balance_at` | `ts` and `evs` within the bound as one wallet; it follows that `ts2`, `evs2` are too |
| `entry_median_days`, `frozen_wallets`, `any_frozen`, `freeze_time`, `days_listing_to_freeze`, `has_flow` | none needed: these hold for every input |

The last row is a stronger result than you asked for, not a different one. It also means the open question of what "within the bound" means for events passed on their own, with no rows, doesn't matter for `freeze_time` and `days_listing_to_freeze`.

**Assumptions the results depend on:**
1. Each call runs in a program after normal startup, with arguments of their Rust types and valid slices.
2. Every object occupies fewer than 2^56 bytes.
3. The results describe the value a call returns, if it returns. That every call returns is not proved; that is the termination part of property 24, which is still open.
4. `entry_median_days` may unwind instead of returning when some wallet has a freeze time, for example if allocation fails while it builds its list of day counts. Its equation describes calls that return. The other 19 functions are proved never to unwind.

**What remains open in the whole project:** two parts of property 24 are unresolved, as before. One is that every public function returns. The other is that `median` / `entry_median_days` cannot panic when allocation fails.

The formal statements are in `Spec/Property25.lean`, and `Spec/BUILD.md` now lists that file. They build on the files published earlier: `Spec/Model.lean` and the contracts files `Spec/ContractsP1.lean`, `Spec/ContractsRows.lean`, `Spec/ContractsEvents.lean`, `Spec/ContractsWallet.lean`, `Spec/ContractsEntry.lean`, `Spec/ContractsCash.lean` and `Spec/ContractsMedian.lean`. Each of the twenty properties in the table links to its statement, and `WalletsReordered` has its own definition row.
