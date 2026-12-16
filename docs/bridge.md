# The bridge between Spec.Model and Measures

Written 2026-12-16.

## What this closes

Three things have to line up for a theorem of `Measures.lean` to say something about the Rust
port.

1. The Rust function returns the value of a function of `Spec/Model.lean`. Aristotle proved
   this, function by function, as contracts. Its proofs are not in this repository, only its
   statements.
2. The function of `Spec/Model.lean` means the same as the function of `Measures.lean`.
3. The theorem of `Measures.lean` holds. All 23 are proved in `Measures.lean`.

Until now link 2 was a human reading the two files side by side. `Bridge.lean` replaces that
reading with proofs the Lean kernel checks. It does nothing for link 1.

## The files

| File | What it is |
| --- | --- |
| `Spec/Model.lean` | The model, byte for byte as Aristotle returned it in run 1 (the run 0 copy is the same file). Never edited. |
| `Bridge.lean` | The encodings, the bridge, and the 23 theorems restated on the model. Namespace `Bridge`. |
| `BridgeAxioms.lean` | Prints the axioms under the bridge. Not a build target. |
| `lakefile.toml` | Two new libraries, `Spec` (root `Spec.Model`) and `Bridge`. `Measures` is still the only default target. |

sha256 of `Spec/Model.lean`:

    1447facd442f0877ca118d8ba92987de1c22d2fb1a029ca99e614985ff1b6862

It equals the sha256 of the `Spec/Model.lean` that Aristotle returned in runs 0 and 1
(`verification/aristotle/`). The file has 25,017
bytes and no carriage return. It compiled as returned under Lean v4.36.0 and Mathlib v4.36.0.

## How to build and check

    lake build Spec Bridge
    lake env lean BridgeAxioms.lean

`python3 scripts/check.py` runs both as its sixth check.

Result on 2026-12-16: `lake build Spec Bridge` completed with no error and no warning from
`Spec.Model` or `Bridge`. `Bridge.lean` holds no `sorry`, no `admit`, no `axiom` and no
`native_decide`. `python3 tools/check_statements.py` passes: `Measures.lean` is unchanged.

## The encodings

`Measures.lean` is generic in the address type and the service type. The bridge uses it with
the model's own `Spec.Model.Addr` and `Spec.Model.Service`.

| Model | Specification | Encoding |
| --- | --- | --- |
| `Asset` (Stable, Native, Spam) | `Measures.Asset` (usdt, trx, spam) | `encAsset`, in that order |
| `Direction`, `Kind`, `Exclusion`, `EventName` | the same in `Measures` | `encDirection`, `encKind`, `encExclusion`, `encEventName`, name for name |
| `Transfer` | `Measures.Transfer Addr` | `encTransfer`: same wallet, counterparty, amount and time; the rest encoded |
| `Event` | `Measures.Event` | `encEvent`: same time and amount |
| `WalletInput` | `Measures.WalletInput Addr` | `encWallet`: rows and events encoded, same listing time |
| cluster, a `List Addr` | `Finset Addr` | `encCluster`: `List.toFinset` |
| labels, a `List (Addr × Service)` | `Addr -> Option Service` | `encLabels`: the service of the first pair for the address |
| a share in ten-thousandths, `Nat` | a fraction with 4 places, `ℚ` | `shareValue n = n / 10000`, and back `shareCode q = floor (q * 10000)` |
| a median as twice its value, `Int` | a fraction, `ℚ` | `medianValue k = k / 2`, and back `medianCode m = floor (2 * m)` |
| `Flow`, `EntryFlow` | `Measures.Flow`, `Measures.EntryFlow` | `flowCode`, `entryFlowCode`, field by field: `out_after_listing` as a signed number, the two shares through `shareCode`, every other field unchanged |

`shareCode (shareValue n) = n` and `medianCode (medianValue k) = k` are proved, so nothing is
lost going from the model to the specification and back.

## The hypotheses

The model keeps two clamps of the Rust code. Each equality that passes through a clamp needs a
hypothesis that keeps the input clear of it. No other hypothesis appears in the bridge.

1. `to_signed` reads an amount of 2^127 or more as 2^127 - 1. The specification has no limit.
   `to_signed_clamps` proves the model gives 2^127 - 1 at 2^127, so the two differ there.
   Hypotheses used:
   - `RowsSmall ts`: every row of `ts` has an amount below 2^127.
   - `EventsSmall evs`: the stated amounts of the events add up to less than 2^127.
   - `WalletSmall w`: both, for the rows and events of the wallet.
   All three follow from the model's own bound of 2^112 (`RowsWithinBound`,
   `RowsEventsWithinBound`, `WithinBound`); the lemmas are `rowsSmall_of_rowsWithinBound`,
   `small_of_rowsEventsWithinBound` and `walletSmall_of_withinBound`.
