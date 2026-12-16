module

public import Mathlib.Data.List.Basic
public import Mathlib.Algebra.BigOperators.Group.List.Basic

@[expose] public section

/-!
# Pure models of `measures_core`

Mathematical counterparts of the types and functions of the Rust crate
`measures_core`. Every amount, time and balance is an unbounded `Nat` or `Int`.
Each function model performs the same computation as the Rust function, with
every saturating operation replaced by the exact operation. Branches that the
Rust code has only so that it cannot panic are kept, guarded by the same
condition on whole numbers.
-/

namespace Spec.Model

/-- `Asset`: the three assets a row can be in. -/
inductive Asset where
  | Stable
  | Native
  | Spam
  deriving DecidableEq, Repr

/-- `Direction` of a row. -/
inductive Direction where
  | Incoming
  | Outgoing
  deriving DecidableEq, Repr

/-- `Kind` of a row. -/
inductive Kind where
  | Transfer
  | Fee
  | Stake
  | Unstake
  | Reward
  deriving DecidableEq, Repr

/-- `Exclusion`: why a row is left out of the flows. -/
inductive Exclusion where
  | Spam
  | ZeroValue
  | Lookalike
  deriving DecidableEq, Repr

/-- `Addr(n)`: an address, as a number (a `u32` in Rust). -/
structure Addr where
  val : Nat
  deriving DecidableEq, Repr

/-- `Service(n)`: a service, as a number (a `u32` in Rust). -/
structure Service where
  val : Nat
  deriving DecidableEq, Repr

/-- `Transfer`: one row of a wallet's history. `amount` is a `u128`,
`time` a `u64` in Rust. -/
structure Transfer where
  wallet : Addr
  asset : Asset
  direction : Direction
  counterparty : Option Addr
  amount : Nat
  time : Nat
  kind : Kind
  excluded : Option Exclusion
  deriving DecidableEq, Repr

/-- `EventName` of an issuer event. -/
inductive EventName where
  | Added
  | Removed
  | Destroyed
  deriving DecidableEq, Repr

/-- `Event`: one issuer event on a wallet. `time` is a `u64` and `amount` an
`Option<u128>` in Rust. -/
structure Event where
  name : EventName
  time : Nat
  amount : Option Nat
  deriving DecidableEq, Repr

/-- `WalletInput`: the rows, the listing time (`u64`) and the events of one
wallet, with both slices read as lists. -/
structure WalletInput where
  transfers : List Transfer
  listing : Nat
  events : List Event
  deriving DecidableEq, Repr

/-- `Flow`: the flow record of a wallet. The `u128` fields are `Nat`, the
`i128` fields are `Int`. `out_after_listing` is computed by a subtraction and
is kept as an `Int`. -/
structure Flow where
  total_in : Nat
  total_out : Nat
  balance_now : Int
  balance_at_listing : Int
  out_before_listing : Nat
  out_after_listing : Int
  in_after_listing : Nat
  balance_at_freeze : Option Int
  destroyed : Option Nat
  share_out_before_listing : Option Nat
  share_out_before_freeze : Option Nat
  intra_cluster_in : Nat
  intra_cluster_out : Nat
  transfers_in : Nat
  transfers_out : Nat
  deriving DecidableEq, Repr

/-- `EntryFlow`: the flow record of an entry (a list of wallets), with the
same fields as `Flow`. -/
structure EntryFlow where
  total_in : Nat
  total_out : Nat
  balance_now : Int
  balance_at_listing : Int
  out_before_listing : Nat
  out_after_listing : Int
  in_after_listing : Nat
  balance_at_freeze : Option Int
  destroyed : Option Nat
  share_out_before_listing : Option Nat
  share_out_before_freeze : Option Nat
  intra_cluster_in : Nat
  intra_cluster_out : Nat
  transfers_in : Nat
  transfers_out : Nat
  deriving DecidableEq, Repr

/-! ## Ranges of the Rust types -/

/-- The values that fit a `Transfer`: addresses are `u32`, the amount a
`u128` and the time a `u64`. -/
def Transfer.InRange (t : Transfer) : Prop :=
  t.wallet.val < 2 ^ 32 ∧ (∀ c, t.counterparty = some c → c.val < 2 ^ 32) ∧
    t.amount < 2 ^ 128 ∧ t.time < 2 ^ 64

/-- The values that fit an `Event`: a `u64` time and a `u128` amount. -/
def Event.InRange (e : Event) : Prop :=
  e.time < 2 ^ 64 ∧ ∀ m, e.amount = some m → m < 2 ^ 128

