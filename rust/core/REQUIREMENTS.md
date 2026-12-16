# Requirements for `measures_core`

This file states 25 properties of the functions in `src/lib.rs`. Each one names the functions
it is about and the hypotheses it needs. The request is a proof of each property for the code
as written, or a counterexample.

## The crate

`measures_core` is a library with no dependency. It has no unsafe code, no float, and no input
or output. Every function is pure: the result depends on the arguments only.

- An amount is a whole number of base units, held as `u128`.
- A time is a whole number of milliseconds, held as `u64`.
- A balance is a whole number that may be negative, held as `i128`.
- A share is returned in ten-thousandths: `Some(2500)` means 0.2500. It is absent (`None`) when
  the whole is 0.
- A median is returned as twice its value, so it is always whole: `Some(5)` means 2.5.
- A cluster is a slice of addresses read as a set. A row whose counterparty is in the slice is
  inside the cluster. A row with no counterparty is outside it.
- `labels` is a slice of pairs of an address and a service. The first pair for an address is
  its label.

## How to read the statements

The statements are about whole numbers with no limit. Below, `+`, `-`, `*`, `<=` and `==` mean
the exact operations on the values the functions return, as numbers. They do not mean the
machine operations of Rust.

"A reordering" of a slice means a slice with the same elements, each the same number of times,
in any order.

## The bound

Every addition, subtraction and multiplication in the crate is the saturating kind. The
results are exact only when the input is within the bound, so most properties need it.

- A list of wallets `ws` is **within the bound** when the amounts of all rows of all wallets,
  plus the stated amounts of all events of all wallets, add up to less than 2 to the power 112.
  This is what `within_bound(ws)` returns, and `BOUND` is that number.
- Rows `ts` and events `evs` passed on their own are within the bound when the one wallet made
  of them is: `within_bound(&[WalletInput { transfers: ts, listing: 0, events: evs }])`.
- Rows `ts` passed with no events are within the bound when their amounts add up to less than
  2 to the power 112.

## The properties

Properties 1 to 23 follow, in the same order, the 23 theorems of a formal specification of
these measures that is kept apart from this crate. Properties 24 and 25 are about this code.

In all of them `a` is any `Asset`, `ts` any slice of `Transfer`, `evs` any slice of `Event`,
`ws` any slice of `WalletInput`, `cluster` any slice of `Addr`, and `limit`, `listing` and
`cutoff` any `u64`, unless the property says otherwise.

### Part 1. The split at a time adds up

**1. The outflow before a limit and the outflow from it make the whole outflow.**
Functions: `out_before`, `out_from`, `total_out`.
Hypotheses: `ts` is within the bound.
Statement: `out_before(a, limit, ts) + out_from(a, limit, ts) == total_out(a, ts)`.

**2. The outflow after listing, computed by subtraction, is the outflow from the listing time.**
Functions: `out_after_listing`, `out_from`.
Hypotheses: `ts` is within the bound.
Statement: `out_after_listing(a, listing, ts) == out_from(a, listing, ts)`.

**3. The balance now is the balance at a time, plus what moved from that time on, less what
was destroyed from that time up to the cutoff.**
Functions: `balance_now`, `balance_at`, `net`, `lost_term`, `destroyed_where`.
Hypotheses: `ts` and `evs` are within the bound, and `listing <= cutoff`.
Statement:
`balance_now(a, ts, evs, cutoff) == balance_at(a, listing, ts, evs) + net(a, |t| listing <= t.time, ts) - lost_term(a, destroyed_where(|t| listing <= t && t <= cutoff, evs))`.

### Part 2. The table of a wallet and the table of an entry agree

**4. The inflow of a wallet is what came from the cluster plus what came from outside it.**
Functions: `total_in`, `intra_in`, `total`, `is_counted`, `is_in`, `in_cluster`.
Hypotheses: `ts` is within the bound.
Statement:
`total_in(a, ts) == intra_in(a, cluster, ts) + total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)`.

**5. The outflow of a wallet is what went to the cluster plus what went outside it.**
Functions: `total_out`, `intra_out`, `outside_out`.
Hypotheses: `ts` is within the bound.
Statement: `total_out(a, ts) == intra_out(a, cluster, ts) + outside_out(a, cluster, ts)`.

**6. The inflow of an entry is the inflows of its wallets less what they received from each
other.**
Functions: `entry_total_in`, `sum_nat`, `intra_in`, `total_in`.
Hypotheses: `ws` is within the bound.
Statement:
`entry_total_in(a, cluster, ws) + sum_nat(ws, |w| intra_in(a, cluster, w.transfers)) == sum_nat(ws, |w| total_in(a, w.transfers))`.

