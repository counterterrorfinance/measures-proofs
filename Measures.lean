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

/-! ## Helper lemmas

Nothing here changes a definition or a statement. These are the small facts the proofs below
share: how a filtered sum splits in two, what a sum is on a list with one more element, and
that a sum does not depend on the order of the list.
-/

/-- A filtered sum splits in two when its filter splits in two parts that never overlap. -/
theorem sum_filter_split {α M : Type} [AddCommMonoid M] (f : α -> M) (p q r : α -> Bool)
    (h : ∀ x, (p x = true <-> (q x = true ∨ r x = true)) ∧ ¬(q x = true ∧ r x = true))
    (l : List α) :
    ((l.filter q).map f).sum + ((l.filter r).map f).sum = ((l.filter p).map f).sum := by
  induction l with
  | nil => simp
  | cons x l ih =>
    obtain ⟨h1, h2⟩ := h x
    by_cases hq : q x = true
    · have hp : p x = true := h1.mpr (Or.inl hq)
      have hr : r x = false := Bool.eq_false_iff.mpr (fun hr => h2 ⟨hq, hr⟩)
      simp [hq, hr, hp]
      rw [<- ih, add_assoc]
    · by_cases hr : r x = true
      · have hp : p x = true := h1.mpr (Or.inr hr)
        simp [hq, hr, hp]
        rw [<- ih, add_left_comm]
      · have hp : ¬ p x = true := fun hp => (h1.mp hp).elim hq hr
        simp [hq, hr, hp]
        exact ih

/-- The two facts about three truth values that the cash-out proof needs. -/
theorem bool_split_and (A d B : Bool) (hx : ¬(d = true ∧ B = true)) :
    ((A && (d || B)) = true <-> ((A && d) = true ∨ (A && B) = true)) ∧
      ¬((A && d) = true ∧ (A && B) = true) := by
  cases A <;> cases d <;> cases B <;> simp_all

theorem total_cons (p : Transfer Addr -> Bool) (t : Transfer Addr) (ts : List (Transfer Addr)) :
    total p (t :: ts) = (if p t = true then t.amount else 0) + total p ts := by
  unfold total
  cases h : p t <;> simp [h]

theorem total_split (p q r : Transfer Addr -> Bool)
    (h : ∀ t, (p t = true <-> (q t = true ∨ r t = true)) ∧ ¬(q t = true ∧ r t = true))
    (ts : List (Transfer Addr)) : total q ts + total r ts = total p ts :=
  sum_filter_split (fun t => t.amount) p q r h ts

/-- A narrower filter gives a smaller total. -/
theorem total_mono (p q : Transfer Addr -> Bool) (h : ∀ t, q t = true -> p t = true)
    (ts : List (Transfer Addr)) : total q ts ≤ total p ts := by
  induction ts with
  | nil => simp [total]
  | cons t ts ih =>
    rw [total_cons, total_cons]
    have ht := h t
    cases hq : q t <;> cases hp : p t <;> simp_all
    omega

theorem net_cons (a : Asset) (p : Transfer Addr -> Bool) (t : Transfer Addr)
    (ts : List (Transfer Addr)) :
    net a p (t :: ts) =
      (if (decide (t.asset = a) && p t) = true then signed t else 0) + net a p ts := by
  unfold net
  cases h : (decide (t.asset = a) && p t) <;> simp [h]

theorem net_split (a : Asset) (p q r : Transfer Addr -> Bool)
    (h : ∀ t, (p t = true <-> (q t = true ∨ r t = true)) ∧ ¬(q t = true ∧ r t = true))
    (ts : List (Transfer Addr)) : net a q ts + net a r ts = net a p ts := by
  unfold net
  apply sum_filter_split
  intro t
  by_cases hta : t.asset = a
  · simpa [hta] using h t
  · simp [hta]

theorem destroyedWhere_split (p q r : ℕ -> Bool)
    (h : ∀ n, (p n = true <-> (q n = true ∨ r n = true)) ∧ ¬(q n = true ∧ r n = true))
    (evs : List Event) :
    destroyedWhere q evs + destroyedWhere r evs = destroyedWhere p evs := by
  unfold destroyedWhere
  apply sum_filter_split
  intro e
  cases hd : isDestroy e
  · simp
  · simpa using h e.time

theorem lostTerm_add (a : Asset) (x y : ℕ) :
    lostTerm a (x + y) = lostTerm a x + lostTerm a y := by
  unfold lostTerm
  split_ifs <;> simp

theorem lostTerm_nonneg (a : Asset) (d : ℕ) : 0 ≤ lostTerm a d := by
  unfold lostTerm
  split_ifs <;> simp

