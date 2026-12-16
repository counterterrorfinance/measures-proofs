I proved all eight properties in this round: 15, 16, 17, 19, 20, 21, 22 and 23. None of them turned out to be false, so there are no counterexamples this time. The full project builds cleanly, and the proofs use no unproved steps and only Lean's standard axioms.

The proofs are about a formal model of the crate's code and of the standard-library behaviour it relies on. The trusted base is that this model matches the real build: the release build on x86-64, compiled as a dependency of the `harness/` crate as in the previous round. I wrote no new harness code, and `src/lib.rs` and `REQUIREMENTS.md` are unchanged.

| # | Function | What is proved |
|---|---|---|
| 15 | `wallet_flow` | If `ts` and `evs` are within the bound and `ts2`, `evs2` are reorderings of them, `wallet_flow(a, ts, listing, evs, cluster, cutoff) == wallet_flow(a, ts2, listing, evs2, cluster, cutoff)` for every `a`, `listing`, `cluster` and `cutoff`. |
| 16 | `entry_flow` | If `ws` is within the bound and `ws2` is a reordering of it, `entry_flow(a, ws, cluster, cutoff) == entry_flow(a, ws2, cluster, cutoff)`. This covers every field, including the balance-at-freeze and destroyed totals. |
| 17 | `excluded_count` | For every `x` and every reordering `ts2` of `ts`, `excluded_count(x, ts) == excluded_count(x, ts2)`. No bound is needed. |
| 19 | `days_between` | For all `u64` values `listing` and `freeze`, the result is negative exactly when `freeze < listing`. |
| 20 | `days_between`, `DAY_MS` | For all `u64` inputs, with `d = days_between(listing, freeze)`: \(d \cdot \text{DAY\_MS} \le \text{freeze} - \text{listing} < (d+1) \cdot \text{DAY\_MS}\), in exact integer arithmetic. `DAY_MS` is 86 400 000, as in the crate. |
| 21 | `median` | For every reordering `values2` of `values`, `median(values) == median(values2)`. |
| 22 | `median` | `median(values)` is `None` exactly when `values` is empty. Otherwise it is `Some(m)`, with `s` the sorted values and `n` their count: `m == 2 * s[n/2]` when `n` is odd, and `m == s[n/2 - 1] + s[n/2]` when `n` is even. The positions used always exist, the sum is exact (the `i128` result never saturates), and the statement also proves that a sorted reordering exists, so the condition on `s` is never empty. |
| 23 | `median` | If `median(values) == Some(m)`, there are `x` and `y` in `values` with `2 * x <= m` and `m <= 2 * y`. |

"Reordering" means the same elements, each the same number of times, in any order.

**Conditions beyond each property's own hypotheses**
- **Setup:** each call runs in a program after normal startup, with valid slices as a safe Rust caller would pass them.
- **Size limit:** for `median`, the values take up fewer than 2^56 bytes.
- **Results apply to calls that return:** the proofs describe the value a call returns, if it returns; they do not prove that every call returns. In particular, `median` copies its input into a new vector, so on a non-empty slice it may unwind instead of returning, for example if allocation fails. The "otherwise it is `Some(m)`" part of property 22 describes calls that return.

**Still open from the first round**
- Two parts of property 24 are unresolved: that every public function returns, and that `median` / `entry_median_days` cannot panic when allocation fails.
- Property 25 has not been started.

**Files**
- The formal statements are in `Spec/Properties15to23.lean`, which is published along with the updated `Spec/BUILD.md`. They rely on the published `Spec/Model.lean` and the contracts files `Spec/ContractsRows.lean`, `Spec/ContractsEvents.lean`, `Spec/ContractsWallet.lean`, `Spec/ContractsEntry.lean` and `Spec/ContractsMedian.lean`.
- In the properties table, each property links to its statement. I added rows for the definitions these statements use: `median`, `sorted_copy`, `days_between`, `DAY_MS`, `wallet_flow`, `entry_flow`, `excluded_count` and `RowsEventsWithinBound`.