/-! ## Constants -/

/-- `DAY_MS`: milliseconds in a day. -/
def DAY_MS : Nat := 86400000

/-- `BOUND`: 2 to the power 112. -/
def BOUND : Nat := 2 ^ 112

/-- `SHARE_UNIT`: a share is counted in this many parts of one. -/
def SHARE_UNIT : Nat := 10000

/-! ## The bound -/

/-- The amounts of the rows of `ts`, added up. -/
def rowsAmount (ts : List Transfer) : Nat := (ts.map Transfer.amount).sum

/-- The stated amounts of the events of `evs`, added up (an event without an
amount counts 0). -/
def eventsAmount (evs : List Event) : Nat := (evs.map fun e => e.amount.getD 0).sum

/-- The amounts of all rows of all wallets plus the stated amounts of all
events of all wallets. -/
def walletsAmount (ws : List WalletInput) : Nat :=
  (ws.map fun w => rowsAmount w.transfers + eventsAmount w.events).sum

/-- A list of wallets is within the bound: `walletsAmount ws < 2 ^ 112`. -/
def WithinBound (ws : List WalletInput) : Prop := walletsAmount ws < BOUND

/-- Rows `ts` and events `evs` passed on their own are within the bound: the
one wallet made of them, with listing time 0, is. -/
def RowsEventsWithinBound (ts : List Transfer) (evs : List Event) : Prop :=
  WithinBound [{ transfers := ts, listing := 0, events := evs }]

/-- Rows `ts` passed with no events are within the bound: their amounts add up
to less than 2 ^ 112. -/
def RowsWithinBound (ts : List Transfer) : Prop := rowsAmount ts < BOUND

/-! ## Helpers -/

/-- `to_signed`: an amount as a signed number; an amount too large for `i128`
(at least 2 ^ 127) gives the largest `i128`. -/
def to_signed (x : Nat) : Int :=
  if x < 2 ^ 127 then (x : Int) else 2 ^ 127 - 1

/-- `contains`: the address `c` is a member of `cluster`. -/
def contains (cluster : List Addr) (c : Addr) : Bool := cluster.any fun m => m == c

/-- `within_bound`: the list of wallets is within the bound. -/
def within_bound (ws : List WalletInput) : Bool := decide (walletsAmount ws < BOUND)

/-! ## Rows: filters and sums -/

/-- `total`: the sum of the amounts of the rows that satisfy `p`. -/
def total (p : Transfer → Bool) (ts : List Transfer) : Nat :=
  ((ts.filter p).map Transfer.amount).sum

/-- `count_rows`: the number of rows that satisfy `p`. -/
def count_rows (p : Transfer → Bool) (ts : List Transfer) : Nat := (ts.filter p).length

/-- `in_cluster`: the counterparty of `t` is in the cluster; a row with no
counterparty is outside it. -/
def in_cluster (cluster : List Addr) (t : Transfer) : Bool :=
  match t.counterparty with
  | none => false
  | some c => contains cluster c

/-- `is_in`: the row is incoming. -/
def is_in (t : Transfer) : Bool := t.direction == Direction.Incoming

/-- `is_out`: the row is outgoing. -/
def is_out (t : Transfer) : Bool := t.direction == Direction.Outgoing

/-- `is_counted`: a row of asset `a` of kind transfer with no exclusion. -/
def is_counted (a : Asset) (t : Transfer) : Bool :=
  t.asset == a && t.kind == Kind.Transfer && t.excluded.isNone

/-- `is_entered`: a row that brings value of asset `a` in. -/
def is_entered (a : Asset) (t : Transfer) : Bool :=
  t.asset == a && is_in t && t.asset != Asset.Spam &&
    ((t.kind == Kind.Transfer && t.excluded != some Exclusion.Spam) ||
      t.kind == Kind.Reward)

/-- `signed`: what one row adds to the balance of its asset (0 for a native
stake or unstake), exactly. -/
def signed (t : Transfer) : Int :=
  if t.asset = Asset.Native ∧ (t.kind = Kind.Stake ∨ t.kind = Kind.Unstake) then 0
  else if t.direction = Direction.Incoming then to_signed t.amount
  else -(to_signed t.amount)

/-- `net`: the signed sum of the rows of asset `a` that satisfy `p`. -/
def net (a : Asset) (p : Transfer → Bool) (ts : List Transfer) : Int :=
  ((ts.filter fun t => t.asset == a && p t).map signed).sum

