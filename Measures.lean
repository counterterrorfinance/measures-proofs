import Mathlib

/-!
# Measures of a listed wallet, method 1.1.0

A specification of the measures the engine computes from the transfers of one wallet and from
the wallets of one entry. Every definition follows the Python function of the same purpose,
line for line where it can. Addresses and services are abstract types, so this file holds no
address, no label and no name.

Amounts are whole base units. Times are milliseconds. `listing` is the listing time L and the
freeze time F is the earliest "added" event of the wallet.

What this file leaves out, on purpose:
* the window of a wallet (first transfer, blocks), which needs transaction ids;
* the conversion of a share to a float, which follows the rounding stated here;
* the withheld assets: the cash-out definitions describe an asset that is not withheld.

The theorems are stated with `sorry`. Each one is a claim the method text makes or relies on.
-/

namespace Measures

/-! ## Rows -/

inductive Asset where
  | usdt
  | trx
  | spam
  deriving DecidableEq, Repr

inductive Direction where
  | incoming
  | outgoing
  deriving DecidableEq, Repr

inductive Kind where
  | transfer
  | fee
  | stake
  | unstake
  | reward
  deriving DecidableEq, Repr

inductive Exclusion where
  | spam
  | zeroValue
  | lookalike
  deriving DecidableEq, Repr

/-- One row of a wallet's history. `counterparty` is absent for fees, stakes and rewards. -/
structure Transfer (Addr : Type) where
  wallet : Addr
  asset : Asset
  direction : Direction
  counterparty : Option Addr
  amount : ℕ
  time : ℕ
  kind : Kind
  excluded : Option Exclusion

inductive EventName where
  | added
  | removed
  | destroyed
  deriving DecidableEq, Repr

/-- One issuer event on a wallet: added to the blacklist, removed from it, or funds destroyed. -/
structure Event where
  name : EventName
  time : ℕ
  amount : Option ℕ

/-- What the entry measures take for each wallet: its rows, its listing time and its events. -/
structure WalletInput (Addr : Type) where
  transfers : List (Transfer Addr)
  listing : ℕ
  events : List Event

section Definitions

variable {Addr : Type} [DecidableEq Addr]

def dayMs : ℕ := 86400000

/-- The sum of the amounts of the rows that satisfy `p`. -/
def total (p : Transfer Addr -> Bool) (ts : List (Transfer Addr)) : ℕ :=
  ((ts.filter p).map (fun t => t.amount)).sum

/-- The number of rows that satisfy `p`. -/
def countRows (p : Transfer Addr -> Bool) (ts : List (Transfer Addr)) : ℕ :=
  (ts.filter p).length

/-- The counterparty is a wallet of the cluster. A row with no counterparty is outside it. -/
def inCluster (cluster : Finset Addr) (t : Transfer Addr) : Bool :=
  match t.counterparty with
  | none => false
  | some c => decide (c ∈ cluster)

def isIn (t : Transfer Addr) : Bool := decide (t.direction = Direction.incoming)

def isOut (t : Transfer Addr) : Bool := decide (t.direction = Direction.outgoing)

/-- A counted row of asset `a`: kind transfer with no exclusion. -/
def isCounted (a : Asset) (t : Transfer Addr) : Bool :=
  decide (t.asset = a) && decide (t.kind = Kind.transfer) && decide (t.excluded = none)

/-- Value of asset `a` that came into the wallet: any transfer in bar spam, and rewards. -/
def isEntered (a : Asset) (t : Transfer Addr) : Bool :=
  decide (t.asset = a) && isIn t && decide (t.asset ≠ Asset.spam) &&
    ((decide (t.kind = Kind.transfer) && decide (t.excluded ≠ some Exclusion.spam))
      || decide (t.kind = Kind.reward))

