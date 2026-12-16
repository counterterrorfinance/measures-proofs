Property 1 holds, and most of property 24 holds. One part of property 24 is false: the exactness claim for `sum_nat` and `sum_int` fails, and I have a counterexample for it. Two parts could not be settled with this method: whether every function returns, and the no-panic claim for `median` and `entry_median_days`. `src/lib.rs` was not modified.

All proofs are about a formal model of your code and of the standard library behaviour it uses, for the release build on x86-64 Linux with panic = unwind. They assume, as is standard for Rust on x86-64, that every object occupies fewer than 2^56 bytes. Each result says what holds when a call returns; none of them proves that the call returns.

## Proved

**Property 1** (`out_before`, `out_from`, `total_out`)
- For every asset `a`, every `limit: u64` and every `ts: &[Transfer]` whose amounts add up to less than 2^112: `out_before(a, limit, ts) + out_from(a, limit, ts) == total_out(a, ts)` as exact whole numbers.
- None of the three calls panics on any input.
- Formal statement: `Spec/ContractsP1.lean`, `out_split_spec`.

**Property 24, no panic: the 49 `pub fn`s without a closure, other than `median` and `entry_median_days`**
- For every input, a call never panics: no out-of-range index, no division by zero, no overflow panic, no failed allocation.
- There is no undefined behaviour. When a call finishes, it returns a valid value and gives back its borrowed inputs.
- Formal statement: `Spec/Property24.lean`, `property24_no_panic_spec`.

**Property 24, exact within the bound: all 51 `pub fn`s without a closure**
- On inputs within the bound, every result equals the same computation on unbounded whole numbers. The bound is as REQUIREMENTS.md defines it, including the stated special cases for `share` and `round_half_even`.
- None of the fallback branches listed in the requirement is ever taken:
  - the `Err` arm of `to_signed`, within the bound;
  - the `None` and `Err` arms in `days_between`;
  - the `None` arm of the division in `median`, and the `None` arm of `at_or_zero` when `median` calls it;
  - the `None` arm on an event amount in `destroyed_where`.
- Formal statement: `Spec/Property24.lean`, `property24_exact_spec`. Each function's own contract is in the `Spec/Contracts*.lean` files.

**Property 24 for the closure functions `total`, `count_rows`, `net`, `destroyed_where`, `sum_nat`, `sum_int`**
- These are proved for any caller's instantiation, with any closure whose calls and drop return without panicking. The closure may give different answers on different calls and may use state it reaches by reference or pointer.
- **No panic:** none of the six ever panics. Each calls the closure exactly once per argument that reaches it, in order, and returns a valid value.
- **Exact within the bound:**
  - `total` returns the exact sum of the amounts of the rows the closure answered true.
  - `count_rows` returns the exact count of true answers, on any input.
  - `net` returns the exact signed sum of the true rows of asset `a`.
  - `destroyed_where` returns the exact sum of the destroy events whose time the closure answered true.
- These six results have no Lean specification file; they are described in prose in the properties table.

## Refuted

**Property 24, exact within the bound, for `sum_nat` and `sum_int`.**
- The input: two wallets with no rows and no events. This is within the bound.
- `sum_nat(&ws, |_| u128::MAX)` returns `u128::MAX` instead of 2^129 − 2.
- `sum_int(&ws, |_| i128::MAX)` returns `i128::MAX` instead of 2^128 − 2.
- The bound limits the input amounts, not what a caller's closure returns, so the saturating addition can reach its limit.
- Running `cargo run --release` against the unchanged crate confirms it. The reproducer is `reproducers/property24_sum_nat_sum_int/Cargo.toml` and `reproducers/property24_sum_nat_sum_int/src/main.rs`.
- Their no-panic part is proved.

## Not settled
- **Every `pub fn` returns (no endless loop).** The method proves only what holds if a call returns, so this part of property 24 stays open.
- **No panic for `median` and `entry_median_days`.** In the model, the allocator may refuse any allocation, and "running out of memory" cannot be stated as an exception in a formal statement. What is proved:
  - there is no undefined behaviour on any input;
  - an empty `values` (for `entry_median_days`: no frozen wallet) never unwinds;
  - otherwise the call returns the exact result or unwinds.

  The proof rules out capacity overflow and every other panic, but "the only possible unwind is a failed allocation" is not itself a checked statement. The `median` contract also assumes `values` occupies fewer than 2^56 bytes.

## Assumptions you accepted
These apply to the six closure functions:
- The standard slice iteration (`into_iter` and `next` on `&[T]`) behaves as documented.
- The caller's build is a well-formed compilation.
- The caller's build uses the same layouts and statically dispatched calls for this crate's types and the standard types as this crate's own build does.
- Inside `net` and `destroyed_where`, the helpers `signed` and `is_destroy` behave exactly as their verified contracts state.
- Closures that change interior-mutable state stored inline in the closure (a `move`-captured `Cell`, `RefCell`, `Mutex` or atomic) are excluded.

## Notes on reading the results
- "Every public function" means the 57 `pub fn` items of `src/lib.rs`. Compiler-derived trait methods such as `Clone`, `PartialEq` and `Debug` are not included.
- `is_entered` also counts rows excluded as `ZeroValue` or `Lookalike`; only the Spam exclusion and the Spam asset block a row.
- `well_formed` rejects a `Reward` row in the stable asset.

The published specifications are under `Spec/`. `Spec/BUILD.md` explains how to check that they compile on their own; that build does not rerun the proofs.