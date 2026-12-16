module

public import Spec.ContractsRows
public import Spec.ContractsEvents
public import Spec.ContractsWallet
public import Spec.ContractsEntry
public import Spec.ContractsMedian

@[expose] public section

/-!
# Properties 15, 16, 17, 19, 20, 21, 22 and 23 of REQUIREMENTS.md

Each property is the conjunction of the contracts of the Rust functions it
names (so that, under each contract's conditions, the value returned by the
Rust function is the exact whole-number model of `Spec.Model`) with the
stated equation, inequality or equivalence between these exact models,
which are unbounded `Nat` and `Int` values, under exactly the hypotheses of
the property.

"A reordering" of a slice is `List.Perm`: the same elements, each the same
number of times, in any order. Where the contract of a function asks for
the input to be within the bound, the statement also concludes that the
reordered input is within the bound, so that the contract applies to both
calls.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
Property 15. `wallet_flow` meets its contract, and for every asset `a`,
listing time `listing`, cluster and cutoff, all rows `ts` and events `evs`
within the bound, every reordering `ts2` of `ts` and every reordering `evs2`
of `evs`, the reordered rows and events are within the bound too and
`wallet_flow(a, ts, listing, evs, cluster, cutoff) ==
wallet_flow(a, ts2, listing, evs2, cluster, cutoff)`.
-/
def property15_spec : Property := fun S =>
  -- wallet_flow meets its contract,
  wallet_flow_spec S ∧
  -- and for any asset a, rows ts and ts2, listing time, events evs and
  -- evs2, cluster and cutoff,
  (∀ (a : Asset) (ts ts2 : List Transfer) (listing : Nat) (evs evs2 : List Event)
      (cluster : List Addr) (cutoff : Nat),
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
    -- and the flow of the wallet is the same for both orders.
    wallet_flow a ts listing evs cluster cutoff =
      wallet_flow a ts2 listing evs2 cluster cutoff)

/--
Property 16. `entry_flow` meets its contract, and for every asset `a`,
cluster and cutoff, all wallets `ws` within the bound and every reordering
`ws2` of `ws`, the reordered wallets are within the bound too and
`entry_flow(a, ws, cluster, cutoff) == entry_flow(a, ws2, cluster, cutoff)`.
-/
def property16_spec : Property := fun S =>
  -- entry_flow meets its contract,
  entry_flow_spec S ∧
  -- and for any asset a, wallets ws and ws2, cluster and cutoff,
  (∀ (a : Asset) (ws ws2 : List WalletInput) (cluster : List Addr) (cutoff : Nat),
    -- PRECONDITIONS
    -- if the wallets are within the bound,
    WithinBound ws →
    -- and ws2 is a reordering of ws,
    ws2.Perm ws →
    -- POSTCONDITIONS
    -- the reordered wallets are within the bound,
    WithinBound ws2 ∧
    -- and the flow of the entry is the same for both orders.
    entry_flow a ws cluster cutoff = entry_flow a ws2 cluster cutoff)

/--
Property 17. `excluded_count` meets its contract, and for every exclusion
`x`, all rows `ts` and every reordering `ts2` of `ts`,
`excluded_count(x, ts) == excluded_count(x, ts2)`.
-/
def property17_spec : Property := fun S =>
  -- excluded_count meets its contract,
  excluded_count_spec S ∧
  -- and for any exclusion x and rows ts and ts2,
  (∀ (x : Exclusion) (ts ts2 : List Transfer),
    -- PRECONDITIONS
    -- if ts2 is a reordering of ts,
    ts2.Perm ts →
    -- POSTCONDITIONS
    -- the count of rows excluded for reason x is the same for both orders.
    excluded_count x ts = excluded_count x ts2)

/--
Property 19. `days_between` meets its contract, and for all `u64` values
`listing` and `freeze`, `days_between(listing, freeze) < 0` if and only if
`freeze < listing`.
-/
def property19_spec : Property := fun S =>
  -- days_between meets its contract,
  days_between_spec S ∧
  -- and for any listing time and freeze time,
  (∀ (listing freeze : Nat),
    -- PRECONDITIONS
    -- if listing is a `u64`,
    listing < 2 ^ 64 →
    -- and freeze is a `u64`,
    freeze < 2 ^ 64 →
    -- POSTCONDITIONS
    -- the day count is negative exactly when the freeze is before the
    -- listing.
    (days_between listing freeze < 0 ↔ freeze < listing))