/-- The effect of one row on the balance of its asset. A stake or unstake moves TRX inside the
wallet and changes nothing. -/
def signed (t : Transfer Addr) : ℤ :=
  if t.asset = Asset.trx ∧ (t.kind = Kind.stake ∨ t.kind = Kind.unstake) then 0
  else if t.direction = Direction.incoming then (t.amount : ℤ)
  else -(t.amount : ℤ)

/-- The signed sum of the rows of asset `a` that satisfy `p`. -/
def net (a : Asset) (p : Transfer Addr -> Bool) (ts : List (Transfer Addr)) : ℤ :=
  ((ts.filter (fun t => decide (t.asset = a) && p t)).map signed).sum

/-! ## Issuer events -/

def isAdded (e : Event) : Bool := decide (e.name = EventName.added)

/-- A destroy event that states its amount. -/
def isDestroy (e : Event) : Bool := decide (e.name = EventName.destroyed) && e.amount.isSome

/-- The freeze time F: the earliest "added" event, if any. -/
def freezeTime (evs : List Event) : Option ℕ :=
  ((evs.filter isAdded).map (fun e => e.time)).min?

/-- The amounts destroyed by the events whose time satisfies `p`. -/
def destroyedWhere (p : ℕ -> Bool) (evs : List Event) : ℕ :=
  ((evs.filter (fun e => isDestroy e && p e.time)).map (fun e => e.amount.getD 0)).sum

/-- Destroyed strictly before `limit`. -/
def destroyedBefore (limit : ℕ) (evs : List Event) : ℕ :=
  destroyedWhere (fun t => decide (t < limit)) evs

/-- Destroyed up to and including the cutoff. -/
def destroyedUpTo (cutoff : ℕ) (evs : List Event) : ℕ :=
  destroyedWhere (fun t => decide (t ≤ cutoff)) evs

/-- Destroyed funds lower the USDT balance and no other. -/
def lostTerm (a : Asset) (d : ℕ) : ℤ := if a = Asset.usdt then (d : ℤ) else 0

/-! ## Wallet measures -/

def totalIn (a : Asset) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isIn t) ts

def totalOut (a : Asset) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isOut t) ts

/-- Counted outflow strictly before `limit`. -/
def outBefore (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isOut t && decide (t.time < limit)) ts

/-- Counted outflow at `limit` or later. A time of exactly L counts as after L. -/
def outFrom (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isOut t && decide (limit ≤ t.time)) ts

/-- `out_after_listing` as the engine computes it: the total less the part before. -/
def outAfterListing (a : Asset) (listing : ℕ) (ts : List (Transfer Addr)) : ℕ :=
  totalOut a ts - outBefore a listing ts

def inAfterListing (a : Asset) (listing : ℕ) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isIn t && decide (listing ≤ t.time)) ts

def intraIn (a : Asset) (cluster : Finset Addr) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isIn t && inCluster cluster t) ts

def intraOut (a : Asset) (cluster : Finset Addr) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isOut t && inCluster cluster t) ts

/-- All value of the asset that entered the wallet: the denominator of every share. -/
def entered (a : Asset) (ts : List (Transfer Addr)) : ℕ :=
  total (isEntered a) ts

/-- `balance_now`: every row of the asset, less the funds destroyed up to the cutoff. -/
def balanceNow (a : Asset) (ts : List (Transfer Addr)) (evs : List Event) (cutoff : ℕ) : ℤ :=
  net a (fun _ => true) ts - lostTerm a (destroyedUpTo cutoff evs)

/-- The balance just before `limit`: rows and destroy events strictly before it. -/
def balanceAt (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) (evs : List Event) : ℤ :=
  net a (fun t => decide (t.time < limit)) ts - lostTerm a (destroyedBefore limit evs)

/-- Whole days from L to F, rounded down, negative when F is before L. -/
def daysBetween (listing freeze : ℕ) : ℤ :=
  Int.fdiv ((freeze : ℤ) - (listing : ℤ)) (dayMs : ℤ)

def daysListingToFreeze (listing : ℕ) (evs : List Event) : Option ℤ :=
  (freezeTime evs).map (fun f => daysBetween listing f)