2. `days_between` gives 0 when the day count does not fit a signed 64-bit number. The
   specification has no limit. Hypothesis used: both times are below 2^64, as a `u64` is.
   `WalletTimesFit w` says it for the listing time and the event times of a wallet.

Everything else needs no hypothesis, because the model adds and multiplies whole numbers with
no limit, as the specification does.

## The bridge theorems

Each line reads: the model function equals the specification function on the encoded input.

No hypothesis:

| Theorem | Model function | Relation |
| --- | --- | --- |
| `contains_eq`, `in_cluster_eq` | `contains`, `in_cluster` | equal to membership in the finite set |
| `is_in_eq`, `is_out_eq`, `is_counted_eq`, `is_entered_eq` | the row filters | equal |
| `well_formed_iff` | `well_formed` | true exactly when `Measures.WellFormed` holds |
| `total_map`, `count_rows_map` | `total`, `count_rows` | equal, for two filters that agree on every row |
| `is_added_eq`, `is_destroy_eq` | the event filters | equal |
| `freeze_time_eq` | `freeze_time` (a loop) | equal to the smallest "added" time |
| `destroyed_where_eq`, `destroyed_before_eq`, `destroyed_up_to_eq` | the destroyed sums | equal |
| `total_in_eq`, `total_out_eq`, `out_before_eq`, `out_from_eq`, `in_after_listing_eq`, `intra_in_eq`, `intra_out_eq`, `entered_eq` | the wallet sums | equal |
| `out_after_listing_eq` | `out_after_listing` (signed subtraction) | equal to the specification's whole-number subtraction, read as a signed number |
| `roundHalfEven_div` | `round_half_even n d`, `d` not 0 | equal to `Measures.roundHalfEven (n / d)` |
| `share_eq`, `share_value` | `share` | `share p w = (Measures.share p w).map shareCode`, and `Measures.share p w = (share p w).map shareValue` |
| `sorted_copy_eq` | `sorted_copy` (insertion sort) | equal to the merge sort the specification uses |
| `median_eq`, `median_value` | `median` | `median xs = (Measures.median xs).map medianCode`, and `Measures.median xs = (median xs).map medianValue` |
| `has_flow_eq` | `has_flow` | equal |
| `excluded_count_eq` | `excluded_count` | equal |
| `sum_nat_map`, `sum_int_map` | `sum_nat`, `sum_int` | equal, for two functions that agree on every wallet |
| `entry_total_in_eq`, `entry_total_out_eq`, `entry_out_before_eq`, `entry_out_before_freeze_eq`, `entry_in_after_eq`, `entry_entered_eq` | the entry sums | equal |
| `any_frozen_eq`, `frozen_wallets_eq` | `any_frozen`, `frozen_wallets` | equal |
| `intra_in_all_eq`, `intra_out_all_eq` | `intra_in_all`, `intra_out_all` | equal |
| `label_of_eq`, `outside_out_eq`, `cash_out_amount_eq` | the cash-out parts | equal |
| `cash_out_share_eq` | `cash_out_share` | equal through `shareCode` |
| `DAY_MS_eq` | `DAY_MS` | equal to `Measures.dayMs` |

With a hypothesis:

| Theorem | Model function | Hypothesis, in plain words |
| --- | --- | --- |
| `to_signed_eq` | `to_signed x` equals `x` | `x` is below 2^127 |
| `signed_eq` | `signed` | the amount of the row is below 2^127 |
| `net_map` | `net` | every row amount is below 2^127 (`RowsSmall`), and the two filters agree |
| `lost_term_eq` | `lost_term a d` | `d` is below 2^127 |
| `balance_now_eq` | `balance_now` | every row amount is below 2^127, and what was destroyed up to the cutoff is below 2^127 |
| `balance_at_eq` | `balance_at` | every row amount is below 2^127, and what was destroyed before the limit is below 2^127 |
| `days_between_eq_of_fits` | `days_between` | the specification's day count is at least -2^63 and below 2^63 |
| `days_between_eq` | `days_between` | the listing time and the freeze time are below 2^64 |
| `days_listing_to_freeze_eq` | `days_listing_to_freeze` | the listing time and every event time are below 2^64 |
| `flow_of_eq` | `flow_of`, equal to `flowCode` of `Measures.flowOf` | `RowsSmall ts` and `EventsSmall evs` |
| `wallet_flow_eq` | `wallet_flow`, equal to `Measures.walletFlow` mapped by `flowCode` | `RowsSmall ts` and `EventsSmall evs` |
| `entry_balance_now_eq` | `entry_balance_now` | every wallet is small (`WalletSmall`) |
| `entry_flow_eq` | `entry_flow`, equal to `Measures.entryFlow` mapped by `entryFlowCode` | every wallet is small |
| `entry_median_days_eq` | `entry_median_days`, equal through `medianCode` | the listing time and the event times of every wallet are below 2^64 |