theorem sumNat_cons (w : WalletInput Addr) (ws : List (WalletInput Addr))
    (f : WalletInput Addr -> ℕ) : sumNat (w :: ws) f = f w + sumNat ws f := by
  simp [sumNat]

theorem sumInt_cons (w : WalletInput Addr) (ws : List (WalletInput Addr))
    (f : WalletInput Addr -> ℤ) : sumInt (w :: ws) f = f w + sumInt ws f := by
  simp [sumInt]

theorem sumNat_add (ws : List (WalletInput Addr)) (f g : WalletInput Addr -> ℕ) :
    sumNat ws f + sumNat ws g = sumNat ws (fun w => f w + g w) := by
  induction ws with
  | nil => simp [sumNat]
  | cons w ws ih =>
    rw [sumNat_cons, sumNat_cons, sumNat_cons, <- ih]
    omega

theorem sumNat_congr (ws : List (WalletInput Addr)) (f g : WalletInput Addr -> ℕ)
    (h : ∀ w ∈ ws, f w = g w) : sumNat ws f = sumNat ws g := by
  induction ws with
  | nil => simp [sumNat]
  | cons w ws ih =>
    have h1 := h w (by simp)
    have h2 := ih (fun w' hw' => h w' (List.mem_cons_of_mem _ hw'))
    rw [sumNat_cons, sumNat_cons, h1, h2]

theorem sumNat_le (ws : List (WalletInput Addr)) (f g : WalletInput Addr -> ℕ)
    (h : ∀ w ∈ ws, f w ≤ g w) : sumNat ws f ≤ sumNat ws g := by
  induction ws with
  | nil => simp [sumNat]
  | cons w ws ih =>
    have h1 := h w (by simp)
    have h2 := ih (fun w' hw' => h w' (List.mem_cons_of_mem _ hw'))
    rw [sumNat_cons, sumNat_cons]
    omega

/-! ### One row against the balance

For a well formed row of an asset other than spam, what the row adds to the balance is at most
what it adds to the entered value less what it adds to the counted outflow. -/

theorem row_bound (a : Asset) (ha : a ≠ Asset.spam) (t : Transfer Addr) (hwf : WellFormed t) :
    (if (decide (t.asset = a) && true) = true then signed t else 0)
        + (((if (isCounted a t && isOut t) = true then t.amount else 0 : ℕ)) : ℤ)
      ≤ (((if isEntered a t = true then t.amount else 0 : ℕ)) : ℤ) := by
  obtain ⟨w, asset, dir, cp, amt, time, kind, excl⟩ := t
  obtain ⟨h1, h2, h3⟩ := hwf
  cases a <;> cases asset <;> cases dir <;> cases kind <;>
    rcases excl with _ | (_ | _ | _) <;>
    simp_all [isCounted, isIn, isOut, isEntered, signed]

theorem net_add_totalOut_le_entered (a : Asset) (ha : a ≠ Asset.spam)
    (ts : List (Transfer Addr)) (hwf : ∀ t ∈ ts, WellFormed t) :
    net a (fun _ => true) ts + (totalOut a ts : ℤ) ≤ (entered a ts : ℤ) := by
  unfold totalOut entered
  induction ts with
  | nil => simp [net, total]
  | cons t ts ih =>
    have h1 := row_bound a ha t (hwf t (by simp))
    have h2 := ih (fun t' ht' => hwf t' (List.mem_cons_of_mem _ ht'))
    rw [net_cons, total_cons, total_cons]
    omega

/-- The same row fact for an entry, with the rows to and from the cluster kept apart. -/
theorem row_bound_entry (a : Asset) (ha : a ≠ Asset.spam) (cluster : Finset Addr)
    (t : Transfer Addr) (hwf : WellFormed t) :
    (if (decide (t.asset = a) && true) = true then signed t else 0)
        + (((if (isCounted a t && isOut t && !inCluster cluster t) = true
              then t.amount else 0 : ℕ)) : ℤ)
        + (((if (decide (t.asset = a) && decide (t.kind = Kind.transfer) && isOut t &&
              inCluster cluster t) = true then t.amount else 0 : ℕ)) : ℤ)
      ≤ (((if (isEntered a t && !inCluster cluster t) = true then t.amount else 0 : ℕ)) : ℤ)
        + (((if (decide (t.asset = a) && decide (t.kind = Kind.transfer) && isIn t &&
              inCluster cluster t) = true then t.amount else 0 : ℕ)) : ℤ) := by
  obtain ⟨w, asset, dir, cp, amt, time, kind, excl⟩ := t
  obtain ⟨h1, h2, h3⟩ := hwf
  have hcp : kind ≠ Kind.transfer ->
      inCluster cluster (⟨w, asset, dir, cp, amt, time, kind, excl⟩ : Transfer Addr) = false := by
    intro hk
    have hnone : cp = none := (h2 hk).2
    simp [inCluster, hnone]
  generalize inCluster cluster (⟨w, asset, dir, cp, amt, time, kind, excl⟩ : Transfer Addr) = c
    at hcp ⊢
  cases c <;> cases a <;> cases asset <;> cases dir <;> cases kind <;>
    rcases excl with _ | (_ | _ | _) <;>
    simp_all [isCounted, isIn, isOut, isEntered, signed]