/-! ## Issuer events -/

/-- `is_added`: an "added" event. -/
def is_added (e : Event) : Bool := e.name == EventName.Added

/-- `is_destroy`: a destroy event that states its amount. -/
def is_destroy (e : Event) : Bool := e.name == EventName.Destroyed && e.amount.isSome

/-- One step of `freeze_time`: keep the earlier of the running earliest time
and the time of an "added" event. -/
def freezeStep (earliest : Option Nat) (e : Event) : Option Nat :=
  if is_added e then
    match earliest with
    | none => some e.time
    | some f => if e.time < f then some e.time else some f
  else earliest

/-- `freeze_time`: the time of the earliest "added" event, if any. -/
def freeze_time (evs : List Event) : Option Nat := evs.foldl freezeStep none

/-- `destroyed_where`: the amounts of the destroy events whose time satisfies
`p`. The amount of an event without one would count 0 (that arm is never
reached, since `is_destroy` asks for an amount). -/
def destroyed_where (p : Nat → Bool) (evs : List Event) : Nat :=
  ((evs.filter fun e => is_destroy e && p e.time).map fun e =>
    match e.amount with
    | some m => m
    | none => 0).sum

/-- `destroyed_before`: destroyed strictly before `limit`. -/
def destroyed_before (limit : Nat) (evs : List Event) : Nat :=
  destroyed_where (fun t => decide (t < limit)) evs

/-- `destroyed_up_to`: destroyed up to and including `cutoff`. -/
def destroyed_up_to (cutoff : Nat) (evs : List Event) : Nat :=
  destroyed_where (fun t => decide (t ≤ cutoff)) evs

/-- `lost_term`: destroyed funds lower the balance of the stable asset only. -/
def lost_term (a : Asset) (d : Nat) : Int :=
  if a = Asset.Stable then to_signed d else 0

/-! ## Wallet measures -/

/-- `total_in`: counted inflow of asset `a`. -/
def total_in (a : Asset) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_in t) ts

/-- `total_out`: counted outflow of asset `a`. -/
def total_out (a : Asset) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_out t) ts

/-- `out_before`: counted outflow strictly before `limit`. -/
def out_before (a : Asset) (limit : Nat) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_out t && decide (t.time < limit)) ts

/-- `out_from`: counted outflow at `limit` or later. -/
def out_from (a : Asset) (limit : Nat) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_out t && decide (limit ≤ t.time)) ts

/-- `out_after_listing`: the total outflow less the outflow before
`listing`, as an exact subtraction. -/
def out_after_listing (a : Asset) (listing : Nat) (ts : List Transfer) : Int :=
  (total_out a ts : Int) - (out_before a listing ts : Int)

/-- `in_after_listing`: counted inflow at `listing` or later. -/
def in_after_listing (a : Asset) (listing : Nat) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_in t && decide (listing ≤ t.time)) ts

/-- `intra_in`: counted inflow from the cluster. -/
def intra_in (a : Asset) (cluster : List Addr) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_in t && in_cluster cluster t) ts

/-- `intra_out`: counted outflow to the cluster. -/
def intra_out (a : Asset) (cluster : List Addr) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_out t && in_cluster cluster t) ts

/-- `entered`: all value of asset `a` that entered the wallet. -/
def entered (a : Asset) (ts : List Transfer) : Nat :=
  total (fun t => is_entered a t) ts

/-- `balance_now`: every row of the asset, less the funds destroyed up to the
cutoff. -/
def balance_now (a : Asset) (ts : List Transfer) (evs : List Event) (cutoff : Nat) :
    Int :=
  net a (fun _ => true) ts - lost_term a (destroyed_up_to cutoff evs)

/-- `balance_at`: rows and destroy events strictly before `limit`. -/
def balance_at (a : Asset) (limit : Nat) (ts : List Transfer) (evs : List Event) :
    Int :=
  net a (fun t => decide (t.time < limit)) ts - lost_term a (destroyed_before limit evs)

/-- The quotient step of `days_between`: `checked_div_euclid` of the
difference by `DAY_MS` on `i128`, whose `None` arm (division by 0, or
`i128::MIN` by -1) gives 0. Division of integers in Lean rounds as
`div_euclid` does (the remainder is never negative). -/
def daysQuotient (diff : Int) : Int :=
  if (DAY_MS : Int) = 0 ∨ (diff = -2 ^ 127 ∧ (DAY_MS : Int) = -1) then 0
  else diff / (DAY_MS : Int)