/-! ## Shares -/

/-- Rounding to the nearest whole number, a tie going to the even one. -/
def roundHalfEven (x : ℚ) : ℤ :=
  let n : ℤ := Int.floor x
  let r : ℚ := x - (n : ℚ)
  if r < 1 / 2 then n
  else if 1 / 2 < r then n + 1
  else if n % 2 = 0 then n
  else n + 1

/-- An exact fraction rounded to 4 places, absent when the denominator is 0. -/
def share (part whole : ℕ) : Option ℚ :=
  if whole = 0 then none
  else some ((roundHalfEven ((part : ℚ) / (whole : ℚ) * 10000) : ℚ) / 10000)

/-! ## The flow record of a wallet -/

structure Flow where
  totalIn : ℕ
  totalOut : ℕ
  balanceNow : ℤ
  balanceAtListing : ℤ
  outBeforeListing : ℕ
  outAfterListing : ℕ
  inAfterListing : ℕ
  balanceAtFreeze : Option ℤ
  destroyed : Option ℕ
  shareOutBeforeListing : Option ℚ
  shareOutBeforeFreeze : Option ℚ
  intraClusterIn : ℕ
  intraClusterOut : ℕ
  transfersIn : ℕ
  transfersOut : ℕ

/-- The engine writes a flow for an asset only when the wallet has a row of it, or, for USDT,
a destroy event up to the cutoff. -/
def hasFlow (a : Asset) (ts : List (Transfer Addr)) (evs : List Event) (cutoff : ℕ) : Bool :=
  ts.any (fun t => decide (t.asset = a)) ||
    (decide (a = Asset.usdt) && evs.any (fun e => isDestroy e && decide (e.time ≤ cutoff)))

def flowOf (a : Asset) (ts : List (Transfer Addr)) (listing : ℕ) (evs : List Event)
    (cluster : Finset Addr) (cutoff : ℕ) : Flow :=
  { totalIn := totalIn a ts,
    totalOut := totalOut a ts,
    balanceNow := balanceNow a ts evs cutoff,
    balanceAtListing := balanceAt a listing ts evs,
    outBeforeListing := outBefore a listing ts,
    outAfterListing := outAfterListing a listing ts,
    inAfterListing := inAfterListing a listing ts,
    balanceAtFreeze :=
      if a = Asset.usdt then (freezeTime evs).map (fun f => balanceAt a f ts evs) else none,
    destroyed := if a = Asset.usdt then some (destroyedUpTo cutoff evs) else none,
    shareOutBeforeListing := share (outBefore a listing ts) (entered a ts),
    shareOutBeforeFreeze :=
      (freezeTime evs).bind (fun f => share (outBefore a f ts) (entered a ts)),
    intraClusterIn := intraIn a cluster ts,
    intraClusterOut := intraOut a cluster ts,
    transfersIn := countRows (fun t => isCounted a t && isIn t) ts,
    transfersOut := countRows (fun t => isCounted a t && isOut t) ts }

def walletFlow (a : Asset) (ts : List (Transfer Addr)) (listing : ℕ) (evs : List Event)
    (cluster : Finset Addr) (cutoff : ℕ) : Option Flow :=
  if hasFlow a ts evs cutoff then some (flowOf a ts listing evs cluster cutoff) else none

/-- Rows left out of the flows for one reason, whatever their asset. -/
def excludedCount (x : Exclusion) (ts : List (Transfer Addr)) : ℕ :=
  countRows (fun t => decide (t.excluded = some x)) ts

/-! ## Entry measures

An entry is a list of wallets. Its flows are recomputed from the transfers, over the counted
rows whose counterparty is outside the cluster. Each row is judged by its own wallet's L and F.
-/

def sumNat (ws : List (WalletInput Addr)) (f : WalletInput Addr -> ℕ) : ℕ :=
  (ws.map f).sum