**7. The outflow of an entry is the outflows of its wallets less what they sent each other.**
Functions: `entry_total_out`, `sum_nat`, `intra_out`, `total_out`.
Hypotheses: `ws` is within the bound.
Statement:
`entry_total_out(a, cluster, ws) + sum_nat(ws, |w| intra_out(a, cluster, w.transfers)) == sum_nat(ws, |w| total_out(a, w.transfers))`.

### Part 3. A share is at most 1

**8. In a wallet, the counted outflow never passes what entered.**
Functions: `total_out`, `entered`, `well_formed`, `balance_now`.
Hypotheses: `ts` and `evs` are within the bound; `a` is `Asset::Stable` or `Asset::Native`;
`well_formed(t)` holds for every row `t` of `ts`; `0 <= balance_now(a, ts, evs, cutoff)`.
Statement: `total_out(a, ts) <= entered(a, ts)`.

**9. The outflow before a limit never passes the whole outflow.**
Functions: `out_before`, `total_out`.
Hypotheses: `ts` is within the bound.
Statement: `out_before(a, limit, ts) <= total_out(a, ts)`.

**10. In an entry, the outflow to outside the cluster never passes what entered from outside
it.**
Functions: `entry_total_out`, `entry_entered`, `well_formed`, `intra_in_all`, `intra_out_all`,
`entry_balance_now`.
Hypotheses: `ws` is within the bound; `a` is `Asset::Stable` or `Asset::Native`;
`well_formed(t)` holds for every row `t` of every wallet of `ws`;
`intra_in_all(a, cluster, ws) <= intra_out_all(a, cluster, ws)`;
`0 <= entry_balance_now(a, ws, cutoff)`.
Statement: `entry_total_out(a, cluster, ws) <= entry_entered(a, cluster, ws)`.
Background, no part of the property: the hypothesis on `intra_in_all` is meant for the case
where every wallet of the cluster is in `ws` with all its rows. A payment between two of them
is then a row out in one and a row in in the other.

**11. In an entry, the outflow before listing never passes the whole outflow.**
Functions: `entry_out_before`, `entry_total_out`.
Hypotheses: `ws` is within the bound.
Statement: `entry_out_before(a, cluster, ws) <= entry_total_out(a, cluster, ws)`.

**12. In an entry, the outflow before freeze never passes the whole outflow.**
Functions: `entry_out_before_freeze`, `entry_total_out`.
Hypotheses: `ws` is within the bound.
Statement: `entry_out_before_freeze(a, cluster, ws) <= entry_total_out(a, cluster, ws)`.

**13. Without the hypothesis on `intra_in_all`, property 10 fails.**
Functions: `well_formed`, `entry_balance_now`, `entry_entered`, `entry_total_out`.
Hypotheses: none. This is a statement that an input exists.
Statement: there are a cluster, a list of wallets within the bound and a cutoff such that every
row is well formed, `0 <= entry_balance_now(Asset::Stable, ws, cutoff)`, and
`entry_entered(Asset::Stable, cluster, ws) < entry_total_out(Asset::Stable, cluster, ws)`.
An input that shows it: the cluster is `[Addr(7)]`, the cutoff is 0, and there is one wallet
with listing time 0, no events and three rows. All three rows have wallet `Addr(0)`, asset
`Asset::Stable`, kind `Kind::Transfer`, time 0 and no exclusion. The first is incoming from
`Addr(5)` with amount 1. The second is incoming from `Addr(7)` with amount 100. The third is
outgoing to `Addr(6)` with amount 101. The three figures are then 0, 1 and 101.

**14. A share of a part within its whole is between 0 and 1, and within half a ten-thousandth
of the exact fraction.**
Functions: `share`, `round_half_even`.
Hypotheses: `0 < whole`, `part <= whole`, and `whole` is less than 2 to the power 112.
Statement: `share(part, whole) == Some(n)` for a number `n` with `n <= 10000` and
`2 * |n * whole - 10000 * part| <= whole`.

### Part 4. The order of the input never matters

**15. The flow of a wallet does not depend on the order of its rows or of its events.**
Functions: `wallet_flow`.
Hypotheses: `ts` and `evs` are within the bound; `ts2` is a reordering of `ts` and `evs2` a
reordering of `evs`.
Statement:
`wallet_flow(a, ts, listing, evs, cluster, cutoff) == wallet_flow(a, ts2, listing, evs2, cluster, cutoff)`.

**16. The flow of an entry does not depend on the order of its wallets.**
Functions: `entry_flow`.
Hypotheses: `ws` is within the bound; `ws2` is a reordering of `ws`.
Statement: `entry_flow(a, ws, cluster, cutoff) == entry_flow(a, ws2, cluster, cutoff)`.

**17. A count of excluded rows does not depend on the order of the rows.**
Functions: `excluded_count`.
Hypotheses: `ts2` is a reordering of `ts`; `x` is any `Exclusion`.
Statement: `excluded_count(x, ts) == excluded_count(x, ts2)`.

