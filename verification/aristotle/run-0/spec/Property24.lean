module

public import Spec.ContractsRows
public import Spec.ContractsEvents
public import Spec.ContractsWallet
public import Spec.ContractsEntry
public import Spec.ContractsShares
public import Spec.ContractsCash
public import Spec.ContractsMedian
public import Spec.ContractsP1

@[expose] public section

/-!
# Property 24 of REQUIREMENTS.md

Two conjunctions of the public contracts of the `pub fn`s of `measures_core`
that take no closure (the six closure-taking functions `total`, `count_rows`,
`net`, `destroyed_where`, `sum_nat`, `sum_int` are covered separately).
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
Property 24, first half (no panic), for the 49 `pub fn`s that take no closure,
other than `median` and `entry_median_days`: each of them meets its contract,
and each of these contracts states that, for every input (every argument
value, with borrowed inputs held at any share), the call does not unwind and
has no undefined behaviour; on normal return it gives back its borrowed
inputs and returns a valid value of its return type.
-/
def property24_no_panic_spec : Property := fun S =>
  -- each function meets its contract (no unwind on any input),
  within_bound_spec S ∧
  in_cluster_spec S ∧
  is_in_spec S ∧
  is_out_spec S ∧
  is_counted_spec S ∧
  is_entered_spec S ∧
  signed_spec S ∧
  is_added_spec S ∧
  is_destroy_spec S ∧
  freeze_time_spec S ∧
  destroyed_before_spec S ∧
  destroyed_up_to_spec S ∧
  lost_term_spec S ∧
  total_in_spec S ∧
  total_out_spec S ∧
  out_before_spec S ∧
  out_from_spec S ∧
  out_after_listing_spec S ∧
  in_after_listing_spec S ∧
  intra_in_spec S ∧
  intra_out_spec S ∧
  entered_spec S ∧
  balance_now_spec S ∧
  balance_at_spec S ∧
  days_between_spec S ∧
  days_listing_to_freeze_spec S ∧
  round_half_even_spec S ∧
  share_spec S ∧
  has_flow_spec S ∧
  flow_of_spec S ∧
  wallet_flow_spec S ∧
  excluded_count_spec S ∧
  entry_total_in_spec S ∧
  entry_total_out_spec S ∧
  entry_out_before_spec S ∧
  entry_out_before_freeze_spec S ∧
  entry_in_after_spec S ∧
  entry_entered_spec S ∧
  entry_balance_now_spec S ∧
  any_frozen_spec S ∧
  entry_flow_spec S ∧
  frozen_wallets_spec S ∧
  label_of_spec S ∧
  outside_out_spec S ∧
  cash_out_amount_spec S ∧
  cash_out_share_spec S ∧
  well_formed_spec S ∧
  intra_in_all_spec S ∧
  intra_out_all_spec S