def sumInt (ws : List (WalletInput Addr)) (f : WalletInput Addr -> ℤ) : ℤ :=
  (ws.map f).sum

def entryTotalIn (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total (fun t => isCounted a t && isIn t && !inCluster cluster t) w.transfers)

def entryTotalOut (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total (fun t => isCounted a t && isOut t && !inCluster cluster t) w.transfers)

def entryOutBefore (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total
    (fun t => isCounted a t && isOut t && !inCluster cluster t && decide (t.time < w.listing))
    w.transfers)

/-- A wallet never frozen adds nothing to the outflow before freeze. -/
def entryOutBeforeFreeze (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w =>
    match freezeTime w.events with
    | none => 0
    | some f => total
        (fun t => isCounted a t && isOut t && !inCluster cluster t && decide (t.time < f))
        w.transfers)

def entryInAfter (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total
    (fun t => isCounted a t && isIn t && !inCluster cluster t && decide (w.listing ≤ t.time))
    w.transfers)

/-- The share denominator of an entry: what entered from outside the cluster. A reward has no
counterparty and counts. -/
def entryEntered (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total (fun t => isEntered a t && !inCluster cluster t) w.transfers)

def entryBalanceNow (a : Asset) (ws : List (WalletInput Addr)) (cutoff : ℕ) : ℤ :=
  sumInt ws (fun w => balanceNow a w.transfers w.events cutoff)

def anyFrozen (ws : List (WalletInput Addr)) : Bool :=
  ws.any (fun w => (freezeTime w.events).isSome)

structure EntryFlow where
  totalIn : ℕ
  totalOut : ℕ
  balanceNow : ℤ
  balanceAtListing : ℤ
  outBeforeListing : ℕ
  outAfterListing : ℕ
  inAfterListing : ℕ
  balanceAtFreeze : Option ℤ
  destroyed : Option ℕ
  shareOutBeforeListing : Option ℚ
  shareOutBeforeFreeze : Option ℚ
  intraClusterIn : ℕ
  intraClusterOut : ℕ
  transfersIn : ℕ
  transfersOut : ℕ

/-- The entry flow of an asset. Balances and the intra cluster parts are sums over the wallets
that have a flow of the asset; the rest is recomputed from the transfers. Absent when no wallet
has a flow of the asset. -/
def entryFlow (a : Asset) (ws : List (WalletInput Addr)) (cluster : Finset Addr)
    (cutoff : ℕ) : Option EntryFlow :=
  let parts := ws.filter (fun w => hasFlow a w.transfers w.events cutoff)
  let frozen : List ℤ := parts.filterMap (fun w =>
    if a = Asset.usdt then (freezeTime w.events).map (fun f => balanceAt a f w.transfers w.events)
    else none)
  let lost : List ℕ := parts.filterMap (fun w =>
    if a = Asset.usdt then some (destroyedUpTo cutoff w.events) else none)
  if parts.isEmpty then none
  else some
    { totalIn := entryTotalIn a cluster ws,
      totalOut := entryTotalOut a cluster ws,
      balanceNow := sumInt parts (fun w => balanceNow a w.transfers w.events cutoff),
      balanceAtListing := sumInt parts (fun w => balanceAt a w.listing w.transfers w.events),
      outBeforeListing := entryOutBefore a cluster ws,
      outAfterListing := entryTotalOut a cluster ws - entryOutBefore a cluster ws,
      inAfterListing := entryInAfter a cluster ws,
      balanceAtFreeze := if frozen.isEmpty then none else some frozen.sum,
      destroyed := if lost.isEmpty then none else some lost.sum,
      shareOutBeforeListing := share (entryOutBefore a cluster ws) (entryEntered a cluster ws),
      shareOutBeforeFreeze :=
        if anyFrozen ws then
          share (entryOutBeforeFreeze a cluster ws) (entryEntered a cluster ws)
        else none,
      intraClusterIn := sumNat parts (fun w => intraIn a cluster w.transfers),
      intraClusterOut := sumNat parts (fun w => intraOut a cluster w.transfers),
      transfersIn := sumNat ws (fun w =>
        countRows (fun t => isCounted a t && isIn t && !inCluster cluster t) w.transfers),
      transfersOut := sumNat ws (fun w =>
        countRows (fun t => isCounted a t && isOut t && !inCluster cluster t) w.transfers) }

