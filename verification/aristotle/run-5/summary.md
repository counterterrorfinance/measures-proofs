I proved the reworded second half of property 24 for both `sum_nat` and `sum_int`, on the unchanged code. Neither is false, so there is no counterexample. The full project builds cleanly, and the proofs use no unproved steps and only Lean's standard axioms.

The proofs are about a formal model of the crate's code and of the standard-library behaviour it relies on. The trusted base is that this model matches the real build.

**What is proved.** `f` is any closure whose calls (and whose drop) return without panicking. Its answers may differ from one call to the next, so "the values `f(w)`" means the values it actually returned during the call. On every call that returns, `f` was called exactly once per wallet of `ws`, in order.
- **`sum_nat(ws, f)`:** if those values add up to less than `u128::MAX`, no saturating addition reaches its limit; every partial sum is exact. The result is the exact whole-number sum of the values.
- **`sum_int(ws, f)`:** if, taken in the order of `ws`, every partial sum of the values is greater than `i128::MIN` and less than `i128::MAX`, no saturating addition clamps. The result is the exact integer sum of the values.
- **No bound needed:** neither result needed `ws` to be within the bound, so both hold for any `ws`. That is stronger than asked.

**Scope.** Both results are proved for any program that calls these two functions with its own closure, and separately for this crate's own build. For this crate, I also showed that every premise is actually met, using the closures inside `entry_total_in` and `entry_balance_now`, and a call with no wallets. So the results are not vacuously true.

**Assumptions the results depend on.** These are the closure assumptions you accepted in the first run for these functions; nothing was added:
1. Closures that change interior-mutable state stored inside the closure value itself (a `move`-captured `Cell`, `RefCell`, `Mutex` or atomic, or a struct holding one) are not covered.
2. The standard slice iteration (`<&[T]>::into_iter`, `slice::Iter::next`) behaves as documented.
3. The calling program's build is well formed. It uses the same layouts and statically dispatched calls for this crate's types and the standard types as this crate's own build.
4. The results describe the value a call returns, if it returns. That every call returns is not proved.

**The old row.** The first run's refuted row for `sum_nat`/`sum_int` stays refuted, as a record of the old wording, which had no hypothesis on `f`. Its counterexample was two empty wallets with the closure returning `u128::MAX` (or `i128::MAX`), and it applies to that wording only. The two new rows record the proofs under the new wording.

**Still open in the project:** two parts of property 24 remain unresolved, as before. One is that every public function returns. The other is that `median` / `entry_median_days` cannot panic when allocation fails.

**Files.** No public specification file was added in this round. Like the first run's results for `total`, `count_rows`, `net` and `destroyed_where`, these two results are written as plain-language descriptions in their two property rows, with every condition spelled out there. No source file was changed.