/-- `days_between`: whole days from `listing` to `freeze`, rounded down; the
`Err` arm of the conversion to `i64` gives 0. -/
def days_between (listing freeze : Nat) : Int :=
  let days := daysQuotient ((freeze : Int) - (listing : Int))
  if -2 ^ 63 ≤ days ∧ days < 2 ^ 63 then days else 0

/-- `days_listing_to_freeze`: the day count to the freeze time, if any. -/
def days_listing_to_freeze (listing : Nat) (evs : List Event) : Option Int :=
  match freeze_time evs with
  | none => none
  | some f => some (days_between listing f)

/-! ## Shares -/

/-- `round_half_even`: `numerator / denominator` rounded to the nearest whole
number, a tie going to the even one; 0 for a denominator of 0. -/
def round_half_even (numerator denominator : Nat) : Nat :=
  if denominator = 0 then 0
  else
    let quotient := numerator / denominator
    let remainder := numerator % denominator
    let twice := remainder * 2
    if twice < denominator then quotient
    else if denominator < twice then quotient + 1
    else if quotient % 2 = 0 then quotient
    else quotient + 1

/-- `share`: `part / whole` in ten-thousandths; absent when the whole is 0. -/
def share (part whole : Nat) : Option Nat :=
  if whole = 0 then none else some (round_half_even (part * SHARE_UNIT) whole)

/-! ## The flow record of a wallet -/

/-- `has_flow`: a row of asset `a`, or, for the stable asset, a destroy event
up to the cutoff. -/
def has_flow (a : Asset) (ts : List Transfer) (evs : List Event) (cutoff : Nat) :
    Bool :=
  ts.any (fun t => t.asset == a) ||
    (a == Asset.Stable && evs.any fun e => is_destroy e && decide (e.time ≤ cutoff))

/-- `flow_of`: the flow record of a wallet. -/
def flow_of (a : Asset) (ts : List Transfer) (listing : Nat) (evs : List Event)
    (cluster : List Addr) (cutoff : Nat) : Flow :=
  let freeze := freeze_time evs
  { total_in := total_in a ts
    total_out := total_out a ts
    balance_now := balance_now a ts evs cutoff
    balance_at_listing := balance_at a listing ts evs
    out_before_listing := out_before a listing ts
    out_after_listing := out_after_listing a listing ts
    in_after_listing := in_after_listing a listing ts
    balance_at_freeze :=
      if a = Asset.Stable then
        match freeze with
        | none => none
        | some f => some (balance_at a f ts evs)
      else none
    destroyed := if a = Asset.Stable then some (destroyed_up_to cutoff evs) else none
    share_out_before_listing := share (out_before a listing ts) (entered a ts)
    share_out_before_freeze :=
      match freeze with
      | none => none
      | some f => share (out_before a f ts) (entered a ts)
    intra_cluster_in := intra_in a cluster ts
    intra_cluster_out := intra_out a cluster ts
    transfers_in := count_rows (fun t => is_counted a t && is_in t) ts
    transfers_out := count_rows (fun t => is_counted a t && is_out t) ts }

/-- `wallet_flow`: the flow record when the wallet has a flow of `a`. -/
def wallet_flow (a : Asset) (ts : List Transfer) (listing : Nat) (evs : List Event)
    (cluster : List Addr) (cutoff : Nat) : Option Flow :=
  if has_flow a ts evs cutoff then some (flow_of a ts listing evs cluster cutoff)
  else none

/-- `excluded_count`: rows excluded for reason `x`. -/
def excluded_count (x : Exclusion) (ts : List Transfer) : Nat :=
  count_rows (fun t => t.excluded == some x) ts

/-! ## Entry measures -/

/-- `sum_nat`: the sum of `f` over the wallets. -/
def sum_nat (ws : List WalletInput) (f : WalletInput → Nat) : Nat := (ws.map f).sum

/-- `sum_int`: the signed sum of `f` over the wallets. -/
def sum_int (ws : List WalletInput) (f : WalletInput → Int) : Int := (ws.map f).sum