/-! ## Median of whole days -/

/-- The median of a list of whole days: the middle value, or the mean of the two middle values.
Absent for an empty list. -/
def median (xs : List ℤ) : Option ℚ :=
  let s := xs.mergeSort (fun x y => decide (x ≤ y))
  let n := s.length
  if n = 0 then none
  else if n % 2 = 1 then some ((s.getD (n / 2) 0 : ℤ) : ℚ)
  else some (((s.getD (n / 2 - 1) 0 + s.getD (n / 2) 0 : ℤ) : ℚ) / 2)

def entryMedianDays (ws : List (WalletInput Addr)) : Option ℚ :=
  median (ws.filterMap (fun w => daysListingToFreeze w.listing w.events))

def frozenWallets (ws : List (WalletInput Addr)) : ℕ :=
  (ws.filter (fun w => (freezeTime w.events).isSome)).length

/-! ## Cash-out

`labels` gives the service an approved label names for an address. Only the first hop counts.
For an entry the same definitions apply to all its wallets' rows put together.
-/

variable {Service : Type} [DecidableEq Service]

def labelOf (labels : Addr -> Option Service) (t : Transfer Addr) : Option Service :=
  t.counterparty.bind labels

/-- Counted outflow of asset `a` to a counterparty outside the cluster. -/
def outsideOut (a : Asset) (cluster : Finset Addr) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isOut t && !inCluster cluster t) ts

/-- The amount of the cash-out item of one service and asset. -/
def cashOutAmount (a : Asset) (cluster : Finset Addr) (labels : Addr -> Option Service)
    (s : Service) (ts : List (Transfer Addr)) : ℕ :=
  total (fun t => isCounted a t && isOut t && !inCluster cluster t &&
    decide (labelOf labels t = some s)) ts

/-- The share of a cash-out item: its amount over all counted outflow outside the cluster. -/
def cashOutShare (a : Asset) (cluster : Finset Addr) (labels : Addr -> Option Service)
    (s : Service) (ts : List (Transfer Addr)) : Option ℚ :=
  share (cashOutAmount a cluster labels s ts) (outsideOut a cluster ts)

/-! ## What the engine's rows look like

The bounds below hold for rows shaped as the engine builds them:
* only rows of the spam asset are excluded as spam;
* fees, stakes, unstakes and rewards are TRX and name no counterparty;
* a row in is a transfer, a reward or an unstake.
-/

def WellFormed (t : Transfer Addr) : Prop :=
  (t.excluded = some Exclusion.spam -> t.asset = Asset.spam) ∧
  (t.kind ≠ Kind.transfer -> t.asset = Asset.trx ∧ t.counterparty = none) ∧
  (t.direction = Direction.incoming ->
    t.kind = Kind.transfer ∨ t.kind = Kind.reward ∨ t.kind = Kind.unstake)

/-- Every transfer row of asset `a` paid in by a wallet of the cluster, exclusions included. -/
def intraInAll (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total
    (fun t => decide (t.asset = a) && decide (t.kind = Kind.transfer) && isIn t &&
      inCluster cluster t) w.transfers)

/-- Every transfer row of asset `a` paid out to a wallet of the cluster, exclusions included. -/
def intraOutAll (a : Asset) (cluster : Finset Addr) (ws : List (WalletInput Addr)) : ℕ :=
  sumNat ws (fun w => total
    (fun t => decide (t.asset = a) && decide (t.kind = Kind.transfer) && isOut t &&
      inCluster cluster t) w.transfers)

end Definitions

/-! # Theorems -/

section Theorems

variable {Addr : Type} [DecidableEq Addr]

