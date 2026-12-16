module

public import Spec.ContractsP1
public import Spec.ContractsRows
public import Spec.ContractsEvents
public import Spec.ContractsWallet
public import Spec.ContractsEntry
public import Spec.ContractsCash
public import Spec.ContractsMedian

@[expose] public section

/-!
# Property 25 of REQUIREMENTS.md

Property 25 is stated separately for each of its twenty functions. Each
statement is the conjunction of the contract of the Rust function (so that,
under the contract's conditions, the value returned by the Rust function is
the exact whole-number model of `Spec.Model`) with the equation between the
exact models for the original and the reordered input.

"A reordering" of a slice is `List.Perm`: the same elements, each the same
number of times, in any order. The reordering of a list of wallets is
`WalletsReordered` below: the wallets are reordered, then the rows and the
events inside each wallet are reordered, and each wallet keeps its listing
time.

The bound hypothesis is the one the requirements give for the kind of input
the function takes: `WithinBound ws` for wallets, `RowsEventsWithinBound ts
evs` for rows and events passed on their own, `RowsWithinBound ts` for rows
passed with no events. Where the contract of the function does not need the
bound (its result is exact for every input), the statement is made without
it, which is stronger. Where the contract needs it, the statement also
concludes that the reordered input is within the bound, so that the contract
applies to both calls. All other arguments are any values, the same on both
sides.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
`ws2` is made from `ws` by reordering the wallets, then reordering the rows
and the events inside each wallet, each wallet keeping its listing time:
there is a reordering `ws1` of the wallets `ws` such that `ws2` has, place by
place, a wallet with the same listing time as the wallet of `ws1`, a
reordering of its rows and a reordering of its events. (A wallet has exactly
these three fields: its rows, its listing time and its events.)
-/
def WalletsReordered (ws ws2 : List WalletInput) : Prop :=
  ∃ ws1 : List WalletInput, ws1.Perm ws ∧
    List.Forall₂ (fun w1 w2 => w2.listing = w1.listing ∧
      w2.transfers.Perm w1.transfers ∧ w2.events.Perm w1.events) ws1 ws2

/--
Property 25 for `entry_flow`. `entry_flow` meets its contract, and for every
asset `a`, cluster and cutoff, all wallets `ws` within the bound and every
`ws2` made from `ws` by reordering the wallets and the rows and events inside
each wallet, the wallets `ws2` are within the bound too and
`entry_flow(a, ws, cluster, cutoff) == entry_flow(a, ws2, cluster, cutoff)`.
-/
def property25_entry_flow_spec : Property := fun S =>
  -- entry_flow meets its contract,
  entry_flow_spec S ∧
  -- and for any asset a, wallets ws and ws2, cluster and cutoff,
  (∀ (a : Asset) (ws ws2 : List WalletInput) (cluster : List Addr) (cutoff : Nat),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- and ws2 is made from ws by reordering the wallets and the rows and
    -- events inside each wallet, each wallet keeping its listing time,
    WalletsReordered ws ws2 →
    -- POSTCONDITIONS
    -- the wallets ws2 are within the bound,
    WithinBound ws2 ∧
    -- and the flow of the entry is the same for both orders.
    entry_flow a ws cluster cutoff = entry_flow a ws2 cluster cutoff)

/--
Property 25 for `entry_median_days`. `entry_median_days` meets its contract,
and for all wallets `ws` and every `ws2` made from `ws` by reordering the
wallets and the rows and events inside each wallet,
`entry_median_days(ws) == entry_median_days(ws2)`. The contract gives the
exact result for every input, so no bound is needed.
-/
def property25_entry_median_days_spec : Property := fun S =>
  -- entry_median_days meets its contract,
  entry_median_days_spec S ∧
  -- and for any wallets ws and ws2,
  (∀ (ws ws2 : List WalletInput),
    -- PRECONDITIONS
    -- if ws2 is made from ws by reordering the wallets and the rows and
    -- events inside each wallet, each wallet keeping its listing time,
    WalletsReordered ws ws2 →
    -- POSTCONDITIONS
    -- twice the median day count is the same for both orders.
    entry_median_days ws = entry_median_days ws2)

