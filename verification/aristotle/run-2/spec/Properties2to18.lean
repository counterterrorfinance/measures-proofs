module

public import Spec.ContractsRows
public import Spec.ContractsEvents
public import Spec.ContractsWallet
public import Spec.ContractsEntry
public import Spec.ContractsCash
public import Spec.ContractsP1
public import Spec.ContractsHarness

@[expose] public section

/-!
# Properties 2, 3, 4, 5, 6, 7, 8, 10 and 18 of REQUIREMENTS.md

Each property is the conjunction of the contracts of the Rust functions it
names (so that, under each contract's conditions, the value returned by the
Rust function is the exact whole-number model of `Spec.Model`) with the
stated equation or inequality between these exact models, which are
unbounded `Nat` and `Int` values, under exactly the hypotheses of the
property.

The calls of `net`, `destroyed_where`, `total` and `sum_nat` with the
closures written in properties 3, 4, 6 and 7 are the functions of the crate
`measures_harness` (see `Spec.ContractsHarness`), which make exactly these
calls through the unchanged public API of `measures_core`. In the
statements, a closure is modelled by the Boolean or whole-number function
it computes, the same function as in the contract of the call.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
Property 2. `out_after_listing` and `out_from` meet their contracts, and for
every asset `a`, every listing time `listing` and all rows `ts` within the
bound, `out_after_listing(a, listing, ts) == out_from(a, listing, ts)` as
numbers.
-/
def property2_spec : Property := fun S =>
  -- out_after_listing meets its contract,
  out_after_listing_spec S ∧
  -- out_from meets its contract,
  out_from_spec S ∧
  -- and for any asset a, listing time and rows ts,
  (∀ (a : Asset) (listing : Nat) (ts : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- POSTCONDITIONS
    -- the outflow after listing, computed by subtraction, is the
    -- outflow from the listing time.
    out_after_listing a listing ts = (out_from a listing ts : Int))

/--
Property 3. `balance_now`, `balance_at`, `lost_term`, and `net` and
`destroyed_where` with the closures of the statement (the calls
`p3_net_from` and `p3_destroyed_between`) meet their contracts, and for
every asset `a`, all times `listing` and `cutoff` with `listing <= cutoff`
and all rows `ts` and events `evs` within the bound,
`balance_now(a, ts, evs, cutoff) == balance_at(a, listing, ts, evs) +
net(a, |t| listing <= t.time, ts) - lost_term(a, destroyed_where(|t|
listing <= t && t <= cutoff, evs))` as numbers.
-/
def property3_spec : Property := fun S =>
  -- balance_now meets its contract,
  balance_now_spec S ∧
  -- balance_at meets its contract,
  balance_at_spec S ∧
  -- net(a, |t| listing <= t.time, ts) meets its contract,
  p3_net_from_spec S ∧
  -- lost_term meets its contract,
  lost_term_spec S ∧
  -- destroyed_where(|t| listing <= t && t <= cutoff, evs) meets its
  -- contract,
  p3_destroyed_between_spec S ∧
  -- and for any asset a, times listing and cutoff, rows ts and events evs,
  (∀ (a : Asset) (listing cutoff : Nat) (ts : List Transfer) (evs : List Event),
    -- PRECONDITIONS
    -- if the rows and events are within the bound,
    RowsEventsWithinBound ts evs →
    -- and listing <= cutoff,
    listing ≤ cutoff →
    -- POSTCONDITIONS
    -- the balance now is the balance at listing, plus what moved from
    -- listing on, less what was destroyed from listing up to cutoff.
    balance_now a ts evs cutoff =
      balance_at a listing ts evs + net a (fun t => decide (listing ≤ t.time)) ts -
        lost_term a (destroyed_where (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs))

/--
Property 4. `total_in`, `intra_in`, `is_counted`, `is_in`, `in_cluster`, and
`total` with the closure of the statement (the call `p4_total_in_outside`)
meet their contracts, and for every asset `a`, every cluster and all rows
`ts` within the bound, `total_in(a, ts) == intra_in(a, cluster, ts) +
total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)` as
whole numbers.
-/
def property4_spec : Property := fun S =>
  -- total_in meets its contract,
  total_in_spec S ∧
  -- intra_in meets its contract,
  intra_in_spec S ∧
  -- is_counted meets its contract,
  is_counted_spec S ∧
  -- is_in meets its contract,
  is_in_spec S ∧
  -- in_cluster meets its contract,
  in_cluster_spec S ∧
  -- total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)
  -- meets its contract,
  p4_total_in_outside_spec S ∧
  -- and for any asset a, cluster and rows ts,
  (∀ (a : Asset) (cluster : List Addr) (ts : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- POSTCONDITIONS
    -- the inflow is the inflow from the cluster plus the inflow from
    -- outside it.
    total_in a ts = intra_in a cluster ts +
      total (fun t => is_counted a t && is_in t && !in_cluster cluster t) ts)

/--
Property 5. `total_out`, `intra_out` and `outside_out` meet their contracts,
and for every asset `a`, every cluster and all rows `ts` within the bound,
`total_out(a, ts) == intra_out(a, cluster, ts) + outside_out(a, cluster,
ts)` as whole numbers.
-/
def property5_spec : Property := fun S =>
  -- total_out meets its contract,
  total_out_spec S ∧
  -- intra_out meets its contract,
  intra_out_spec S ∧
  -- outside_out meets its contract,
  outside_out_spec S ∧
  -- and for any asset a, cluster and rows ts,
  (∀ (a : Asset) (cluster : List Addr) (ts : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- POSTCONDITIONS
    -- the outflow is the outflow to the cluster plus the outflow to
    -- outside it.
    total_out a ts = intra_out a cluster ts + outside_out a cluster ts)

/--
Property 6. `entry_total_in`, `intra_in`, `total_in`, and `sum_nat` with the
closures of the statement (the calls `p6_sum_intra_in` and
`p6_sum_total_in`) meet their contracts, and for every asset `a`, every
cluster and all wallets `ws` within the bound, `entry_total_in(a, cluster,
ws) + sum_nat(ws, |w| intra_in(a, cluster, w.transfers)) == sum_nat(ws, |w|
total_in(a, w.transfers))` as whole numbers.
-/
def property6_spec : Property := fun S =>
  -- entry_total_in meets its contract,
  entry_total_in_spec S ∧
  -- intra_in meets its contract,
  intra_in_spec S ∧
  -- total_in meets its contract,
  total_in_spec S ∧
  -- sum_nat(ws, |w| intra_in(a, cluster, w.transfers)) meets its contract,
  p6_sum_intra_in_spec S ∧
  -- sum_nat(ws, |w| total_in(a, w.transfers)) meets its contract,
  p6_sum_total_in_spec S ∧
  -- and for any asset a, cluster and wallets ws,
  (∀ (a : Asset) (cluster : List Addr) (ws : List WalletInput),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- POSTCONDITIONS
    -- the inflow of the entry plus what the wallets received from the
    -- cluster is the sum of the inflows of the wallets.
    entry_total_in a cluster ws + sum_nat ws (fun w => intra_in a cluster w.transfers) =
      sum_nat ws (fun w => total_in a w.transfers))

/--
Property 7. `entry_total_out`, `intra_out`, `total_out`, and `sum_nat` with
the closures of the statement (the calls `p7_sum_intra_out` and
`p7_sum_total_out`) meet their contracts, and for every asset `a`, every
cluster and all wallets `ws` within the bound, `entry_total_out(a, cluster,
ws) + sum_nat(ws, |w| intra_out(a, cluster, w.transfers)) == sum_nat(ws,
|w| total_out(a, w.transfers))` as whole numbers.
-/
def property7_spec : Property := fun S =>
  -- entry_total_out meets its contract,
  entry_total_out_spec S ∧
  -- intra_out meets its contract,
  intra_out_spec S ∧
  -- total_out meets its contract,
  total_out_spec S ∧
  -- sum_nat(ws, |w| intra_out(a, cluster, w.transfers)) meets its contract,
  p7_sum_intra_out_spec S ∧
  -- sum_nat(ws, |w| total_out(a, w.transfers)) meets its contract,
  p7_sum_total_out_spec S ∧
  -- and for any asset a, cluster and wallets ws,
  (∀ (a : Asset) (cluster : List Addr) (ws : List WalletInput),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- POSTCONDITIONS
    -- the outflow of the entry plus what the wallets sent to the cluster
    -- is the sum of the outflows of the wallets.
    entry_total_out a cluster ws + sum_nat ws (fun w => intra_out a cluster w.transfers) =
      sum_nat ws (fun w => total_out a w.transfers))

/--
Property 8. `total_out`, `entered`, `well_formed` and `balance_now` meet
their contracts, and for every asset `a` that is `Asset::Stable` or
`Asset::Native`, every cutoff and all rows `ts` and events `evs` within the
bound, if every row of `ts` is well formed and
`0 <= balance_now(a, ts, evs, cutoff)`, then `total_out(a, ts) <=
entered(a, ts)` as whole numbers.
-/
def property8_spec : Property := fun S =>
  -- total_out meets its contract,
  total_out_spec S ∧
  -- entered meets its contract,
  entered_spec S ∧
  -- well_formed meets its contract,
  well_formed_spec S ∧
  -- balance_now meets its contract,
  balance_now_spec S ∧
  -- and for any asset a, cutoff, rows ts and events evs,
  (∀ (a : Asset) (cutoff : Nat) (ts : List Transfer) (evs : List Event),
    -- PRECONDITIONS
    -- if the rows and events are within the bound,
    RowsEventsWithinBound ts evs →
    -- a is `Asset::Stable` or `Asset::Native`,
    (a = Asset.Stable ∨ a = Asset.Native) →
    -- every row of ts is well formed,
    (∀ t ∈ ts, well_formed t = true) →
    -- and the balance now is not negative,
    0 ≤ balance_now a ts evs cutoff →
    -- POSTCONDITIONS
    -- the counted outflow is at most what entered.
    total_out a ts ≤ entered a ts)

/--
Property 10. `entry_total_out`, `entry_entered`, `well_formed`,
`intra_in_all`, `intra_out_all` and `entry_balance_now` meet their
contracts, and for every asset `a` that is `Asset::Stable` or
`Asset::Native`, every cluster, every cutoff and all wallets `ws` within the
bound, if every row of every wallet is well formed,
`intra_in_all(a, cluster, ws) <= intra_out_all(a, cluster, ws)` and
`0 <= entry_balance_now(a, ws, cutoff)`, then `entry_total_out(a, cluster,
ws) <= entry_entered(a, cluster, ws)` as whole numbers.
-/
def property10_spec : Property := fun S =>
  -- entry_total_out meets its contract,
  entry_total_out_spec S ∧
  -- entry_entered meets its contract,
  entry_entered_spec S ∧
  -- well_formed meets its contract,
  well_formed_spec S ∧
  -- intra_in_all meets its contract,
  intra_in_all_spec S ∧
  -- intra_out_all meets its contract,
  intra_out_all_spec S ∧
  -- entry_balance_now meets its contract,
  entry_balance_now_spec S ∧
  -- and for any asset a, cluster, cutoff and wallets ws,
  (∀ (a : Asset) (cluster : List Addr) (cutoff : Nat) (ws : List WalletInput),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- a is `Asset::Stable` or `Asset::Native`,
    (a = Asset.Stable ∨ a = Asset.Native) →
    -- every row of every wallet is well formed,
    (∀ w ∈ ws, ∀ t ∈ w.transfers, well_formed t = true) →
    -- the payments in from the cluster are at most the payments out to
    -- it,
    intra_in_all a cluster ws ≤ intra_out_all a cluster ws →
    -- and the balance now of the entry is not negative,
    0 ≤ entry_balance_now a ws cutoff →
    -- POSTCONDITIONS
    -- the outflow to outside the cluster is at most what entered from
    -- outside it.
    entry_total_out a cluster ws ≤ entry_entered a cluster ws)

/--
Property 18. `cash_out_amount`, `outside_out` and `label_of` meet their
contracts, and for every asset `a`, every cluster, all pairs `labels`, all
rows `ts` within the bound and every list `services` of `Service` values
with no value twice, the sum over every `s` in `services` of
`cash_out_amount(a, cluster, labels, s, ts)` is at most
`outside_out(a, cluster, ts)` as whole numbers.
-/
def property18_spec : Property := fun S =>
  -- cash_out_amount meets its contract,
  cash_out_amount_spec S ∧
  -- outside_out meets its contract,
  outside_out_spec S ∧
  -- label_of meets its contract,
  label_of_spec S ∧
  -- and for any asset a, cluster, pairs labels, rows ts and services,
  (∀ (a : Asset) (cluster : List Addr) (labels : List (Addr × Service))
      (services : List Service) (ts : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- and no service is in the list twice,
    services.Nodup →
    -- POSTCONDITIONS
    -- the cash-out amounts of the services add up to at most the
    -- outflow to outside the cluster.
    (services.map fun s => cash_out_amount a cluster labels s ts).sum ≤
      outside_out a cluster ts)

end Spec
