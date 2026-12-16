module

public import Spec.ContractsRows
public import Spec.ContractsEntry
public import Spec.ContractsShares
public import Spec.ContractsP1

@[expose] public section

/-!
# Properties 9, 11, 12, 13 and 14 of REQUIREMENTS.md

Each property is the conjunction of the contracts of the Rust functions it
names (so that, under each contract's conditions, the value returned by the
Rust function is the exact whole-number model of `Spec.Model`) with the
stated inequality between these exact models, which are unbounded `Nat` and
`Int` values.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
Property 9. `out_before` and `total_out` meet their contracts, and for every
asset `a`, every limit `limit` and all rows `ts` within the bound,
`out_before(a, limit, ts) <= total_out(a, ts)` as whole numbers.
-/
def property9_spec : Property := fun S =>
  -- out_before meets its contract,
  out_before_spec S ∧
  -- total_out meets its contract,
  total_out_spec S ∧
  -- and for any asset a, limit and rows ts,
  (∀ (a : Asset) (limit : Nat) (ts : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- POSTCONDITIONS
    -- the outflow before limit is at most the whole outflow.
    out_before a limit ts ≤ total_out a ts)

/--
Property 11. `entry_out_before` and `entry_total_out` meet their contracts,
and for every asset `a`, every cluster `cluster` and all wallets `ws` within
the bound, `entry_out_before(a, cluster, ws) <= entry_total_out(a, cluster,
ws)` as whole numbers.
-/
def property11_spec : Property := fun S =>
  -- entry_out_before meets its contract,
  entry_out_before_spec S ∧
  -- entry_total_out meets its contract,
  entry_total_out_spec S ∧
  -- and for any asset a, cluster and wallets ws,
  (∀ (a : Asset) (cluster : List Addr) (ws : List WalletInput),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- POSTCONDITIONS
    -- the outflow before listing is at most the whole outflow.
    entry_out_before a cluster ws ≤ entry_total_out a cluster ws)

/--
Property 12. `entry_out_before_freeze` and `entry_total_out` meet their
contracts, and for every asset `a`, every cluster `cluster` and all wallets
`ws` within the bound, `entry_out_before_freeze(a, cluster, ws) <=
entry_total_out(a, cluster, ws)` as whole numbers.
-/
def property12_spec : Property := fun S =>
  -- entry_out_before_freeze meets its contract,
  entry_out_before_freeze_spec S ∧
  -- entry_total_out meets its contract,
  entry_total_out_spec S ∧
  -- and for any asset a, cluster and wallets ws,
  (∀ (a : Asset) (cluster : List Addr) (ws : List WalletInput),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- POSTCONDITIONS
    -- the outflow before freeze is at most the whole outflow.
    entry_out_before_freeze a cluster ws ≤ entry_total_out a cluster ws)

/-- The row of property 13 with the given counterparty, direction and
amount: wallet `Addr(0)`, asset `Asset::Stable`, kind `Kind::Transfer`,
time 0 and no exclusion. -/
def property13_row (c : Nat) (d : Direction) (amount : Nat) : Transfer :=
  { wallet := ⟨0⟩, asset := Asset.Stable, direction := d, counterparty := some ⟨c⟩,
    amount := amount, time := 0, kind := Kind.Transfer, excluded := none }

/-- The cluster of property 13: `[Addr(7)]`. -/
def property13_cluster : List Addr := [⟨7⟩]

/-- The wallets of property 13: one wallet with listing time 0, no events and
three rows: incoming from `Addr(5)` with amount 1, incoming from `Addr(7)`
with amount 100, and outgoing to `Addr(6)` with amount 101. -/
def property13_wallets : List WalletInput :=
  [{ transfers := [property13_row 5 Direction.Incoming 1,
                   property13_row 7 Direction.Incoming 100,
                   property13_row 6 Direction.Outgoing 101],
     listing := 0, events := [] }]

/-- The cutoff of property 13: 0. -/
def property13_cutoff : Nat := 0

/--
Property 13. `well_formed`, `entry_balance_now`, `entry_entered` and
`entry_total_out` meet their contracts, and there are a cluster, a list of
wallets `ws` within the bound and a cutoff, all made of values that fit
their Rust types, such that every row of every wallet is well formed,
`0 <= entry_balance_now(Asset::Stable, ws, cutoff)` and
`entry_entered(Asset::Stable, cluster, ws) < entry_total_out(Asset::Stable,
cluster, ws)`. The input of REQUIREMENTS.md (`property13_cluster`,
`property13_wallets`, `property13_cutoff`) is such an input, with the three
figures 0, 1 and 101.
-/
def property13_spec : Property := fun S =>
  -- well_formed meets its contract,
  well_formed_spec S ∧
  -- entry_balance_now meets its contract,
  entry_balance_now_spec S ∧
  -- entry_entered meets its contract,
  entry_entered_spec S ∧
  -- entry_total_out meets its contract,
  entry_total_out_spec S ∧
  -- there are a cluster, wallets ws and a cutoff
  (∃ (cluster : List Addr) (ws : List WalletInput) (cutoff : Nat),
    -- whose addresses are `u32`s,
    (∀ c ∈ cluster, c.val < 2 ^ 32) ∧
    -- whose rows fit their Rust types,
    (∀ w ∈ ws, ∀ t ∈ w.transfers, t.InRange) ∧
    -- whose listing times are `u64`s and events fit their Rust types,
    (∀ w ∈ ws, w.listing < 2 ^ 64 ∧ ∀ e ∈ w.events, e.InRange) ∧
    -- with a `u64` cutoff,
    cutoff < 2 ^ 64 ∧
    -- with the wallets within the bound,
    WithinBound ws ∧
    -- every row of every wallet well formed,
    (∀ w ∈ ws, ∀ t ∈ w.transfers, well_formed t = true) ∧
    -- a balance now that is not negative,
    0 ≤ entry_balance_now Asset.Stable ws cutoff ∧
    -- and more outflow to outside the cluster than entered from outside.
    entry_entered Asset.Stable cluster ws < entry_total_out Asset.Stable cluster ws) ∧
  -- and the input of REQUIREMENTS.md is within the bound, has only well
  -- formed rows and gives the figures 0, 1 and 101.
  (WithinBound property13_wallets ∧
    (∀ w ∈ property13_wallets, ∀ t ∈ w.transfers, well_formed t = true) ∧
    entry_balance_now Asset.Stable property13_wallets property13_cutoff = 0 ∧
    entry_entered Asset.Stable property13_cluster property13_wallets = 1 ∧
    entry_total_out Asset.Stable property13_cluster property13_wallets = 101)

/--
Property 14. `round_half_even` and `share` meet their contracts, and for all
whole numbers `part` and `whole` with `0 < whole`, `part <= whole` and
`whole < 2 ^ 112`, `share(part, whole)` is `Some(n)` for a number `n` with
`n <= 10000` and `2 * |n * whole - 10000 * part| <= whole`.
-/
def property14_spec : Property := fun S =>
  -- round_half_even meets its contract,
  round_half_even_spec S ∧
  -- share meets its contract,
  share_spec S ∧
  -- and for any part and whole,
  (∀ (part whole : Nat),
    -- PRECONDITIONS
    -- if the whole is positive,
    0 < whole →
    -- the part is at most the whole,
    part ≤ whole →
    -- and the whole is less than 2 ^ 112,
    whole < 2 ^ 112 →
    -- POSTCONDITIONS
    -- the share is some n
    ∃ n : Nat, share part whole = some n ∧
      -- with n at most 10000,
      n ≤ 10000 ∧
      -- and within half a ten-thousandth of part / whole
      -- (`natAbs` is the absolute value of an integer).
      2 * ((n : Int) * whole - 10000 * part).natAbs ≤ whole)

end Spec