/--
Property 25 for `frozen_wallets`. `frozen_wallets` meets its contract, and
for all wallets `ws` and every `ws2` made from `ws` by reordering the wallets
and the rows and events inside each wallet,
`frozen_wallets(ws) == frozen_wallets(ws2)`. The contract gives the exact
result for every input, so no bound is needed.
-/
def property25_frozen_wallets_spec : Property := fun S =>
  -- frozen_wallets meets its contract,
  frozen_wallets_spec S ∧
  -- and for any wallets ws and ws2,
  (∀ (ws ws2 : List WalletInput),
    -- PRECONDITIONS
    -- if ws2 is made from ws by reordering the wallets and the rows and
    -- events inside each wallet, each wallet keeping its listing time,
    WalletsReordered ws ws2 →
    -- POSTCONDITIONS
    -- the number of frozen wallets is the same for both orders.
    frozen_wallets ws = frozen_wallets ws2)

/--
Property 25 for `any_frozen`. `any_frozen` meets its contract, and for all
wallets `ws` and every `ws2` made from `ws` by reordering the wallets and the
rows and events inside each wallet, `any_frozen(ws) == any_frozen(ws2)`. The
contract gives the exact result for every input, so no bound is needed.
-/
def property25_any_frozen_spec : Property := fun S =>
  -- any_frozen meets its contract,
  any_frozen_spec S ∧
  -- and for any wallets ws and ws2,
  (∀ (ws ws2 : List WalletInput),
    -- PRECONDITIONS
    -- if ws2 is made from ws by reordering the wallets and the rows and
    -- events inside each wallet, each wallet keeping its listing time,
    WalletsReordered ws ws2 →
    -- POSTCONDITIONS
    -- whether some wallet is frozen is the same for both orders.
    any_frozen ws = any_frozen ws2)

/--
Property 25 for `freeze_time`. `freeze_time` meets its contract, and for all
events `evs` and every reordering `evs2` of `evs`,
`freeze_time(evs) == freeze_time(evs2)`. The contract gives the exact result
for every input, so no bound is needed.
-/
def property25_freeze_time_spec : Property := fun S =>
  -- freeze_time meets its contract,
  freeze_time_spec S ∧
  -- and for any events evs and evs2,
  (∀ (evs evs2 : List Event),
    -- PRECONDITIONS
    -- if evs2 is a reordering of evs,
    evs2.Perm evs →
    -- POSTCONDITIONS
    -- the freeze time is the same for both orders.
    freeze_time evs = freeze_time evs2)

/--
Property 25 for `days_listing_to_freeze`. `days_listing_to_freeze` meets its
contract, and for every listing time, all events `evs` and every reordering
`evs2` of `evs`, `days_listing_to_freeze(listing, evs) ==
days_listing_to_freeze(listing, evs2)`. The contract gives the exact result
for every input, so no bound is needed.
-/
def property25_days_listing_to_freeze_spec : Property := fun S =>
  -- days_listing_to_freeze meets its contract,
  days_listing_to_freeze_spec S ∧
  -- and for any listing time and events evs and evs2,
  (∀ (listing : Nat) (evs evs2 : List Event),
    -- PRECONDITIONS
    -- if evs2 is a reordering of evs,
    evs2.Perm evs →
    -- POSTCONDITIONS
    -- the day count to the freeze time is the same for both orders.
    days_listing_to_freeze listing evs = days_listing_to_freeze listing evs2)