### Part 5. Cash-out never passes the outflow outside the cluster

**18. The cash-out amounts of distinct services add up to at most the outflow outside the
cluster.**
Functions: `cash_out_amount`, `outside_out`, `label_of`.
Hypotheses: `ts` is within the bound; `labels` is any slice of pairs; `services` is a list of
`Service` values with no value twice.
Statement: the sum, over every `s` in `services`, of
`cash_out_amount(a, cluster, labels, s, ts)` is `<= outside_out(a, cluster, ts)`.

### Part 6. Days and the median

**19. The day count is negative exactly when the freeze came before the listing.**
Functions: `days_between`.
Hypotheses: none. `listing` and `freeze` are any `u64`.
Statement: `days_between(listing, freeze) < 0` if and only if `freeze < listing`.

**20. The day count is the number of whole days from the listing to the freeze, rounded down.**
Functions: `days_between`, `DAY_MS`.
Hypotheses: none. `listing` and `freeze` are any `u64`.
Statement: with `d = days_between(listing, freeze)`,
`d * DAY_MS <= freeze - listing` and `freeze - listing < (d + 1) * DAY_MS`.

**21. The median does not depend on the order of the values.**
Functions: `median`.
Hypotheses: `values` is any slice of `i64`; `values2` is a reordering of it.
Statement: `median(values) == median(values2)`.

**22. A median of whole days is whole or ends in one half.**
Functions: `median`.
Hypotheses: `values` is any slice of `i64`.
Statement: `median(values)` is `None` exactly when `values` is empty. Otherwise it is
`Some(m)`, where, with `s` the values sorted from smallest to largest and `n` their count:
`m == 2 * s[n / 2]` when `n` is odd, and `m == s[n / 2 - 1] + s[n / 2]` when `n` is even.
So `m` is twice the median, and the median is whole or ends in one half.

**23. The median is between two of the values.**
Functions: `median`.
Hypotheses: `values` is any slice of `i64`, and `median(values) == Some(m)`.
Statement: there are values `x` and `y` in `values` with `2 * x <= m` and `m <= 2 * y`.

### Part 7. This code

**24. No panic on any input, and no overflow within the bound.**
Functions: every public function of the crate.

First half. Hypotheses: none on the numbers. Where a function takes a closure (`total`,
`count_rows`, `net`, `destroyed_where`, `sum_nat`, `sum_int`), the closure returns and does not
panic.
Statement: for every input, every public function returns. None panics, none indexes out of
range, none divides by zero, none overflows, and none loops without end. (`median` and
`entry_median_days` allocate a copy of their input. Running out of memory is outside this
statement.)

Second half. Hypotheses: the input is within the bound. For `share(part, whole)` called on its
own: `part` and `whole` are less than 2 to the power 112. For
`round_half_even(numerator, denominator)` called on its own: `denominator` is greater than 0 and
at most 2 to the power 127. For `sum_nat(ws, f)`: the values `f(w)`, for the wallets `w` of
`ws`, add up to less than `u128::MAX`. For `sum_int(ws, f)`: taken in the order of `ws`, every
partial sum of the values `f(w)` is greater than `i128::MIN` and less than `i128::MAX`. (The
bound limits the rows and events of `ws` and says nothing of what `f` returns.)
Statement: no saturating operation reaches its limit, so every result is the result of the same
computation on whole numbers with no limit. The branches that exist only so that the code
cannot panic are never taken:
- the `Err` arm of `to_signed` (within the bound);
- the `None` arm and the `Err` arm in `days_between` (on any input);
- the `None` arm of the division in `median`, and the `None` arm of `at_or_zero` when `median`
  calls it (on any input);
- the `None` arm on the amount of an event in `destroyed_where` (on any input).

One such branch can be taken: `round_half_even(numerator, 0)` returns 0. `share` never calls it
that way, since it returns `None` first when the whole is 0.

**25. No result depends on the order of the input rows.**
Functions: `entry_flow`, `entry_median_days`, `frozen_wallets`, `any_frozen`, `freeze_time`,
`days_listing_to_freeze`, `cash_out_amount`, `cash_out_share`, `outside_out`, `entered`,
`total_in`, `total_out`, `out_before`, `out_from`, `in_after_listing`, `intra_in`, `intra_out`,
`balance_now`, `balance_at`, `has_flow`.
Hypotheses: the input is within the bound. `ts2` is a reordering of `ts`, and `evs2` of `evs`.
`ws2` is made from `ws` by reordering the wallets, then reordering the rows and the events
inside each wallet; each wallet keeps its listing time.
Statement: every function named above returns the same value for `ts2`, `evs2` and `ws2` as
for `ts`, `evs` and `ws`. For `entry_flow` this is more than property 16, which reorders the
wallets only.