/-! ## 1. The listing split adds up -/

theorem outBefore_add_outFrom (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) :
    outBefore a limit ts + outFrom a limit ts = totalOut a ts := by
  sorry

/-- The engine's subtraction gives the outflow at L or later. -/
theorem outAfterListing_eq_outFrom (a : Asset) (listing : ℕ) (ts : List (Transfer Addr)) :
    outAfterListing a listing ts = outFrom a listing ts := by
  sorry

/-- The balance now is the balance at listing, plus what moved from L on, less what was
destroyed from L up to the cutoff. -/
theorem balanceNow_eq_balanceAt_add (a : Asset) (ts : List (Transfer Addr)) (evs : List Event)
    (listing cutoff : ℕ) (h : listing ≤ cutoff) :
    balanceNow a ts evs cutoff =
      balanceAt a listing ts evs + net a (fun t => decide (listing ≤ t.time)) ts
        - lostTerm a (destroyedWhere (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs) := by
  sorry

/-! ## 2. The wallet table and the entry table agree -/

theorem totalIn_eq_intra_add_outside (a : Asset) (cluster : Finset Addr)
    (ts : List (Transfer Addr)) :
    totalIn a ts = intraIn a cluster ts +
      total (fun t => isCounted a t && isIn t && !inCluster cluster t) ts := by
  sorry

theorem totalOut_eq_intra_add_outside (a : Asset) (cluster : Finset Addr)
    (ts : List (Transfer Addr)) :
    totalOut a ts = intraOut a cluster ts + outsideOut a cluster ts := by
  sorry

/-- An entry's inflow is its wallets' inflows less what they received from each other. -/
theorem entryTotalIn_add_intra (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryTotalIn a cluster ws + sumNat ws (fun w => intraIn a cluster w.transfers) =
      sumNat ws (fun w => totalIn a w.transfers) := by
  sorry

/-- An entry's outflow is its wallets' outflows less what they sent each other. -/
theorem entryTotalOut_add_intra (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryTotalOut a cluster ws + sumNat ws (fun w => intraOut a cluster w.transfers) =
      sumNat ws (fun w => totalOut a w.transfers) := by
  sorry

/-! ## 3. A share is at most 1

The method text says: "By balance conservation counted out never passes that, so a share is at
most 1." The statements below name what that sentence relies on.
-/

/-- Wallet: when the rows are well formed and give a balance of 0 or more, counted outflow
never passes what entered. -/
theorem totalOut_le_entered (a : Asset) (ha : a ≠ Asset.spam) (ts : List (Transfer Addr))
    (evs : List Event) (cutoff : ℕ)
    (hwf : ∀ t ∈ ts, WellFormed t)
    (hbal : 0 ≤ balanceNow a ts evs cutoff) :
    totalOut a ts ≤ entered a ts := by
  sorry

theorem outBefore_le_totalOut (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) :
    outBefore a limit ts ≤ totalOut a ts := by
  sorry

/-- Entry: the same bound, when also the wallets' rows show no more received from the cluster
than sent to it. That holds when every wallet of the cluster is among `ws` with its full
history. -/
theorem entryTotalOut_le_entryEntered (a : Asset) (ha : a ≠ Asset.spam)
    (cluster : Finset Addr) (ws : List (WalletInput Addr)) (cutoff : ℕ)
    (hwf : ∀ w ∈ ws, ∀ t ∈ w.transfers, WellFormed t)
    (hmirror : intraInAll a cluster ws ≤ intraOutAll a cluster ws)
    (hbal : 0 ≤ entryBalanceNow a ws cutoff) :
    entryTotalOut a cluster ws ≤ entryEntered a cluster ws := by
  sorry

theorem entryOutBefore_le_entryTotalOut (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryOutBefore a cluster ws ≤ entryTotalOut a cluster ws := by
  sorry

theorem entryOutBeforeFreeze_le_entryTotalOut (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryOutBeforeFreeze a cluster ws ≤ entryTotalOut a cluster ws := by
  sorry

/-- Without the cluster condition the entry bound fails. Witness: one wallet that received 1
from outside and 100 from a cluster wallet whose rows are not given, then sent 101 outside. -/
theorem entry_bound_needs_cluster_condition :
    ∃ (cluster : Finset ℕ) (ws : List (WalletInput ℕ)) (cutoff : ℕ),
      (∀ w ∈ ws, ∀ t ∈ w.transfers, WellFormed t) ∧
      0 ≤ entryBalanceNow Asset.usdt ws cutoff ∧
      entryEntered Asset.usdt cluster ws < entryTotalOut Asset.usdt cluster ws := by
  sorry

/-- A rounded share of a part within its whole lies between 0 and 1, within half a unit of the
fourth place of the exact fraction. -/
theorem share_bounds (part whole : ℕ) (hw : 0 < whole) (h : part ≤ whole) :
    ∃ q : ℚ, share part whole = some q ∧ 0 ≤ q ∧ q ≤ 1 ∧
      |q - (part : ℚ) / (whole : ℚ)| ≤ 1 / 20000 := by
  sorry

/-! ## 4. The order of the input never matters -/

theorem walletFlow_perm (a : Asset) (listing : ℕ) (cluster : Finset Addr) (cutoff : ℕ)
    {ts ts' : List (Transfer Addr)} {evs evs' : List Event}
    (h : ts.Perm ts') (he : evs.Perm evs') :
    walletFlow a ts listing evs cluster cutoff = walletFlow a ts' listing evs' cluster cutoff := by
  sorry

theorem entryFlow_perm (a : Asset) (cluster : Finset Addr) (cutoff : ℕ)
    {ws ws' : List (WalletInput Addr)} (h : ws.Perm ws') :
    entryFlow a ws cluster cutoff = entryFlow a ws' cluster cutoff := by
  sorry

theorem excludedCount_perm (x : Exclusion) {ts ts' : List (Transfer Addr)} (h : ts.Perm ts') :
    excludedCount x ts = excludedCount x ts' := by
  sorry

/-! ## 5. Cash-out never passes the outflow outside the cluster -/

theorem cashOut_sum_le_outsideOut {Service : Type} [DecidableEq Service] (a : Asset)
    (cluster : Finset Addr) (labels : Addr -> Option Service) (ts : List (Transfer Addr))
    (services : List Service) (hnodup : services.Nodup) :
    (services.map (fun s => cashOutAmount a cluster labels s ts)).sum ≤
      outsideOut a cluster ts := by
  sorry

/-! ## 6. Days and the median -/

/-- The day count is negative exactly when the freeze came before the listing. -/
theorem daysBetween_neg_iff (listing freeze : ℕ) :
    daysBetween listing freeze < 0 <-> freeze < listing := by
  sorry

/-- The day count is the number of whole days from L to F, rounded down. -/
theorem daysBetween_floor (listing freeze : ℕ) :
    daysBetween listing freeze * (dayMs : ℤ) ≤ (freeze : ℤ) - (listing : ℤ) ∧
      (freeze : ℤ) - (listing : ℤ) < (daysBetween listing freeze + 1) * (dayMs : ℤ) := by
  sorry

theorem median_perm {xs ys : List ℤ} (h : xs.Perm ys) : median xs = median ys := by
  sorry

/-- A median of whole days is whole or ends in one half. -/
theorem median_two_mul_int (xs : List ℤ) (m : ℚ) (h : median xs = some m) :
    ∃ k : ℤ, 2 * m = (k : ℚ) := by
  sorry

/-- The median lies between two of the values. -/
theorem median_between (xs : List ℤ) (m : ℚ) (h : median xs = some m) :
    ∃ x ∈ xs, ∃ y ∈ xs, (x : ℚ) ≤ m ∧ m ≤ (y : ℚ) := by
  sorry

end Theorems

end Measures