/--
Property 25 for `cash_out_amount`. `cash_out_amount` meets its contract, and
for every asset `a`, cluster, labels and service `s`, all rows `ts` within
the bound and every reordering `ts2` of `ts`, the rows `ts2` are within the
bound too and `cash_out_amount(a, cluster, labels, s, ts) ==
cash_out_amount(a, cluster, labels, s, ts2)`.
-/
def property25_cash_out_amount_spec : Property := fun S =>
  -- cash_out_amount meets its contract,
  cash_out_amount_spec S ∧
  -- and for any asset a, cluster, labels, service s and rows ts and ts2,
  (∀ (a : Asset) (cluster : List Addr) (labels : List (Addr × Service)) (s : Service)
      (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the cash-out amount is the same for both orders.
    cash_out_amount a cluster labels s ts = cash_out_amount a cluster labels s ts2)

/--
Property 25 for `cash_out_share`. `cash_out_share` meets its contract, and
for every asset `a`, cluster, labels and service `s`, all rows `ts` within
the bound and every reordering `ts2` of `ts`, the rows `ts2` are within the
bound too and `cash_out_share(a, cluster, labels, s, ts) ==
cash_out_share(a, cluster, labels, s, ts2)`.
-/
def property25_cash_out_share_spec : Property := fun S =>
  -- cash_out_share meets its contract,
  cash_out_share_spec S ∧
  -- and for any asset a, cluster, labels, service s and rows ts and ts2,
  (∀ (a : Asset) (cluster : List Addr) (labels : List (Addr × Service)) (s : Service)
      (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the cash-out share is the same for both orders.
    cash_out_share a cluster labels s ts = cash_out_share a cluster labels s ts2)

/--
Property 25 for `outside_out`. `outside_out` meets its contract, and for
every asset `a` and cluster, all rows `ts` within the bound and every
reordering `ts2` of `ts`, the rows `ts2` are within the bound too and
`outside_out(a, cluster, ts) == outside_out(a, cluster, ts2)`.
-/
def property25_outside_out_spec : Property := fun S =>
  -- outside_out meets its contract,
  outside_out_spec S ∧
  -- and for any asset a, cluster and rows ts and ts2,
  (∀ (a : Asset) (cluster : List Addr) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the outflow outside the cluster is the same for both orders.
    outside_out a cluster ts = outside_out a cluster ts2)

/--
Property 25 for `entered`. `entered` meets its contract, and for every asset
`a`, all rows `ts` within the bound and every reordering `ts2` of `ts`, the
rows `ts2` are within the bound too and `entered(a, ts) == entered(a, ts2)`.
-/
def property25_entered_spec : Property := fun S =>
  -- entered meets its contract,
  entered_spec S ∧
  -- and for any asset a and rows ts and ts2,
  (∀ (a : Asset) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the value that entered is the same for both orders.
    entered a ts = entered a ts2)

/--
Property 25 for `total_in`. `total_in` meets its contract, and for every
asset `a`, all rows `ts` within the bound and every reordering `ts2` of `ts`,
the rows `ts2` are within the bound too and
`total_in(a, ts) == total_in(a, ts2)`.
-/
def property25_total_in_spec : Property := fun S =>
  -- total_in meets its contract,
  total_in_spec S ∧
  -- and for any asset a and rows ts and ts2,
  (∀ (a : Asset) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the counted inflow is the same for both orders.
    total_in a ts = total_in a ts2)

/--
Property 25 for `total_out`. `total_out` meets its contract, and for every
asset `a`, all rows `ts` within the bound and every reordering `ts2` of `ts`,
the rows `ts2` are within the bound too and
`total_out(a, ts) == total_out(a, ts2)`.
-/
def property25_total_out_spec : Property := fun S =>
  -- total_out meets its contract,
  total_out_spec S ∧
  -- and for any asset a and rows ts and ts2,
  (∀ (a : Asset) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the counted outflow is the same for both orders.
    total_out a ts = total_out a ts2)

/--
Property 25 for `out_before`. `out_before` meets its contract, and for every
asset `a` and limit, all rows `ts` within the bound and every reordering
`ts2` of `ts`, the rows `ts2` are within the bound too and
`out_before(a, limit, ts) == out_before(a, limit, ts2)`.
-/
def property25_out_before_spec : Property := fun S =>
  -- out_before meets its contract,
  out_before_spec S ∧
  -- and for any asset a, limit and rows ts and ts2,
  (∀ (a : Asset) (limit : Nat) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the outflow before the limit is the same for both orders.
    out_before a limit ts = out_before a limit ts2)

/--
Property 25 for `out_from`. `out_from` meets its contract, and for every
asset `a` and limit, all rows `ts` within the bound and every reordering
`ts2` of `ts`, the rows `ts2` are within the bound too and
`out_from(a, limit, ts) == out_from(a, limit, ts2)`.
-/
def property25_out_from_spec : Property := fun S =>
  -- out_from meets its contract,
  out_from_spec S ∧
  -- and for any asset a, limit and rows ts and ts2,
  (∀ (a : Asset) (limit : Nat) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the outflow from the limit on is the same for both orders.
    out_from a limit ts = out_from a limit ts2)

/--
Property 25 for `in_after_listing`. `in_after_listing` meets its contract,
and for every asset `a` and listing time, all rows `ts` within the bound and
every reordering `ts2` of `ts`, the rows `ts2` are within the bound too and
`in_after_listing(a, listing, ts) == in_after_listing(a, listing, ts2)`.
-/
def property25_in_after_listing_spec : Property := fun S =>
  -- in_after_listing meets its contract,
  in_after_listing_spec S ∧
  -- and for any asset a, listing time and rows ts and ts2,
  (∀ (a : Asset) (listing : Nat) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the inflow from the listing time on is the same for both orders.
    in_after_listing a listing ts = in_after_listing a listing ts2)

/--
Property 25 for `intra_in`. `intra_in` meets its contract, and for every
asset `a` and cluster, all rows `ts` within the bound and every reordering
`ts2` of `ts`, the rows `ts2` are within the bound too and
`intra_in(a, cluster, ts) == intra_in(a, cluster, ts2)`.
-/
def property25_intra_in_spec : Property := fun S =>
  -- intra_in meets its contract,
  intra_in_spec S ∧
  -- and for any asset a, cluster and rows ts and ts2,
  (∀ (a : Asset) (cluster : List Addr) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the inflow from the cluster is the same for both orders.
    intra_in a cluster ts = intra_in a cluster ts2)

/--
Property 25 for `intra_out`. `intra_out` meets its contract, and for every
asset `a` and cluster, all rows `ts` within the bound and every reordering
`ts2` of `ts`, the rows `ts2` are within the bound too and
`intra_out(a, cluster, ts) == intra_out(a, cluster, ts2)`.
-/
def property25_intra_out_spec : Property := fun S =>
  -- intra_out meets its contract,
  intra_out_spec S ∧
  -- and for any asset a, cluster and rows ts and ts2,
  (∀ (a : Asset) (cluster : List Addr) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the reordered rows are within the bound,
    RowsWithinBound ts2 ∧
    -- and the outflow to the cluster is the same for both orders.
    intra_out a cluster ts = intra_out a cluster ts2)

/--
Property 25 for `balance_now`. `balance_now` meets its contract, and for
every asset `a` and cutoff, all rows `ts` and events `evs` within the bound,
every reordering `ts2` of `ts` and every reordering `evs2` of `evs`, the
reordered rows and events are within the bound too and
`balance_now(a, ts, evs, cutoff) == balance_now(a, ts2, evs2, cutoff)`.
-/
def property25_balance_now_spec : Property := fun S =>
  -- balance_now meets its contract,
  balance_now_spec S ∧
  -- and for any asset a, rows ts and ts2, events evs and evs2 and cutoff,
  (∀ (a : Asset) (ts ts2 : List Transfer) (evs evs2 : List Event) (cutoff : Nat),
    -- PRECONDITIONS
    -- if the rows and events are within the bound,
    RowsEventsWithinBound ts evs →
    -- ts2 is a reordering of ts,
    ts2.Perm ts →
    -- and evs2 is a reordering of evs,
    evs2.Perm evs →
    -- POSTCONDITIONS
    -- the reordered rows and events are within the bound,
    RowsEventsWithinBound ts2 evs2 ∧
    -- and the balance now is the same for both orders.
    balance_now a ts evs cutoff = balance_now a ts2 evs2 cutoff)

/--
Property 25 for `balance_at`. `balance_at` meets its contract, and for every
asset `a` and limit, all rows `ts` and events `evs` within the bound, every
reordering `ts2` of `ts` and every reordering `evs2` of `evs`, the reordered
rows and events are within the bound too and
`balance_at(a, limit, ts, evs) == balance_at(a, limit, ts2, evs2)`.
-/
def property25_balance_at_spec : Property := fun S =>
  -- balance_at meets its contract,
  balance_at_spec S ∧
  -- and for any asset a, limit, rows ts and ts2 and events evs and evs2,
  (∀ (a : Asset) (limit : Nat) (ts ts2 : List Transfer) (evs evs2 : List Event),
    -- PRECONDITIONS
    -- if the rows and events are within the bound,
    RowsEventsWithinBound ts evs →
    -- ts2 is a reordering of ts,
    ts2.Perm ts →
    -- and evs2 is a reordering of evs,
    evs2.Perm evs →
    -- POSTCONDITIONS
    -- the reordered rows and events are within the bound,
    RowsEventsWithinBound ts2 evs2 ∧
    -- and the balance at the limit is the same for both orders.
    balance_at a limit ts evs = balance_at a limit ts2 evs2)

/--
Property 25 for `has_flow`. `has_flow` meets its contract, and for every
asset `a` and cutoff, all rows `ts` and events `evs`, every reordering `ts2`
of `ts` and every reordering `evs2` of `evs`,
`has_flow(a, ts, evs, cutoff) == has_flow(a, ts2, evs2, cutoff)`. The
contract gives the exact result for every input, so no bound is needed.
-/
def property25_has_flow_spec : Property := fun S =>
  -- has_flow meets its contract,
  has_flow_spec S ∧
  -- and for any asset a, rows ts and ts2, events evs and evs2 and cutoff,
  (∀ (a : Asset) (ts ts2 : List Transfer) (evs evs2 : List Event) (cutoff : Nat),
    -- PRECONDITIONS
    -- if ts2 is a reordering of ts,
    ts2.Perm ts →
    -- and evs2 is a reordering of evs,
    evs2.Perm evs →
    -- POSTCONDITIONS
    -- whether the wallet has a flow is the same for both orders.
    has_flow a ts evs cutoff = has_flow a ts2 evs2 cutoff)

end Spec