/--
Property 20. `days_between` meets its contract, `DAY_MS` is 86 400 000 as
in the crate, and for all `u64` values `listing` and `freeze`, with
`d = days_between(listing, freeze)`, `d * DAY_MS <= freeze - listing` and
`freeze - listing < (d + 1) * DAY_MS`, all in exact integer arithmetic.
-/
def property20_spec : Property := fun S =>
  -- days_between meets its contract,
  days_between_spec S ∧
  -- DAY_MS is the number of milliseconds in a day, as in the crate,
  DAY_MS = 86400000 ∧
  -- and for any listing time and freeze time,
  (∀ (listing freeze : Nat),
    -- PRECONDITIONS
    -- if listing is a `u64`,
    listing < 2 ^ 64 →
    -- and freeze is a `u64`,
    freeze < 2 ^ 64 →
    -- POSTCONDITIONS
    -- the day count d is the number of whole days from the listing to the
    -- freeze, rounded down: d days fit in the difference,
    days_between listing freeze * (DAY_MS : Int) ≤ (freeze : Int) - (listing : Int) ∧
    -- and d + 1 days do not.
    (freeze : Int) - (listing : Int) < (days_between listing freeze + 1) * (DAY_MS : Int))

/--
Property 21. `median` meets its contract, and for all values `values` and
every reordering `values2` of `values`, `median(values) == median(values2)`.
-/
def property21_spec : Property := fun S =>
  -- median meets its contract,
  median_spec S ∧
  -- and for any values and values2,
  (∀ (values values2 : List Int),
    -- PRECONDITIONS
    -- if values2 is a reordering of values,
    values2.Perm values →
    -- POSTCONDITIONS
    -- the median is the same for both orders.
    median values = median values2)

/--
Property 22. `median` meets its contract, and for all values `values`,
`median(values)` is `None` exactly when `values` is empty; otherwise it is
`Some(m)` where, for `s` the values sorted from smallest to largest (any
list that is a reordering of `values` and is sorted, which exists and is
unique) and `n` their count, `m == 2 * s[n / 2]` when `n` is odd and
`m == s[n / 2 - 1] + s[n / 2]` when `n` is even.
-/
def property22_spec : Property := fun S =>
  -- median meets its contract,
  median_spec S ∧
  -- and for any values,
  (∀ (values : List Int),
    -- POSTCONDITIONS
    -- the median is absent exactly when there are no values,
    (median values = none ↔ values = []) ∧
    -- the values can be sorted from smallest to largest,
    (∃ s : List Int, s.Perm values ∧ s.Pairwise (· ≤ ·)) ∧
    -- and, when there are values, the median is some m
    (values ≠ [] → ∃ m : Int, median values = some m ∧
      -- such that, for s the values sorted from smallest to largest
      ∀ s : List Int, s.Perm values → s.Pairwise (· ≤ ·) →
        -- (the places n / 2 and n / 2 - 1 are places of s),
        values.length / 2 < s.length ∧
        -- m is twice the middle value when the count n is odd,
        (values.length % 2 = 1 → m = 2 * s[values.length / 2]!) ∧
        -- and the sum of the two middle values when n is even.
        (values.length % 2 = 0 →
          m = s[values.length / 2 - 1]! + s[values.length / 2]!)))

/--
Property 23. `median` meets its contract, and for all values `values` and
every `m` with `median(values) == Some(m)`, there are values `x` and `y` in
`values` with `2 * x <= m` and `m <= 2 * y`.
-/
def property23_spec : Property := fun S =>
  -- median meets its contract,
  median_spec S ∧
  -- and for any values and any m,
  (∀ (values : List Int) (m : Int),
    -- PRECONDITIONS
    -- if the median of the values is m,
    median values = some m →
    -- POSTCONDITIONS
    -- some value x of values has 2 * x <= m, and some value y of values
    -- has m <= 2 * y.
    ∃ x ∈ values, ∃ y ∈ values, 2 * x ≤ m ∧ m ≤ 2 * y)

end Spec