/--
Property 24, second half (exact within the bound), for the 51 `pub fn`s that
take no closure: each meets its contract, so on normal return its value is
the encoding of its whole-number model in `Spec.Model` (unconditionally, or
when the input is within the bound, as each contract states); and the models
compute the exact result: the fallback branches kept in the models are never
taken (`to_signed` within the bound; `days_between`; the division and
`at_or_zero` in `median`; the amount of a destroy event in `destroyed_where`),
and `round_half_even` rounds to nearest with ties to even.
-/
def property24_exact_spec : Property := fun S =>
  -- CONTRACTS: each function meets its contract,
  within_bound_spec S ∧
  in_cluster_spec S ∧
  is_in_spec S ∧
  is_out_spec S ∧
  is_counted_spec S ∧
  is_entered_spec S ∧
  signed_spec S ∧
  is_added_spec S ∧
  is_destroy_spec S ∧
  freeze_time_spec S ∧
  destroyed_before_spec S ∧
  destroyed_up_to_spec S ∧
  lost_term_spec S ∧
  total_in_spec S ∧
  total_out_spec S ∧
  out_before_spec S ∧
  out_from_spec S ∧
  out_after_listing_spec S ∧
  in_after_listing_spec S ∧
  intra_in_spec S ∧
  intra_out_spec S ∧
  entered_spec S ∧
  balance_now_spec S ∧
  balance_at_spec S ∧
  days_between_spec S ∧
  days_listing_to_freeze_spec S ∧
  round_half_even_spec S ∧
  share_spec S ∧
  has_flow_spec S ∧
  flow_of_spec S ∧
  wallet_flow_spec S ∧
  excluded_count_spec S ∧
  entry_total_in_spec S ∧
  entry_total_out_spec S ∧
  entry_out_before_spec S ∧
  entry_out_before_freeze_spec S ∧
  entry_in_after_spec S ∧
  entry_entered_spec S ∧
  entry_balance_now_spec S ∧
  any_frozen_spec S ∧
  entry_flow_spec S ∧
  median_spec S ∧
  entry_median_days_spec S ∧
  frozen_wallets_spec S ∧
  label_of_spec S ∧
  outside_out_spec S ∧
  cash_out_amount_spec S ∧
  cash_out_share_spec S ∧
  well_formed_spec S ∧
  intra_in_all_spec S ∧
  intra_out_all_spec S ∧
  -- MODEL FACTS: the fallback branches are never taken.
  -- `to_signed` keeps every amount below 2 ^ 127 (its `Err` arm is not taken),
  (∀ {x : Nat}, x < 2 ^ 127 → Spec.Model.to_signed x = x) ∧
  -- in particular every amount below the bound 2 ^ 112,
  (∀ {x : Nat}, x < Spec.Model.BOUND → Spec.Model.to_signed x = x) ∧
  -- each row's amount is at most the sum of the amounts of its rows,
  (∀ {t : Spec.Model.Transfer} {ts : List Spec.Model.Transfer}, t ∈ ts → t.amount ≤ Spec.Model.rowsAmount ts) ∧
  -- so within the bound `to_signed` is exact on every row's amount,
  (∀ {t : Spec.Model.Transfer} {ts : List Spec.Model.Transfer}, Spec.Model.RowsWithinBound ts → t ∈ ts →
    Spec.Model.to_signed t.amount = t.amount) ∧
  -- the `None` arm of `checked_div_euclid` in `days_between` is never taken,
  (∀ (diff : Int), Spec.Model.daysQuotient diff = diff / (Spec.Model.DAY_MS : Int)) ∧
  -- nor its `Err` arm: for `u64` times the day count is exact floor division,
  (∀ {listing freeze : Nat}, listing < 2 ^ 64 → freeze < 2 ^ 64 →
    Spec.Model.days_between listing freeze = ((freeze : Int) - (listing : Int)) / (Spec.Model.DAY_MS : Int)) ∧
  -- every destroy event counted by `destroyed_where` states its amount
  -- (its `None` arm is never taken),
  (∀ (p : Nat → Bool) (evs : List Spec.Model.Event),
    ∀ e ∈ evs.filter (fun e => Spec.Model.is_destroy e && p e.time), ∃ m, e.amount = some m) ∧
  -- `at_or_zero` within range returns the element (its `None` arm is not taken),
  (∀ {l : List Int} {i : Nat} (h : i < l.length), Spec.Model.at_or_zero l i = l[i]) ∧
  -- `median` takes the middle element(s) of the sorted copy directly,
  (∀ (values : List Int),
    Spec.Model.median values =
      if h : (Spec.Model.sorted_copy values).length = 0 then none
      else if (Spec.Model.sorted_copy values).length % 2 = 1 then
        some ((Spec.Model.sorted_copy values)[(Spec.Model.sorted_copy values).length / 2]'(by omega) * 2)
      else
        some ((Spec.Model.sorted_copy values)[(Spec.Model.sorted_copy values).length / 2 - 1]'(by omega) +
          (Spec.Model.sorted_copy values)[(Spec.Model.sorted_copy values).length / 2]'(by omega))) ∧
  -- the sorted copy is a sorted permutation of the input,
  (∀ (v : Int) (l : List Int), (Spec.Model.insertBefore v l).Perm (v :: l)) ∧
  (∀ (v : Int) {l : List Int}, l.Pairwise (· ≤ ·) → (Spec.Model.insertBefore v l).Pairwise (· ≤ ·)) ∧
  (∀ (values : List Int), (Spec.Model.sorted_copy values).Perm values) ∧
  (∀ (values : List Int), (Spec.Model.sorted_copy values).Pairwise (· ≤ ·)) ∧
  -- and `round_half_even` with a positive denominator rounds to nearest,
  -- ties to even.
  (∀ {n d : Nat}, 0 < d →
    Spec.Model.round_half_even n d =
      if (n % d) * 2 < d then n / d
      else if d < (n % d) * 2 then n / d + 1
      else if (n / d) % 2 = 0 then n / d
      else n / d + 1)

end Spec