theorem wallet_bound_entry (a : Asset) (ha : a ≠ Asset.spam) (cluster : Finset Addr)
    (ts : List (Transfer Addr)) (hwf : ∀ t ∈ ts, WellFormed t) :
    net a (fun _ => true) ts
        + (total (fun t => isCounted a t && isOut t && !inCluster cluster t) ts : ℤ)
        + (total (fun t => decide (t.asset = a) && decide (t.kind = Kind.transfer) && isOut t &&
            inCluster cluster t) ts : ℤ)
      ≤ (total (fun t => isEntered a t && !inCluster cluster t) ts : ℤ)
        + (total (fun t => decide (t.asset = a) && decide (t.kind = Kind.transfer) && isIn t &&
            inCluster cluster t) ts : ℤ) := by
  induction ts with
  | nil => simp [net, total]
  | cons t ts ih =>
    have h1 := row_bound_entry a ha cluster t (hwf t (by simp))
    have h2 := ih (fun t' ht' => hwf t' (List.mem_cons_of_mem _ ht'))
    rw [net_cons, total_cons, total_cons, total_cons, total_cons]
    omega

theorem entry_bound_aux (a : Asset) (ha : a ≠ Asset.spam) (cluster : Finset Addr)
    (cutoff : ℕ) (ws : List (WalletInput Addr))
    (hwf : ∀ w ∈ ws, ∀ t ∈ w.transfers, WellFormed t) :
    entryBalanceNow a ws cutoff + (entryTotalOut a cluster ws : ℤ)
        + (intraOutAll a cluster ws : ℤ)
      ≤ (entryEntered a cluster ws : ℤ) + (intraInAll a cluster ws : ℤ) := by
  unfold entryBalanceNow entryTotalOut intraOutAll entryEntered intraInAll
  induction ws with
  | nil => simp [sumNat, sumInt]
  | cons w ws ih =>
    have h1 := wallet_bound_entry a ha cluster w.transfers (hwf w (by simp))
    have h2 := ih (fun w' hw' => hwf w' (List.mem_cons_of_mem _ hw'))
    have hl := lostTerm_nonneg a (destroyedUpTo cutoff w.events)
    have hb : balanceNow a w.transfers w.events cutoff ≤ net a (fun _ => true) w.transfers := by
      unfold balanceNow
      omega
    rw [sumInt_cons, sumNat_cons, sumNat_cons, sumNat_cons, sumNat_cons]
    omega

/-! ### Rounding -/

/-- What `roundHalfEven` returns: the whole number below, or the one above, and in each case
how far the input is from the whole number below. -/
theorem roundHalfEven_spec (x : ℚ) :
    ∃ n : ℤ, (n : ℚ) ≤ x ∧ x < (n : ℚ) + 1 ∧
      ((roundHalfEven x = n ∧ x - (n : ℚ) ≤ 1 / 2) ∨
        (roundHalfEven x = n + 1 ∧ 1 / 2 ≤ x - (n : ℚ))) := by
  refine ⟨Int.floor x, Int.floor_le x, Int.lt_floor_add_one x, ?_⟩
  unfold roundHalfEven
  dsimp only
  split_ifs with h1 h2 h3
  · exact Or.inl ⟨rfl, le_of_lt h1⟩
  · exact Or.inr ⟨rfl, le_of_lt h2⟩
  · exact Or.inl ⟨rfl, not_lt.mp h2⟩
  · exact Or.inr ⟨rfl, not_lt.mp h1⟩

/-! ### Cash-out -/

