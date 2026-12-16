All nine properties hold for the unchanged `src/lib.rs` and have machine-checked proofs: properties 2, 3, 4, 5, 6, 7, 8, 10 and 18. No counterexample came up.

Each proof shows two things. First, every function the property names meets its contract: the call never panics, has no undefined behaviour, and, within the bound, returns exactly the result of the same calculation on whole numbers with no limit. Second, the stated equation or inequality holds for those whole-number results. Each proof uses exactly the property's hypotheses. The proofs trust a formal model of the Rust code and of the standard library behaviour it uses.

## What was proved
- **Property 2:** with `ts` within the bound, `out_after_listing(a, listing, ts) == out_from(a, listing, ts)`.
- **Property 3:** with `ts` and `evs` within the bound and `listing <= cutoff`, `balance_now(a, ts, evs, cutoff) == balance_at(a, listing, ts, evs) + net(a, |t| listing <= t.time, ts) - lost_term(a, destroyed_where(|t| listing <= t && t <= cutoff, evs))`.
- **Property 4:** with `ts` within the bound, `total_in(a, ts) == intra_in(a, cluster, ts) + total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)`.
- **Property 5:** with `ts` within the bound, `total_out(a, ts) == intra_out(a, cluster, ts) + outside_out(a, cluster, ts)`.
- **Property 6:** with `ws` within the bound, `entry_total_in(a, cluster, ws) + sum_nat(ws, |w| intra_in(a, cluster, w.transfers)) == sum_nat(ws, |w| total_in(a, w.transfers))`.
- **Property 7:** the same equation for outflow, with `entry_total_out`, `intra_out` and `total_out`.
- **Property 8:** `total_out(a, ts) <= entered(a, ts)`, given:
  - `ts` and `evs` within the bound;
  - `a` is `Asset::Stable` or `Asset::Native`;
  - every row is well formed;
  - `0 <= balance_now(a, ts, evs, cutoff)`.
- **Property 10:** `entry_total_out(a, cluster, ws) <= entry_entered(a, cluster, ws)`, given:
  - `ws` within the bound;
  - `a` is `Asset::Stable` or `Asset::Native`;
  - every row of every wallet is well formed;
  - `intra_in_all(a, cluster, ws) <= intra_out_all(a, cluster, ws)`;
  - `0 <= entry_balance_now(a, ws, cutoff)`.
- **Property 18:** with `ts` within the bound, any `labels`, and a list `services` with no value twice, the sum over `s` in `services` of `cash_out_amount(a, cluster, labels, s, ts)` is `<= outside_out(a, cluster, ts)`.

## How the closures were handled (properties 3, 4, 6, 7)
`net`, `destroyed_where`, `total` and `sum_nat` take generic closures. To verify them with exactly the closures written in the statements, I added a small separate crate, `harness/`. It calls the unchanged `measures_core` through its public API with those closures and nothing else, and its seven calls were verified like the crate's own functions.

As a result, from this run on the code checked is `measures_core` compiled as a dependency of that crate. The only difference from building the crate on its own is the source-file path recorded in panic locations. I re-checked all results from the earlier runs (properties 1, 9, 11–14 and 24) against this build and they all still hold. Some of those earlier proof scripts needed small mechanical updates for that path change; no statement changed.

## Assumptions
Apart from each property's own hypotheses, the results rely on these:
1. They apply to the release build on x86-64 Linux (panic = unwind).
2. Every object is assumed to occupy fewer than 2^56 bytes, which is standard for Rust on x86-64.
3. They cover every input a safe Rust caller can pass, in a program that started up normally.
4. The results describe what a call returns **if it returns**, and that it never panics. That every call actually returns is not proved; that is the termination part of property 24, still open.

## Files
- **Formal statements:**
  - `Spec/Properties2to18.lean` holds the nine properties.
  - `Spec/ContractsHarness.lean` holds the contracts of the seven closure calls.
  - Both use the earlier contract files and the models in `Spec/Model.lean`.
- **Updated files:**
  - `Spec/Rust.lean` is regenerated for the new build.
  - `Spec/BUILD.md` now lists the new files.
- **Separate crate:** `harness/Cargo.toml` and `harness/src/lib.rs`.

## Still open from the first request
The overall verification stays marked as blocked because two parts of property 24 are unresolved:
- **Termination:** that every public function returns is not proved.
- **`median` and `entry_median_days`:** that they never panic can't be fully stated, because a failed memory allocation can't be ruled out as a cause.
