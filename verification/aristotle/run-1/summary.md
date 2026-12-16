All five properties hold for the unchanged `src/lib.rs`: properties 9, 11, 12, 13 and 14 have machine-checked proofs. No counterexample came up, so there was nothing to report against any of them.

Each proof connects two things. First, every Rust function the property names meets its contract: the call never panics, has no undefined behaviour, gives back what it borrowed, and returns a valid value. When the input meets the property's conditions, that value equals the same calculation done on whole numbers with no limit. Second, the inequality the property states holds for those whole-number values. The proofs trust a formal model of the Rust code and of the standard library behaviour it uses.

## What was proved

- **Property 9 (`out_before`, `total_out`):** for every asset `a`, every `limit` and all rows `ts` within the bound, `out_before(a, limit, ts) <= total_out(a, ts)`.
- **Property 11 (`entry_out_before`, `entry_total_out`):** for every `a`, every `cluster` and all wallets `ws` within the bound, `entry_out_before(a, cluster, ws) <= entry_total_out(a, cluster, ws)`.
- **Property 12 (`entry_out_before_freeze`, `entry_total_out`):** under the same conditions, `entry_out_before_freeze(a, cluster, ws) <= entry_total_out(a, cluster, ws)`.
- **Property 13 (`well_formed`, `entry_balance_now`, `entry_entered`, `entry_total_out`):** there are a cluster, wallets within the bound and a cutoff, all fitting their Rust types, such that:
  - every row is well formed;
  - `0 <= entry_balance_now(Asset::Stable, ws, cutoff)`;
  - `entry_entered(Asset::Stable, cluster, ws) < entry_total_out(Asset::Stable, cluster, ws)`.

  The proof shows that the input given in `REQUIREMENTS.md` is such an input, with the figures 0, 1 and 101. As a separate check (a test run, not part of the proof), `reproducers/property13_input` runs the unchanged crate on that input and prints `within_bound = true`, all rows well formed, and 0, 1 and 101.
- **Property 14 (`share`, `round_half_even`):** for all whole numbers with `0 < whole`, `part <= whole` and `whole < 2^112`, `share(part, whole) == Some(n)` for some `n` with `n <= 10000` and `2 * |n * whole - 10000 * part| <= whole`.

## Assumptions
Apart from the hypotheses each property names, the results rely on these:
1. They apply to the release build on x86-64 Linux (panic = unwind).
2. Every object is assumed to occupy fewer than 2^56 bytes, which is standard for Rust on x86-64.
3. They cover every input a safe Rust caller can pass, in a program that started up normally. No closures from outside callers are involved.
4. The results describe what a call returns **if it returns**, and that it never panics. That every call actually returns is not proved; that is the termination part of property 24, which is still unresolved.

## Files
- The formal statements are in `Spec/Properties9to14.lean`. They use the existing contracts in `Spec/ContractsP1.lean`, `Spec/ContractsEntry.lean`, `Spec/ContractsRows.lean` and `Spec/ContractsShares.lean`, and the models in `Spec/Model.lean`.
- `Spec/BUILD.md` now lists the new file; it explains how to check that the statements compile on their own.
- The property 13 test run is in `reproducers/property13_input/Cargo.toml` and `src/main.rs`.

## Still open from the earlier request
The overall verification stays marked as blocked because two parts of property 24 are still unresolved:
- **Termination:** that every public function returns is not proved.
- **`median` and `entry_median_days`:** that they never panic can't be fully stated, because a failed memory allocation can't be ruled out as a cause.

Properties 1 and 24 were not reworked in this run.