/-- The cash-out items of a list of different services, added up, are at most the outflow
outside the cluster that went to an address labelled with one of them. -/
theorem cashOut_any_bound {Service : Type} [DecidableEq Service] (a : Asset)
    (cluster : Finset Addr) (labels : Addr -> Option Service) (ts : List (Transfer Addr)) :
    ∀ (services : List Service), services.Nodup ->
      (services.map (fun s => cashOutAmount a cluster labels s ts)).sum ≤
        total (fun t => isCounted a t && isOut t && !inCluster cluster t &&
          services.any (fun s => decide (labelOf labels t = some s))) ts := by
  intro services
  induction services with
  | nil => intro _; simp
  | cons s ss ih =>
    intro hnodup
    have hs : s ∉ ss := (List.nodup_cons.mp hnodup).1
    have h1 := ih (List.nodup_cons.mp hnodup).2
    have h2 : cashOutAmount a cluster labels s ts
        + total (fun t => isCounted a t && isOut t && !inCluster cluster t &&
            ss.any (fun s => decide (labelOf labels t = some s))) ts
        = total (fun t => isCounted a t && isOut t && !inCluster cluster t &&
            (s :: ss).any (fun s => decide (labelOf labels t = some s))) ts := by
      unfold cashOutAmount
      apply total_split
      intro t
      have hx : ¬(decide (labelOf labels t = some s) = true ∧
          ss.any (fun s' => decide (labelOf labels t = some s')) = true) := by
        rintro ⟨hl, hany⟩
        rw [decide_eq_true_eq] at hl
        rw [List.any_eq_true] at hany
        obtain ⟨s', hs', hd⟩ := hany
        simp only [decide_eq_true_eq] at hd
        rw [hl] at hd
        have hss : s = s' := Option.some.inj hd
        exact hs (by rw [hss]; exact hs')
      exact bool_split_and _ _ _ hx
    rw [List.map_cons, List.sum_cons]
    omega

/-! ### Days and the median -/

theorem daysBetween_eq (listing freeze : ℕ) :
    daysBetween listing freeze = ((freeze : ℤ) - (listing : ℤ)) / 86400000 := by
  unfold daysBetween dayMs
  have hpos : (0 : ℤ) ≤ ((86400000 : ℕ) : ℤ) := by positivity
  rw [Int.fdiv_eq_ediv_of_nonneg _ hpos]
  norm_num

/-- Two lists with the same values in a different order sort to the same list. -/
theorem sorted_eq_of_perm {xs ys : List ℤ} (h : xs.Perm ys) :
    xs.mergeSort (fun x y => decide (x ≤ y)) = ys.mergeSort (fun x y => decide (x ≤ y)) := by
  have htrans : ∀ a b c : ℤ, decide (a ≤ b) = true -> decide (b ≤ c) = true ->
      decide (a ≤ c) = true := by
    intro a b c hab hbc
    simp only [decide_eq_true_eq] at hab hbc ⊢
    omega
  have htotal : ∀ a b : ℤ, (decide (a ≤ b) || decide (b ≤ a)) = true := by
    intro a b
    simp only [Bool.or_eq_true, decide_eq_true_eq]
    omega
  apply List.Perm.eq_of_pairwise (le := fun x y => decide (x ≤ y) = true)
  · intro a b _ _ hab hba
    simp only [decide_eq_true_eq] at hab hba
    omega
  · exact List.pairwise_mergeSort htrans htotal xs
  · exact List.pairwise_mergeSort htrans htotal ys
  · exact (List.mergeSort_perm xs _).trans (h.trans (List.mergeSort_perm ys _).symm)

/-- What a median is: a value of the list, or half the sum of two values of the list. -/
theorem median_cases (xs : List ℤ) (m : ℚ) (h : median xs = some m) :
    (∃ v ∈ xs, m = ((v : ℤ) : ℚ)) ∨
      (∃ v ∈ xs, ∃ u ∈ xs, m = (((v + u : ℤ)) : ℚ) / 2) := by
  unfold median at h
  dsimp only at h
  have hmem : ∀ i, i < (xs.mergeSort (fun x y => decide (x ≤ y))).length ->
      (xs.mergeSort (fun x y => decide (x ≤ y))).getD i 0 ∈ xs := by
    intro i hi
    rw [List.getD_eq_getElem _ _ hi]
    exact List.mem_mergeSort.mp (List.getElem_mem hi)
  split_ifs at h with h0 h1
  · exact Or.inl ⟨_, hmem _ (by omega), (Option.some.inj h).symm⟩
  · exact Or.inr ⟨_, hmem _ (by omega), _, hmem _ (by omega), (Option.some.inj h).symm⟩

/-! ### The order of the input -/

theorem total_perm (p : Transfer Addr -> Bool) {ts ts' : List (Transfer Addr)}
    (h : ts.Perm ts') : total p ts = total p ts' :=
  ((h.filter p).map _).sum_eq

theorem countRows_perm (p : Transfer Addr -> Bool) {ts ts' : List (Transfer Addr)}
    (h : ts.Perm ts') : countRows p ts = countRows p ts' :=
  (h.filter p).length_eq

theorem net_perm (a : Asset) (p : Transfer Addr -> Bool) {ts ts' : List (Transfer Addr)}
    (h : ts.Perm ts') : net a p ts = net a p ts' :=
  ((h.filter _).map _).sum_eq

theorem destroyedWhere_perm (p : ℕ -> Bool) {evs evs' : List Event} (h : evs.Perm evs') :
    destroyedWhere p evs = destroyedWhere p evs' :=
  ((h.filter _).map _).sum_eq

theorem any_perm {α : Type} (p : α -> Bool) {l l' : List α} (h : l.Perm l') :
    l.any p = l'.any p := by
  rw [Bool.eq_iff_iff, List.any_eq_true, List.any_eq_true]
  constructor
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, h.mem_iff.mp hx, hp⟩
  · rintro ⟨x, hx, hp⟩
    exact ⟨x, h.mem_iff.mpr hx, hp⟩

theorem min?_perm {l l' : List ℕ} (h : l.Perm l') : l.min? = l'.min? := by
  cases hl : l.min? with
  | none =>
    rw [List.min?_eq_none_iff] at hl
    subst hl
    rw [List.Perm.eq_nil h.symm]
    rfl
  | some m =>
    rw [List.min?_eq_some_iff] at hl
    symm
    rw [List.min?_eq_some_iff]
    exact ⟨h.mem_iff.mp hl.1, fun b hb => hl.2 b (h.mem_iff.mpr hb)⟩

theorem freezeTime_perm {evs evs' : List Event} (h : evs.Perm evs') :
    freezeTime evs = freezeTime evs' := by
  unfold freezeTime
  exact min?_perm ((h.filter _).map _)

theorem hasFlow_perm (a : Asset) (cutoff : ℕ) {ts ts' : List (Transfer Addr)}
    {evs evs' : List Event} (h : ts.Perm ts') (he : evs.Perm evs') :
    hasFlow a ts evs cutoff = hasFlow a ts' evs' cutoff := by
  unfold hasFlow
  rw [any_perm _ h, any_perm _ he]

theorem flowOf_perm (a : Asset) (listing : ℕ) (cluster : Finset Addr) (cutoff : ℕ)
    {ts ts' : List (Transfer Addr)} {evs evs' : List Event}
    (h : ts.Perm ts') (he : evs.Perm evs') :
    flowOf a ts listing evs cluster cutoff = flowOf a ts' listing evs' cluster cutoff := by
  unfold flowOf outAfterListing totalIn totalOut balanceNow balanceAt outBefore inAfterListing
    intraIn intraOut entered destroyedUpTo destroyedBefore
  simp only [total_perm _ h, net_perm _ _ h, countRows_perm _ h, freezeTime_perm he,
    destroyedWhere_perm _ he]

theorem sumNat_perm (f : WalletInput Addr -> ℕ) {ws ws' : List (WalletInput Addr)}
    (h : ws.Perm ws') : sumNat ws f = sumNat ws' f :=
  (h.map f).sum_eq

theorem sumInt_perm (f : WalletInput Addr -> ℤ) {ws ws' : List (WalletInput Addr)}
    (h : ws.Perm ws') : sumInt ws f = sumInt ws' f :=
  (h.map f).sum_eq

/-! ## 1. The listing split adds up -/

theorem outBefore_add_outFrom (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) :
    outBefore a limit ts + outFrom a limit ts = totalOut a ts := by
  unfold outBefore outFrom totalOut
  apply total_split
  intro t
  cases isCounted a t <;> cases isOut t <;> simp
  omega

/-- The engine's subtraction gives the outflow at L or later. -/
theorem outAfterListing_eq_outFrom (a : Asset) (listing : ℕ) (ts : List (Transfer Addr)) :
    outAfterListing a listing ts = outFrom a listing ts := by
  have h := outBefore_add_outFrom a listing ts
  unfold outAfterListing
  omega

/-- The balance now is the balance at listing, plus what moved from L on, less what was
destroyed from L up to the cutoff. -/
theorem balanceNow_eq_balanceAt_add (a : Asset) (ts : List (Transfer Addr)) (evs : List Event)
    (listing cutoff : ℕ) (h : listing ≤ cutoff) :
    balanceNow a ts evs cutoff =
      balanceAt a listing ts evs + net a (fun t => decide (listing ≤ t.time)) ts
        - lostTerm a (destroyedWhere (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs) := by
  have hnet : net a (fun t => decide (t.time < listing)) ts
      + net a (fun t => decide (listing ≤ t.time)) ts = net a (fun _ => true) ts := by
    apply net_split
    intro t
    simp
    omega
  have hd : destroyedBefore listing evs
      + destroyedWhere (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs
      = destroyedUpTo cutoff evs := by
    unfold destroyedBefore destroyedUpTo
    apply destroyedWhere_split
    intro n
    simp
    omega
  unfold balanceNow balanceAt
  rw [<- hd, lostTerm_add, <- hnet]
  ring

/-! ## 2. The wallet table and the entry table agree -/

theorem totalIn_eq_intra_add_outside (a : Asset) (cluster : Finset Addr)
    (ts : List (Transfer Addr)) :
    totalIn a ts = intraIn a cluster ts +
      total (fun t => isCounted a t && isIn t && !inCluster cluster t) ts := by
  unfold totalIn intraIn
  symm
  apply total_split
  intro t
  cases isCounted a t <;> cases isIn t <;> cases inCluster cluster t <;> simp

theorem totalOut_eq_intra_add_outside (a : Asset) (cluster : Finset Addr)
    (ts : List (Transfer Addr)) :
    totalOut a ts = intraOut a cluster ts + outsideOut a cluster ts := by
  unfold totalOut intraOut outsideOut
  symm
  apply total_split
  intro t
  cases isCounted a t <;> cases isOut t <;> cases inCluster cluster t <;> simp

/-- An entry's inflow is its wallets' inflows less what they received from each other. -/
theorem entryTotalIn_add_intra (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryTotalIn a cluster ws + sumNat ws (fun w => intraIn a cluster w.transfers) =
      sumNat ws (fun w => totalIn a w.transfers) := by
  unfold entryTotalIn
  rw [sumNat_add]
  apply sumNat_congr
  intro w _
  have h := totalIn_eq_intra_add_outside a cluster w.transfers
  omega

/-- An entry's outflow is its wallets' outflows less what they sent each other. -/
theorem entryTotalOut_add_intra (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryTotalOut a cluster ws + sumNat ws (fun w => intraOut a cluster w.transfers) =
      sumNat ws (fun w => totalOut a w.transfers) := by
  unfold entryTotalOut
  rw [sumNat_add]
  apply sumNat_congr
  intro w _
  have h := totalOut_eq_intra_add_outside a cluster w.transfers
  unfold outsideOut at h
  omega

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
  have h := net_add_totalOut_le_entered a ha ts hwf
  have hl := lostTerm_nonneg a (destroyedUpTo cutoff evs)
  unfold balanceNow at hbal
  omega

theorem outBefore_le_totalOut (a : Asset) (limit : ℕ) (ts : List (Transfer Addr)) :
    outBefore a limit ts ≤ totalOut a ts := by
  have h := outBefore_add_outFrom a limit ts
  omega

/-- Entry: the same bound, when also the wallets' rows show no more received from the cluster
than sent to it. That holds when every wallet of the cluster is among `ws` with its full
history. -/
theorem entryTotalOut_le_entryEntered (a : Asset) (ha : a ≠ Asset.spam)
    (cluster : Finset Addr) (ws : List (WalletInput Addr)) (cutoff : ℕ)
    (hwf : ∀ w ∈ ws, ∀ t ∈ w.transfers, WellFormed t)
    (hmirror : intraInAll a cluster ws ≤ intraOutAll a cluster ws)
    (hbal : 0 ≤ entryBalanceNow a ws cutoff) :
    entryTotalOut a cluster ws ≤ entryEntered a cluster ws := by
  have h := entry_bound_aux a ha cluster cutoff ws hwf
  omega

theorem entryOutBefore_le_entryTotalOut (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryOutBefore a cluster ws ≤ entryTotalOut a cluster ws := by
  unfold entryOutBefore entryTotalOut
  apply sumNat_le
  intro w _
  apply total_mono
  intro t ht
  simp only [Bool.and_eq_true] at ht ⊢
  exact ht.1

theorem entryOutBeforeFreeze_le_entryTotalOut (a : Asset) (cluster : Finset Addr)
    (ws : List (WalletInput Addr)) :
    entryOutBeforeFreeze a cluster ws ≤ entryTotalOut a cluster ws := by
  unfold entryOutBeforeFreeze entryTotalOut
  apply sumNat_le
  intro w _
  split
  · exact Nat.zero_le _
  · apply total_mono
    intro t ht
    simp only [Bool.and_eq_true] at ht ⊢
    exact ht.1

/-- Without the cluster condition the entry bound fails. Witness: one wallet that received 1
from outside and 100 from a cluster wallet whose rows are not given, then sent 101 outside. -/
theorem entry_bound_needs_cluster_condition :
    ∃ (cluster : Finset ℕ) (ws : List (WalletInput ℕ)) (cutoff : ℕ),
      (∀ w ∈ ws, ∀ t ∈ w.transfers, WellFormed t) ∧
      0 ≤ entryBalanceNow Asset.usdt ws cutoff ∧
      entryEntered Asset.usdt cluster ws < entryTotalOut Asset.usdt cluster ws := by
  refine ⟨{7}, [⟨[⟨0, Asset.usdt, Direction.incoming, some 5, 1, 0, Kind.transfer, none⟩,
      ⟨0, Asset.usdt, Direction.incoming, some 7, 100, 0, Kind.transfer, none⟩,
      ⟨0, Asset.usdt, Direction.outgoing, some 6, 101, 0, Kind.transfer, none⟩], 0, []⟩], 0,
    ?_, ?_, ?_⟩
  · simp [WellFormed]
  · decide
  · decide

/-- A rounded share of a part within its whole lies between 0 and 1, within half a unit of the
fourth place of the exact fraction. -/
theorem share_bounds (part whole : ℕ) (hw : 0 < whole) (h : part ≤ whole) :
    ∃ q : ℚ, share part whole = some q ∧ 0 ≤ q ∧ q ≤ 1 ∧
      |q - (part : ℚ) / (whole : ℚ)| ≤ 1 / 20000 := by
  have hwq : (0 : ℚ) < (whole : ℚ) := by exact_mod_cast hw
  have hp0 : (0 : ℚ) ≤ (part : ℚ) / (whole : ℚ) := by positivity
  have hp1 : (part : ℚ) / (whole : ℚ) ≤ 1 := by
    rw [div_le_one hwq]
    exact_mod_cast h
  obtain ⟨n, hn1, hn2, hr⟩ := roundHalfEven_spec ((part : ℚ) / (whole : ℚ) * 10000)
  have hshare : share part whole =
      some ((roundHalfEven ((part : ℚ) / (whole : ℚ) * 10000) : ℚ) / 10000) := by
    unfold share
    split_ifs with h0
    · exact absurd h0 (Nat.pos_iff_ne_zero.mp hw)
    · rfl
  refine ⟨_, hshare, ?_⟩
  clear hshare
  generalize roundHalfEven ((part : ℚ) / (whole : ℚ) * 10000) = R at hr ⊢
  generalize (part : ℚ) / (whole : ℚ) = p at hp0 hp1 hn1 hn2 hr ⊢
  have key : (0 : ℚ) ≤ (R : ℚ) ∧ (R : ℚ) ≤ 10000 ∧ (R : ℚ) - p * 10000 ≤ 1 / 2 ∧
      -(1 / 2) ≤ (R : ℚ) - p * 10000 := by
    rcases hr with ⟨hR, hc⟩ | ⟨hR, hc⟩
    · subst hR
      have h0 : (0 : ℤ) ≤ R := by
        have h0' : (0 : ℚ) < (R : ℚ) + 1 := by linarith
        have h0'' : (0 : ℤ) < R + 1 := by exact_mod_cast h0'
        omega
      have h0q : (0 : ℚ) ≤ (R : ℚ) := by exact_mod_cast h0
      exact ⟨h0q, by linarith, by linarith, by linarith⟩
    · subst hR
      have h1 : n + 1 ≤ 10000 := by
        have h1' : (n : ℚ) < 10000 := by linarith
        have h1'' : n < 10000 := by exact_mod_cast h1'
        omega
      have h1q : ((n + 1 : ℤ) : ℚ) ≤ 10000 := by exact_mod_cast h1
      push_cast at h1q ⊢
      exact ⟨by linarith, h1q, by linarith, by linarith⟩
  obtain ⟨k1, k2, k3, k4⟩ := key
  refine ⟨by linarith, by linarith, ?_⟩
  rw [abs_le]
  constructor <;> linarith

/-! ## 4. The order of the input never matters -/

theorem walletFlow_perm (a : Asset) (listing : ℕ) (cluster : Finset Addr) (cutoff : ℕ)
    {ts ts' : List (Transfer Addr)} {evs evs' : List Event}
    (h : ts.Perm ts') (he : evs.Perm evs') :
    walletFlow a ts listing evs cluster cutoff = walletFlow a ts' listing evs' cluster cutoff := by
  unfold walletFlow
  rw [hasFlow_perm a cutoff h he, flowOf_perm a listing cluster cutoff h he]

theorem entryFlow_perm (a : Asset) (cluster : Finset Addr) (cutoff : ℕ)
    {ws ws' : List (WalletInput Addr)} (h : ws.Perm ws') :
    entryFlow a ws cluster cutoff = entryFlow a ws' cluster cutoff := by
  have hp := h.filter (fun w => hasFlow a w.transfers w.events cutoff)
  have hf := hp.filterMap (fun w =>
    if a = Asset.usdt then (freezeTime w.events).map (fun f => balanceAt a f w.transfers w.events)
    else none)
  have hl := hp.filterMap (fun w =>
    if a = Asset.usdt then some (destroyedUpTo cutoff w.events) else none)
  unfold entryFlow entryTotalIn entryTotalOut entryOutBefore entryInAfter entryEntered
    entryOutBeforeFreeze anyFrozen
  simp only [sumNat_perm _ h, sumNat_perm _ hp, sumInt_perm _ hp, hp.isEmpty_eq, hf.isEmpty_eq,
    hf.sum_eq, hl.isEmpty_eq, hl.sum_eq, any_perm _ h]

theorem excludedCount_perm (x : Exclusion) {ts ts' : List (Transfer Addr)} (h : ts.Perm ts') :
    excludedCount x ts = excludedCount x ts' := by
  unfold excludedCount
  exact countRows_perm _ h

/-! ## 5. Cash-out never passes the outflow outside the cluster -/

theorem cashOut_sum_le_outsideOut {Service : Type} [DecidableEq Service] (a : Asset)
    (cluster : Finset Addr) (labels : Addr -> Option Service) (ts : List (Transfer Addr))
    (services : List Service) (hnodup : services.Nodup) :
    (services.map (fun s => cashOutAmount a cluster labels s ts)).sum ≤
      outsideOut a cluster ts := by
  have h1 := cashOut_any_bound a cluster labels ts services hnodup
  refine le_trans h1 ?_
  unfold outsideOut
  apply total_mono
  intro t ht
  simp only [Bool.and_eq_true] at ht ⊢
  exact ht.1

/-! ## 6. Days and the median -/

/-- The day count is negative exactly when the freeze came before the listing. -/
theorem daysBetween_neg_iff (listing freeze : ℕ) :
    daysBetween listing freeze < 0 <-> freeze < listing := by
  rw [daysBetween_eq]
  omega

/-- The day count is the number of whole days from L to F, rounded down. -/
theorem daysBetween_floor (listing freeze : ℕ) :
    daysBetween listing freeze * (dayMs : ℤ) ≤ (freeze : ℤ) - (listing : ℤ) ∧
      (freeze : ℤ) - (listing : ℤ) < (daysBetween listing freeze + 1) * (dayMs : ℤ) := by
  rw [daysBetween_eq]
  unfold dayMs
  push_cast
  omega

theorem median_perm {xs ys : List ℤ} (h : xs.Perm ys) : median xs = median ys := by
  unfold median
  rw [sorted_eq_of_perm h]

/-- A median of whole days is whole or ends in one half. -/
theorem median_two_mul_int (xs : List ℤ) (m : ℚ) (h : median xs = some m) :
    ∃ k : ℤ, 2 * m = (k : ℚ) := by
  rcases median_cases xs m h with ⟨v, _, hm⟩ | ⟨v, _, u, _, hm⟩
  · exact ⟨2 * v, by rw [hm]; norm_cast⟩
  · exact ⟨v + u, by rw [hm]; ring⟩

/-- The median lies between two of the values. -/
theorem median_between (xs : List ℤ) (m : ℚ) (h : median xs = some m) :
    ∃ x ∈ xs, ∃ y ∈ xs, (x : ℚ) ≤ m ∧ m ≤ (y : ℚ) := by
  rcases median_cases xs m h with ⟨v, hv, hm⟩ | ⟨v, hv, u, hu, hm⟩
  · exact ⟨v, hv, v, hv, le_of_eq hm.symm, le_of_eq hm⟩
  · rcases le_total v u with hvu | hvu
    · have hq : (v : ℚ) ≤ (u : ℚ) := by exact_mod_cast hvu
      refine ⟨v, hv, u, hu, ?_, ?_⟩ <;> rw [hm] <;> push_cast <;> linarith
    · have hq : (u : ℚ) ≤ (v : ℚ) := by exact_mod_cast hvu
      refine ⟨u, hu, v, hv, ?_, ?_⟩ <;> rw [hm] <;> push_cast <;> linarith

end Theorems

end Measures