/-- `entry_total_in`: counted inflow from outside the cluster. -/
def entry_total_in (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w =>
    total (fun t => is_counted a t && is_in t && !in_cluster cluster t) w.transfers

/-- `entry_total_out`: counted outflow to outside the cluster. -/
def entry_total_out (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w =>
    total (fun t => is_counted a t && is_out t && !in_cluster cluster t) w.transfers

/-- `entry_out_before`: outflow outside the cluster before each wallet's
listing time. -/
def entry_out_before (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w =>
    total (fun t => is_counted a t && is_out t && !in_cluster cluster t &&
      decide (t.time < w.listing)) w.transfers

/-- `entry_out_before_freeze`: outflow outside the cluster before each
wallet's freeze time; a wallet never frozen adds nothing. -/
def entry_out_before_freeze (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    Nat :=
  sum_nat ws fun w =>
    match freeze_time w.events with
    | none => 0
    | some f =>
      total (fun t => is_counted a t && is_out t && !in_cluster cluster t &&
        decide (t.time < f)) w.transfers

/-- `entry_in_after`: inflow from outside the cluster at or after each
wallet's listing time. -/
def entry_in_after (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w =>
    total (fun t => is_counted a t && is_in t && !in_cluster cluster t &&
      decide (w.listing ≤ t.time)) w.transfers

/-- `entry_entered`: what entered from outside the cluster. -/
def entry_entered (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w => total (fun t => is_entered a t && !in_cluster cluster t) w.transfers

/-- `entry_balance_now`: the sum of the wallets' balances now. -/
def entry_balance_now (a : Asset) (ws : List WalletInput) (cutoff : Nat) : Int :=
  sum_int ws fun w => balance_now a w.transfers w.events cutoff

/-- `any_frozen`: some wallet has a freeze time. -/
def any_frozen (ws : List WalletInput) : Bool :=
  ws.any fun w => (freeze_time w.events).isSome

/-- The running state of the loop of `entry_flow`: whether a wallet had a
flow, the two balance sums, the balance-at-freeze sum, the destroyed sum and
the two intra-cluster sums. -/
structure EntryAcc where
  any_part : Bool
  balance_now_sum : Int
  balance_at_listing_sum : Int
  frozen : Option Int
  lost : Option Nat
  intra_in_sum : Nat
  intra_out_sum : Nat
  deriving DecidableEq, Repr

/-- The initial state of the loop of `entry_flow`. -/
def EntryAcc.init : EntryAcc := ⟨false, 0, 0, none, none, 0, 0⟩

/-- One step of the loop of `entry_flow` on wallet `w`, with exact sums. -/
def entryStep (a : Asset) (cluster : List Addr) (cutoff : Nat) (acc : EntryAcc)
    (w : WalletInput) : EntryAcc :=
  if has_flow a w.transfers w.events cutoff then
    let frozen :=
      if a = Asset.Stable then
        match freeze_time w.events with
        | none => acc.frozen
        | some f =>
          let at_freeze := balance_at a f w.transfers w.events
          match acc.frozen with
          | none => some at_freeze
          | some s => some (s + at_freeze)
      else acc.frozen
    let lost :=
      if a = Asset.Stable then
        let destroyed := destroyed_up_to cutoff w.events
        match acc.lost with
        | none => some destroyed
        | some s => some (s + destroyed)
      else acc.lost
    { any_part := true
      balance_now_sum := acc.balance_now_sum + balance_now a w.transfers w.events cutoff
      balance_at_listing_sum :=
        acc.balance_at_listing_sum + balance_at a w.listing w.transfers w.events
      frozen := frozen
      lost := lost
      intra_in_sum := acc.intra_in_sum + intra_in a cluster w.transfers
      intra_out_sum := acc.intra_out_sum + intra_out a cluster w.transfers }
  else acc

/-- `entry_flow`: the entry flow of asset `a`, absent when no wallet has a
flow of it. -/
def entry_flow (a : Asset) (ws : List WalletInput) (cluster : List Addr) (cutoff : Nat) :
    Option EntryFlow :=
  let acc := ws.foldl (entryStep a cluster cutoff) EntryAcc.init
  if !acc.any_part then none
  else
    let out_total := entry_total_out a cluster ws
    let out_before_listing := entry_out_before a cluster ws
    let entered_outside := entry_entered a cluster ws
    some
      { total_in := entry_total_in a cluster ws
        total_out := out_total
        balance_now := acc.balance_now_sum
        balance_at_listing := acc.balance_at_listing_sum
        out_before_listing := out_before_listing
        out_after_listing := (out_total : Int) - (out_before_listing : Int)
        in_after_listing := entry_in_after a cluster ws
        balance_at_freeze := acc.frozen
        destroyed := acc.lost
        share_out_before_listing := share out_before_listing entered_outside
        share_out_before_freeze :=
          if any_frozen ws then share (entry_out_before_freeze a cluster ws) entered_outside
          else none
        intra_cluster_in := acc.intra_in_sum
        intra_cluster_out := acc.intra_out_sum
        transfers_in := sum_nat ws fun w =>
          count_rows (fun t => is_counted a t && is_in t && !in_cluster cluster t)
            w.transfers
        transfers_out := sum_nat ws fun w =>
          count_rows (fun t => is_counted a t && is_out t && !in_cluster cluster t)
            w.transfers }

/-! ## Median of whole days -/

/-- Insert `v` before the first element greater than it, as `sorted_copy`
does for each value. -/
def insertBefore (v : Int) : List Int → List Int
  | [] => [v]
  | x :: xs => if v < x then v :: x :: xs else x :: insertBefore v xs

/-- `sorted_copy`: a sorted copy, smallest first, by insertion of each value
in turn. -/
def sorted_copy (values : List Int) : List Int :=
  values.foldl (fun sorted v => insertBefore v sorted) []

/-- `at_or_zero`: the value at place `i`, or 0 when the list is shorter. -/
def at_or_zero (values : List Int) (i : Nat) : Int :=
  match values[i]? with
  | some v => v
  | none => 0

/-- `median`: twice the median (twice the middle value, or the sum of the
two middle values of the sorted copy); absent for an empty list. The `None`
arm of the halving division is kept with its guard. -/
def median (values : List Int) : Option Int :=
  let sorted := sorted_copy values
  let n := sorted.length
  let half := if (2 : Nat) = 0 then 0 else n / 2
  if n = 0 then none
  else if n % 2 = 1 then some (at_or_zero sorted half * 2)
  else some (at_or_zero sorted (half - 1) + at_or_zero sorted half)

/-- `entry_median_days`: twice the median of the day counts of the frozen
wallets. -/
def entry_median_days (ws : List WalletInput) : Option Int :=
  median (ws.filterMap fun w => days_listing_to_freeze w.listing w.events)

/-- `frozen_wallets`: the number of wallets with a freeze time. -/
def frozen_wallets (ws : List WalletInput) : Nat :=
  (ws.filter fun w => (freeze_time w.events).isSome).length

/-! ## Cash-out -/

/-- `label_of`: the service of the first pair for the row's counterparty. -/
def label_of (labels : List (Addr × Service)) (t : Transfer) : Option Service :=
  match t.counterparty with
  | none => none
  | some c => (labels.find? fun pair => pair.1 == c).map Prod.snd

/-- `outside_out`: counted outflow of `a` to outside the cluster. -/
def outside_out (a : Asset) (cluster : List Addr) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_out t && !in_cluster cluster t) ts

/-- `cash_out_amount`: counted outflow outside the cluster to counterparties
labelled `s`. -/
def cash_out_amount (a : Asset) (cluster : List Addr) (labels : List (Addr × Service))
    (s : Service) (ts : List Transfer) : Nat :=
  total (fun t => is_counted a t && is_out t && !in_cluster cluster t &&
    label_of labels t == some s) ts

/-- `cash_out_share`: the cash-out amount over the outflow outside the
cluster. -/
def cash_out_share (a : Asset) (cluster : List Addr) (labels : List (Addr × Service))
    (s : Service) (ts : List Transfer) : Option Nat :=
  share (cash_out_amount a cluster labels s ts) (outside_out a cluster ts)

/-! ## The shape of a row -/

/-- `well_formed`: the shape of row the share bounds need. -/
def well_formed (t : Transfer) : Bool :=
  (t.excluded != some Exclusion.Spam || t.asset == Asset.Spam) &&
    (t.kind == Kind.Transfer || (t.asset == Asset.Native && t.counterparty.isNone)) &&
    (t.direction != Direction.Incoming || t.kind == Kind.Transfer ||
      t.kind == Kind.Reward || t.kind == Kind.Unstake)

/-- `intra_in_all`: every transfer row of `a` paid in by a wallet of the
cluster, exclusions included. -/
def intra_in_all (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w =>
    total (fun t => t.asset == a && t.kind == Kind.Transfer && is_in t &&
      in_cluster cluster t) w.transfers

/-- `intra_out_all`: every transfer row of `a` paid out to a wallet of the
cluster, exclusions included. -/
def intra_out_all (a : Asset) (cluster : List Addr) (ws : List WalletInput) : Nat :=
  sum_nat ws fun w =>
    total (fun t => t.asset == a && t.kind == Kind.Transfer && is_out t &&
      in_cluster cluster t) w.transfers

end Spec.Model