`entry_flow` in the model is one loop with running sums. `foldl_entryStep` first puts that
loop in closed form on the model alone (a sum over the wallets that have a flow), and
`entry_flow_eq` then compares the closed form with the specification.

Model functions with no counterpart in `Measures.lean`, so not bridged: `within_bound`,
`rowsAmount`, `eventsAmount`, `walletsAmount`, the `InRange` predicates and `BOUND`.

## The 23 theorems on the model

`Bridge.propertyN` states property N of `rust/core/REQUIREMENTS.md` on the functions of
`Spec.Model`, with the hypotheses the property states. Each is proved by rewriting the model
functions into the specification's by the bridge and applying the theorem of `Measures.lean`
in the last column. Where the proof needs less than the property states, the theorem in the
third column says the same with less. All 23 are proved.

| N | Hypotheses of `Bridge.propertyN` | Same fact with less | From |
| --- | --- | --- | --- |
| 1 | rows within the bound (not used) | `out_before_add_out_from`, no hypothesis | `outBefore_add_outFrom` |
| 2 | rows within the bound (not used) | `out_after_listing_eq_out_from`, no hypothesis | `outAfterListing_eq_outFrom` |
| 3 | rows and events within the bound; listing at most cutoff | `balance_now_split`: small rows, small events, listing at most cutoff | `balanceNow_eq_balanceAt_add` |
| 4 | rows within the bound (not used) | `total_in_eq_intra_add_outside`, no hypothesis | `totalIn_eq_intra_add_outside` |
| 5 | rows within the bound (not used) | `total_out_eq_intra_add_outside`, no hypothesis | `totalOut_eq_intra_add_outside` |
| 6 | wallets within the bound (not used) | `entry_total_in_add_intra`, no hypothesis | `entryTotalIn_add_intra` |
| 7 | wallets within the bound (not used) | `entry_total_out_add_intra`, no hypothesis | `entryTotalOut_add_intra` |
| 8 | rows and events within the bound; the asset is Stable or Native; every row well formed; balance now at least 0 | `total_out_le_entered`: small rows and a destroyed amount below 2^127 in place of the bound | `totalOut_le_entered` |
| 9 | rows within the bound (not used) | `out_before_le_total_out`, no hypothesis | `outBefore_le_totalOut` |
| 10 | wallets within the bound; the asset is Stable or Native; every row of every wallet well formed; `intra_in_all` at most `intra_out_all`; entry balance now at least 0 | `entry_total_out_le_entry_entered`: small wallets in place of the bound | `entryTotalOut_le_entryEntered` |
| 11 | wallets within the bound (not used) | `entry_out_before_le_entry_total_out`, no hypothesis | `entryOutBefore_le_entryTotalOut` |
| 12 | wallets within the bound (not used) | `entry_out_before_freeze_le_entry_total_out`, no hypothesis | `entryOutBeforeFreeze_le_entryTotalOut` |
| 13 | none: an input exists | `property13_figures` | computed on the model, see below |
| 14 | whole above 0; part at most whole; whole below 2^112 (not used) | `share_within`, without the 2^112 | `share_bounds` |
| 15 | rows and events within the bound; `ts2` a reordering of `ts`, `evs2` of `evs` | `wallet_flow_perm`: small rows and events in place of the bound | `walletFlow_perm` |
| 16 | wallets within the bound; `ws2` a reordering of `ws` | `entry_flow_perm`: small wallets in place of the bound | `entryFlow_perm` |
| 17 | `ts2` a reordering of `ts` | | `excludedCount_perm` |
| 18 | rows within the bound (not used); no service twice | `cash_out_sum_le_outside_out`, without the bound | `cashOut_sum_le_outsideOut` |
| 19 | listing and freeze below 2^64 | | `daysBetween_neg_iff` |
| 20 | listing and freeze below 2^64 | | `daysBetween_floor` |
| 21 | `values2` a reordering of `values` | | `median_perm` |
| 22 | none | `median_twice` | see below |
| 23 | `median values = some m` | | `median_between` |

Notes on four of them.

**Property 13.** `Measures.entry_bound_needs_cluster_condition` only says that an input
exists. An input cannot be taken out of a statement of that kind, so property 13 is not
derived from it. `property13_figures` computes the figures 0, 1 and 101 on the model for the
input of the requirements, which is the input the specification's proof uses (addresses 0, 5,
6, 7 and amounts 1, 100, 101). `property13_figures_measures` then moves the three figures
over the bridge to the specification's functions on the encoded input.

**Property 14.** From `Measures.share_bounds` (a fraction `q` between 0 and 1 within 1/20000
of `part / whole`) and `share_value` (`q` is `n / 10000`), cleared of denominators:
`n <= 10000` and `2 * |n * whole - 10000 * part| <= whole`.

**Properties 19 and 20.** The requirements say "any `u64`". The model takes any whole number,
so the 64 bits are a hypothesis here. They are needed: `property19_needs_64_bits` proves that
property 19 is false on the model for a listing time of (2^63 + 1) * 86400000 and a freeze
time of 0.

**Property 22.** The theorem of `Measures.lean` (`median_two_mul_int`: twice the median is
whole) is what the model's encoding already builds in, since the model returns twice the
median as a whole number. `median_twice` states the link: when the model returns `m`, the
specification's median is `q` with `2 * q = m`. `property22` proves the fuller statement of
the requirements directly on the model: the median is absent exactly for an empty list;
otherwise, with `s` a sorted reordering of the values and `n` their count, `m` is
`2 * s[n / 2]` for odd `n` and `s[n / 2 - 1] + s[n / 2]` for even `n`. That proof uses
`sorted_copy_eq` from the bridge and no theorem of `Measures.lean`, because `Measures.lean`
has no theorem that says this much.

## Against Aristotle's statements

`Spec/ContractsP1.lean` and `Spec/Properties9to14.lean` cannot be imported here: they need
`Spec/Rust.lean`, `Spec/Repr.lean`, the `SepLogic` files and Aristotle's own libraries. So the
shapes were compared by reading. Each of Aristotle's property statements is a conjunction of
contracts and one arithmetic statement about the model. The comparison is with that last
conjunct.

- Property 1 (`out_split_spec`), 9, 11, 12 and 14: `Bridge.property1`, `property9`,
  `property11`, `property12` and `property14` have the same statement as the arithmetic
  conjunct, binder for binder, the unused bound included.
- Property 13 (`property13_spec`): `Bridge.property13` is the conjunction of its last two
  conjuncts, with the same text. Its four definitions (`property13_row`, `property13_cluster`,
  `property13_wallets`, `property13_cutoff`) are restated in `Bridge.lean` with the same
  bodies, in namespace `Bridge` where Aristotle's are in namespace `Spec`. That they are the
  same is checked by reading; the kernel does not check it.

## Found false

Nothing in the bridge was found false as stated. Two equalities are false without their
hypothesis, and the file proves both, with the input and the two values.

1. `to_signed_clamps`: for an amount of 2^127 the model reads 2^127 - 1 and the specification
   reads 2^127. Any signed sum with such a row differs. A `u128` amount can be that large, so
   this input can reach the Rust function; the bound of 2^112 rules it out.
2. `days_between_differs_outside_64_bits`: for a listing time of (2^63 + 1) * 86400000 and a
   freeze time of 0 the model gives 0 and the specification gives -(2^63 + 1). This input
   cannot reach the Rust function, whose times are `u64`.

## Axioms

`lake env lean BridgeAxioms.lean` on 2026-12-16 walked the 258 declarations of the namespace
`Bridge` (the 159 theorems written in the file, the definitions, and what Lean generates for
them). The axioms they rest on, all together, are

    propext, Classical.choice, Quot.sound

and no declaration rests on any other. Per theorem, `#print axioms` gave one of four lines:
no axiom (`label_of_eq`), `[propext]`, `[propext, Quot.sound]`, or
`[propext, Classical.choice, Quot.sound]`. For the 23 properties:

- `[propext, Quot.sound]`: properties 1, 2, 9, 17, 22.
- `[propext, Classical.choice, Quot.sound]`: properties 3 to 8, 10 to 16, 18 to 21, 23.

## What is open, and why

1. Link 1 is as it was. The bridge says the model means the specification. That the Rust code
   returns the model's values rests on Aristotle's contracts, whose proofs are not here, and
   only for the functions and properties Aristotle has been asked about so far.
2. The comparison with Aristotle's statements is by reading, for the reason given above. A
   kernel check would need Aristotle's library in the build.
3. Property 13 is computed directly, since the specification's existence theorem gives no witness to use. See the note.
4. Properties 15 and 16 are proved with the bound, as the requirements state them. They hold
   on the model without it (a clamped sum is still the same in any order), but that fact does
   not come from `Measures.lean` through the bridge, so it is not proved here.
5. Properties 24 and 25 of the requirements are about the Rust code and are not among the 23
   theorems. Nothing here speaks to them.
