import Measures
import Spec.Model

/-!
# The bridge between `Spec.Model` and `Measures`

`Spec/Model.lean` is the pure model that the contracts proved on the Rust port speak of: each
contract says that a Rust function returns exactly the value of a function of `Spec.Model`.
`Measures.lean` is the specification, with its 23 theorems.

This file proves that the two say the same thing. It has three parts.

1. The encodings: how a value of `Spec.Model` is read as a value of `Measures`.
2. The bridge: every function of `Spec.Model` that has a counterpart in `Measures` equals that
   counterpart on the encoded input. Where the model clamps a number (an amount of 2 ^ 127 or
   more read as a signed number, a day count outside 64 bits) the equality carries a
   hypothesis that keeps the input clear of the clamp, and says so.
3. The 23 theorems of `Measures.lean`, restated on the functions of `Spec.Model` and proved
   from the `Measures` theorem through the bridge.

`Spec/Model.lean` is kept byte for byte as it was returned. Nothing here changes it or
`Measures.lean`.
-/

namespace Bridge

open Spec.Model

/-! ## Part 1. The encodings -/

/-- The asset of the model as the asset of the specification. -/
def encAsset : Asset -> Measures.Asset
  | Asset.Stable => Measures.Asset.usdt
  | Asset.Native => Measures.Asset.trx
  | Asset.Spam => Measures.Asset.spam

def encDirection : Direction -> Measures.Direction
  | Direction.Incoming => Measures.Direction.incoming
  | Direction.Outgoing => Measures.Direction.outgoing

def encKind : Kind -> Measures.Kind
  | Kind.Transfer => Measures.Kind.transfer
  | Kind.Fee => Measures.Kind.fee
  | Kind.Stake => Measures.Kind.stake
  | Kind.Unstake => Measures.Kind.unstake
  | Kind.Reward => Measures.Kind.reward

def encExclusion : Exclusion -> Measures.Exclusion
  | Exclusion.Spam => Measures.Exclusion.spam
  | Exclusion.ZeroValue => Measures.Exclusion.zeroValue
  | Exclusion.Lookalike => Measures.Exclusion.lookalike

def encEventName : EventName -> Measures.EventName
  | EventName.Added => Measures.EventName.added
  | EventName.Removed => Measures.EventName.removed
  | EventName.Destroyed => Measures.EventName.destroyed

/-- A row of the model as a row of the specification. The address type of the specification
is the address type of the model. Amounts and times are the same whole numbers. -/
def encTransfer (t : Transfer) : Measures.Transfer Addr :=
  { wallet := t.wallet
    asset := encAsset t.asset
    direction := encDirection t.direction
    counterparty := t.counterparty
    amount := t.amount
    time := t.time
    kind := encKind t.kind
    excluded := t.excluded.map encExclusion }

def encEvent (e : Event) : Measures.Event :=
  { name := encEventName e.name, time := e.time, amount := e.amount }

def encWallet (w : WalletInput) : Measures.WalletInput Addr :=
  { transfers := w.transfers.map encTransfer
    listing := w.listing
    events := w.events.map encEvent }

/-- A cluster of the model, a list read as a set, as the finite set of the specification. -/
def encCluster (cluster : List Addr) : Finset Addr := cluster.toFinset

/-- The labels of the model, a list of pairs where the first pair for an address is its
label, as the function of the specification. -/
def encLabels (labels : List (Addr × Service)) : Addr -> Option Service :=
  fun c => (labels.find? fun pair => pair.1 == c).map Prod.snd

/-- A share of the specification (a fraction with 4 places) in ten-thousandths. -/
def shareCode (q : ℚ) : Nat := (Int.floor (q * 10000)).toNat

/-- A share of the model (ten-thousandths) as the fraction it stands for. -/
def shareValue (n : Nat) : ℚ := (n : ℚ) / 10000

/-- A median of the specification as twice its value. -/
def medianCode (m : ℚ) : Int := Int.floor (2 * m)

/-- A median of the model (twice the value) as the value it stands for. -/
def medianValue (k : Int) : ℚ := (k : ℚ) / 2

/-- The flow record of the specification as the flow record of the model, field by field:
the outflow after listing as a signed number, the two shares in ten-thousandths. -/
def flowCode (s : Measures.Flow) : Spec.Model.Flow :=
  { total_in := s.totalIn
    total_out := s.totalOut
    balance_now := s.balanceNow
    balance_at_listing := s.balanceAtListing
    out_before_listing := s.outBeforeListing
    out_after_listing := (s.outAfterListing : Int)
    in_after_listing := s.inAfterListing
    balance_at_freeze := s.balanceAtFreeze
    destroyed := s.destroyed
    share_out_before_listing := s.shareOutBeforeListing.map shareCode
    share_out_before_freeze := s.shareOutBeforeFreeze.map shareCode
    intra_cluster_in := s.intraClusterIn
    intra_cluster_out := s.intraClusterOut
    transfers_in := s.transfersIn
    transfers_out := s.transfersOut }

/-- The entry flow record of the specification as that of the model, field by field. -/
def entryFlowCode (s : Measures.EntryFlow) : Spec.Model.EntryFlow :=
  { total_in := s.totalIn
    total_out := s.totalOut
    balance_now := s.balanceNow
    balance_at_listing := s.balanceAtListing
    out_before_listing := s.outBeforeListing
    out_after_listing := (s.outAfterListing : Int)
    in_after_listing := s.inAfterListing
    balance_at_freeze := s.balanceAtFreeze
    destroyed := s.destroyed
    share_out_before_listing := s.shareOutBeforeListing.map shareCode
    share_out_before_freeze := s.shareOutBeforeFreeze.map shareCode
    intra_cluster_in := s.intraClusterIn
    intra_cluster_out := s.intraClusterOut
    transfers_in := s.transfersIn
    transfers_out := s.transfersOut }

@[simp] theorem encTransfer_amount (t : Transfer) : (encTransfer t).amount = t.amount := rfl
@[simp] theorem encTransfer_time (t : Transfer) : (encTransfer t).time = t.time := rfl
@[simp] theorem encTransfer_counterparty (t : Transfer) :
    (encTransfer t).counterparty = t.counterparty := rfl
@[simp] theorem encTransfer_asset (t : Transfer) : (encTransfer t).asset = encAsset t.asset := rfl
@[simp] theorem encEvent_time (e : Event) : (encEvent e).time = e.time := rfl
@[simp] theorem encEvent_amount (e : Event) : (encEvent e).amount = e.amount := rfl
@[simp] theorem encWallet_transfers (w : WalletInput) :
    (encWallet w).transfers = w.transfers.map encTransfer := rfl
@[simp] theorem encWallet_listing (w : WalletInput) : (encWallet w).listing = w.listing := rfl
@[simp] theorem encWallet_events (w : WalletInput) :
    (encWallet w).events = w.events.map encEvent := rfl

/-! ## The hypotheses that keep the input clear of a clamp

`to_signed` in the model reads an amount of 2 ^ 127 or more as 2 ^ 127 - 1, as the Rust code
does. The specification has no such limit. So every equality that goes through a signed sum
needs the amounts in it to be below 2 ^ 127. Two plain conditions say that. Both follow from
the bound of the model (2 ^ 112), which is how the 23 theorems below use them.
-/

/-- Every row has an amount below 2 ^ 127. -/
def RowsSmall (ts : List Transfer) : Prop := ∀ t ∈ ts, t.amount < 2 ^ 127

/-- The stated amounts of the events add up to less than 2 ^ 127. -/
def EventsSmall (evs : List Event) : Prop := eventsAmount evs < 2 ^ 127

/-- A wallet whose rows and events are both small. -/
def WalletSmall (w : WalletInput) : Prop := RowsSmall w.transfers ∧ EventsSmall w.events

/-- The listing time of the wallet and the times of its events fit 64 bits. -/
def WalletTimesFit (w : WalletInput) : Prop :=
  w.listing < 2 ^ 64 ∧ ∀ e ∈ w.events, e.time < 2 ^ 64

theorem amount_le_rowsAmount (ts : List Transfer) : ∀ t ∈ ts, t.amount ≤ rowsAmount ts := by
  induction ts with
  | nil => intro t ht; cases ht
  | cons x xs ih =>
    intro t ht
    have hsum : rowsAmount (x :: xs) = x.amount + rowsAmount xs := by simp [rowsAmount]
    rcases List.mem_cons.mp ht with h | h
    · rw [h]; omega
    · have := ih t h; omega

theorem rowsSmall_of_rowsAmount_lt (ts : List Transfer) (h : rowsAmount ts < 2 ^ 127) :
    RowsSmall ts := by
  intro t ht
  have := amount_le_rowsAmount ts t ht
  omega

theorem rowsSmall_of_rowsWithinBound (ts : List Transfer) (h : RowsWithinBound ts) :
    RowsSmall ts := by
  apply rowsSmall_of_rowsAmount_lt
  unfold RowsWithinBound BOUND at h
  omega

theorem walletAmount_le_walletsAmount (ws : List WalletInput) :
    ∀ w ∈ ws, rowsAmount w.transfers + eventsAmount w.events ≤ walletsAmount ws := by
  induction ws with
  | nil => intro w hw; cases hw
  | cons x xs ih =>
    intro w hw
    have hsum : walletsAmount (x :: xs) =
        (rowsAmount x.transfers + eventsAmount x.events) + walletsAmount xs := by
      simp [walletsAmount]
    rcases List.mem_cons.mp hw with h | h
    · rw [h]; omega
    · have := ih w h; omega

theorem walletSmall_of_withinBound (ws : List WalletInput) (h : WithinBound ws) :
    ∀ w ∈ ws, WalletSmall w := by
  intro w hw
  have h1 := walletAmount_le_walletsAmount ws w hw
  unfold WithinBound BOUND at h
  constructor
  · apply rowsSmall_of_rowsAmount_lt
    omega
  · unfold EventsSmall
    omega

theorem small_of_rowsEventsWithinBound (ts : List Transfer) (evs : List Event)
    (h : RowsEventsWithinBound ts evs) : RowsSmall ts ∧ EventsSmall evs := by
  have := walletSmall_of_withinBound _ h { transfers := ts, listing := 0, events := evs }
    (by simp)
  exact this

/-! ## Part 2. The bridge

### One row
-/

theorem asset_beq (x a : Asset) : (x == a) = decide (encAsset x = encAsset a) := by
  cases x <;> cases a <;> rfl

theorem encAsset_eq_iff (x a : Asset) : encAsset x = encAsset a <-> x = a := by
  cases x <;> cases a <;> simp [encAsset]

theorem contains_eq (cluster : List Addr) (c : Addr) :
    contains cluster c = decide (c ∈ encCluster cluster) := by
  rw [Bool.eq_iff_iff]
  simp [contains, encCluster]

theorem in_cluster_eq (cluster : List Addr) (t : Transfer) :
    in_cluster cluster t = Measures.inCluster (encCluster cluster) (encTransfer t) := by
  unfold in_cluster Measures.inCluster
  cases h : t.counterparty <;> simp [h, contains_eq]

theorem is_in_eq (t : Transfer) : is_in t = Measures.isIn (encTransfer t) := by
  obtain ⟨w, a, d, c, amt, time, k, x⟩ := t
  cases d <;> rfl

theorem is_out_eq (t : Transfer) : is_out t = Measures.isOut (encTransfer t) := by
  obtain ⟨w, a, d, c, amt, time, k, x⟩ := t
  cases d <;> rfl

theorem is_counted_eq (a : Asset) (t : Transfer) :
    is_counted a t = Measures.isCounted (encAsset a) (encTransfer t) := by
  obtain ⟨w, asset, d, c, amt, time, k, x⟩ := t
  cases a <;> cases asset <;> cases k <;> rcases x with _ | (_ | _ | _) <;> rfl

theorem is_entered_eq (a : Asset) (t : Transfer) :
    is_entered a t = Measures.isEntered (encAsset a) (encTransfer t) := by
  obtain ⟨w, asset, d, c, amt, time, k, x⟩ := t
  cases a <;> cases asset <;> cases d <;> cases k <;> rcases x with _ | (_ | _ | _) <;> rfl

theorem excluded_beq (x : Exclusion) (t : Transfer) :
    (t.excluded == some x) = decide ((encTransfer t).excluded = some (encExclusion x)) := by
  obtain ⟨w, asset, d, c, amt, time, k, e⟩ := t
  cases x <;> rcases e with _ | (_ | _ | _) <;> rfl

/-- `to_signed` is the amount itself below 2 ^ 127. -/
theorem to_signed_eq (x : Nat) (h : x < 2 ^ 127) : to_signed x = (x : Int) := by
  unfold to_signed
  split_ifs
  rfl

/-- At 2 ^ 127 the clamp is taken: the model reads the amount as 2 ^ 127 - 1. So the
hypothesis of `to_signed_eq` cannot be dropped. -/
theorem to_signed_clamps : to_signed (2 ^ 127) = 2 ^ 127 - 1 := by
  decide

/-- What a row adds to the balance: the same in both, for an amount below 2 ^ 127. -/
theorem signed_eq (t : Transfer) (h : t.amount < 2 ^ 127) :
    signed t = Measures.signed (encTransfer t) := by
  obtain ⟨w, a, d, c, amt, time, k, x⟩ := t
  have h' : to_signed amt = (amt : Int) := to_signed_eq amt h
  cases a <;> cases d <;> cases k <;>
    simp [signed, Measures.signed, encTransfer, encAsset, encDirection, encKind, h']

/-- The shape of a row: the truth value of the model is the proposition of the
specification. -/
theorem well_formed_iff (t : Transfer) :
    well_formed t = true <-> Measures.WellFormed (encTransfer t) := by
  obtain ⟨w, a, d, c, amt, time, k, x⟩ := t
  cases a <;> cases d <;> cases k <;> rcases x with _ | (_ | _ | _) <;> cases c <;>
    simp [well_formed, Measures.WellFormed, encTransfer, encAsset, encDirection, encKind,
      encExclusion]

/-! ### Filters and sums over the rows -/

/-- A filtered sum over a list is the filtered sum over the encoded list, when the filters
agree on every element and the summed values agree on every element kept. -/
theorem sum_filter_map_enc {α β M : Type} [AddMonoid M] (enc : α -> β) (p : α -> Bool)
    (q : β -> Bool) (f : α -> M) (g : β -> M) (l : List α)
    (hp : ∀ x ∈ l, p x = q (enc x)) (hf : ∀ x ∈ l, p x = true -> f x = g (enc x)) :
    ((l.filter p).map f).sum = (((l.map enc).filter q).map g).sum := by
  induction l with
  | nil => simp
  | cons x l ih =>
    have hx := hp x (by simp)
    have ih' := ih (fun y hy => hp y (List.mem_cons_of_mem _ hy))
      (fun y hy => hf y (List.mem_cons_of_mem _ hy))
    cases hpx : p x
    · have hq : q (enc x) = false := by rw [<- hx, hpx]
      simp [hpx, hq, ih']
    · have hq : q (enc x) = true := by rw [<- hx, hpx]
      have hfx := hf x (by simp) hpx
      simp [hpx, hq, ih', hfx]

/-- The number of elements a filter keeps is the same on the encoded list. -/
theorem length_filter_map_enc {α β : Type} (enc : α -> β) (p : α -> Bool) (q : β -> Bool)
    (l : List α) (hp : ∀ x ∈ l, p x = q (enc x)) :
    (l.filter p).length = ((l.map enc).filter q).length := by
  induction l with
  | nil => simp
  | cons x l ih =>
    have hx := hp x (by simp)
    have ih' := ih (fun y hy => hp y (List.mem_cons_of_mem _ hy))
    cases hpx : p x
    · have hq : q (enc x) = false := by rw [<- hx, hpx]
      simp [hpx, hq, ih']
    · have hq : q (enc x) = true := by rw [<- hx, hpx]
      simp [hpx, hq, ih']

/-- `total`: equal when the two filters agree on every row. -/
theorem total_map (p : Transfer -> Bool) (q : Measures.Transfer Addr -> Bool)
    (ts : List Transfer) (h : ∀ t ∈ ts, p t = q (encTransfer t)) :
    total p ts = Measures.total q (ts.map encTransfer) := by
  unfold total Measures.total
  exact sum_filter_map_enc encTransfer p q _ _ ts h (fun _ _ _ => rfl)

/-- `count_rows`: equal when the two filters agree on every row. -/
theorem count_rows_map (p : Transfer -> Bool) (q : Measures.Transfer Addr -> Bool)
    (ts : List Transfer) (h : ∀ t ∈ ts, p t = q (encTransfer t)) :
    count_rows p ts = Measures.countRows q (ts.map encTransfer) := by
  unfold count_rows Measures.countRows
  exact length_filter_map_enc encTransfer p q ts h

/-- `net`: equal when the two filters agree on every row and every amount is below
2 ^ 127. -/
theorem net_map (a : Asset) (p : Transfer -> Bool) (q : Measures.Transfer Addr -> Bool)
    (ts : List Transfer) (h : ∀ t ∈ ts, p t = q (encTransfer t)) (hs : RowsSmall ts) :
    net a p ts = Measures.net (encAsset a) q (ts.map encTransfer) := by
  unfold net Measures.net
  apply sum_filter_map_enc encTransfer
  · intro t ht
    rw [h t ht, asset_beq]
    rfl
  · intro t ht _
    exact signed_eq t (hs t ht)

/-! ### Issuer events -/

theorem is_added_eq (e : Event) : is_added e = Measures.isAdded (encEvent e) := by
  obtain ⟨n, t, m⟩ := e
  cases n <;> rfl

theorem is_destroy_eq (e : Event) : is_destroy e = Measures.isDestroy (encEvent e) := by
  obtain ⟨n, t, m⟩ := e
  cases n <;> rfl

/-- The loop of `freeze_time`, started from any running value: the smallest of that value and
the times of the "added" events. -/
theorem foldl_freezeStep (evs : List Event) (acc : Option Nat) :
    evs.foldl freezeStep acc = (acc.toList ++ (evs.filter is_added).map Event.time).min? := by
  induction evs generalizing acc with
  | nil => cases acc <;> simp
  | cons e evs ih =>
    rw [List.foldl_cons, ih]
    cases he : is_added e
    · simp [freezeStep, he]
    · cases acc with
      | none => simp [freezeStep, he]
      | some f =>
        have hstep : freezeStep (some f) e = some (min f e.time) := by
          by_cases h : e.time < f
          · simp [freezeStep, he, h, Nat.min_eq_right (Nat.le_of_lt h)]
          · simp [freezeStep, he, h, Nat.min_eq_left (Nat.le_of_not_lt h)]
        have hfilter : List.filter is_added (e :: evs) = e :: List.filter is_added evs := by
          simp [he]
        rw [hstep, hfilter]
        rfl

theorem added_times_eq (evs : List Event) :
    (evs.filter is_added).map Event.time =
      ((evs.map encEvent).filter Measures.isAdded).map (fun e => e.time) := by
  induction evs with
  | nil => rfl
  | cons e evs ih =>
    have he := is_added_eq e
    cases h : is_added e
    · rw [h] at he
      simp [h, <- he, ih]
    · rw [h] at he
      simp [h, <- he, ih]

theorem foldl_freezeStep_none (evs : List Event) :
    freeze_time evs = ((evs.filter is_added).map Event.time).min? := by
  unfold freeze_time
  rw [foldl_freezeStep]
  rfl

/-- `freeze_time`: the loop of the model gives the smallest "added" time of the
specification. No hypothesis. -/
theorem freeze_time_eq (evs : List Event) :
    freeze_time evs = Measures.freezeTime (evs.map encEvent) := by
  unfold freeze_time Measures.freezeTime
  rw [foldl_freezeStep, <- added_times_eq]
  rfl

/-- `destroyed_where` with the amount read by `getD`, as the specification reads it. -/
theorem destroyed_where_def (p : Nat -> Bool) (evs : List Event) :
    destroyed_where p evs =
      ((evs.filter fun e => is_destroy e && p e.time).map fun e => e.amount.getD 0).sum := by
  unfold destroyed_where
  congr 1
  apply List.map_congr_left
  intro e _
  cases e.amount <;> rfl

theorem destroyed_where_eq (p : Nat -> Bool) (evs : List Event) :
    destroyed_where p evs = Measures.destroyedWhere p (evs.map encEvent) := by
  rw [destroyed_where_def]
  unfold Measures.destroyedWhere
  apply sum_filter_map_enc encEvent
  · intro e _
    rw [is_destroy_eq]
    rfl
  · intro e _ _
    rfl

theorem destroyed_before_eq (limit : Nat) (evs : List Event) :
    destroyed_before limit evs = Measures.destroyedBefore limit (evs.map encEvent) :=
  destroyed_where_eq _ evs

theorem destroyed_up_to_eq (cutoff : Nat) (evs : List Event) :
    destroyed_up_to cutoff evs = Measures.destroyedUpTo cutoff (evs.map encEvent) :=
  destroyed_where_eq _ evs

/-- What the events destroy, whatever the filter, is at most their stated amounts. -/
theorem destroyed_where_le (p : Nat -> Bool) (evs : List Event) :
    destroyed_where p evs ≤ eventsAmount evs := by
  rw [destroyed_where_def]
  unfold eventsAmount
  induction evs with
  | nil => simp
  | cons e es ih =>
    cases hc : (is_destroy e && p e.time)
    · simp only [List.filter_cons, hc, List.map_cons, List.sum_cons]
      simp only [Bool.false_eq_true, ite_false]
      omega
    · simp only [List.filter_cons, hc, List.map_cons, List.sum_cons, ite_true]
      omega

/-- `lost_term`: the same for a destroyed amount below 2 ^ 127. -/
theorem lost_term_eq (a : Asset) (d : Nat) (h : d < 2 ^ 127) :
    lost_term a d = Measures.lostTerm (encAsset a) d := by
  unfold lost_term Measures.lostTerm
  rw [to_signed_eq d h]
  cases a <;> simp [encAsset]

/-! ### Wallet measures

The sums of amounts need no hypothesis: the model adds whole numbers with no limit, as the
specification does.
-/

theorem total_in_eq (a : Asset) (ts : List Transfer) :
    total_in a ts = Measures.totalIn (encAsset a) (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_in_eq])

theorem total_out_eq (a : Asset) (ts : List Transfer) :
    total_out a ts = Measures.totalOut (encAsset a) (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_out_eq])

theorem out_before_eq (a : Asset) (limit : Nat) (ts : List Transfer) :
    out_before a limit ts = Measures.outBefore (encAsset a) limit (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_out_eq]; rfl)

theorem out_from_eq (a : Asset) (limit : Nat) (ts : List Transfer) :
    out_from a limit ts = Measures.outFrom (encAsset a) limit (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_out_eq]; rfl)

/-- `out_after_listing`: the model subtracts signed numbers, the specification subtracts
whole numbers and stops at 0. They agree because the part before never passes the whole. -/
theorem out_after_listing_eq (a : Asset) (listing : Nat) (ts : List Transfer) :
    out_after_listing a listing ts =
      ((Measures.outAfterListing (encAsset a) listing (ts.map encTransfer) : Nat) : Int) := by
  unfold out_after_listing Measures.outAfterListing
  rw [total_out_eq, out_before_eq]
  have h := Measures.outBefore_le_totalOut (encAsset a) listing (ts.map encTransfer)
  omega

theorem in_after_listing_eq (a : Asset) (listing : Nat) (ts : List Transfer) :
    in_after_listing a listing ts =
      Measures.inAfterListing (encAsset a) listing (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_in_eq]; rfl)

theorem intra_in_eq (a : Asset) (cluster : List Addr) (ts : List Transfer) :
    intra_in a cluster ts =
      Measures.intraIn (encAsset a) (encCluster cluster) (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_in_eq, in_cluster_eq])

theorem intra_out_eq (a : Asset) (cluster : List Addr) (ts : List Transfer) :
    intra_out a cluster ts =
      Measures.intraOut (encAsset a) (encCluster cluster) (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq])

theorem entered_eq (a : Asset) (ts : List Transfer) :
    entered a ts = Measures.entered (encAsset a) (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_entered_eq])

/-- `balance_now`: equal when every row amount is below 2 ^ 127 and what was destroyed up to
the cutoff is below 2 ^ 127. -/
theorem balance_now_eq (a : Asset) (ts : List Transfer) (evs : List Event) (cutoff : Nat)
    (hts : RowsSmall ts) (hd : destroyed_up_to cutoff evs < 2 ^ 127) :
    balance_now a ts evs cutoff =
      Measures.balanceNow (encAsset a) (ts.map encTransfer) (evs.map encEvent) cutoff := by
  unfold balance_now Measures.balanceNow
  rw [net_map a (fun _ => true) (fun _ => true) ts (fun _ _ => rfl) hts, lost_term_eq a _ hd,
    destroyed_up_to_eq]

/-- `balance_at`: equal when every row amount is below 2 ^ 127 and what was destroyed before
the limit is below 2 ^ 127. -/
theorem balance_at_eq (a : Asset) (limit : Nat) (ts : List Transfer) (evs : List Event)
    (hts : RowsSmall ts) (hd : destroyed_before limit evs < 2 ^ 127) :
    balance_at a limit ts evs =
      Measures.balanceAt (encAsset a) limit (ts.map encTransfer) (evs.map encEvent) := by
  unfold balance_at Measures.balanceAt
  rw [net_map a (fun t => decide (t.time < limit)) (fun t => decide (t.time < limit)) ts
      (fun _ _ => rfl) hts,
    lost_term_eq a _ hd, destroyed_before_eq]

theorem destroyed_up_to_small (cutoff : Nat) (evs : List Event) (h : EventsSmall evs) :
    destroyed_up_to cutoff evs < 2 ^ 127 :=
  Nat.lt_of_le_of_lt (destroyed_where_le _ evs) h

theorem destroyed_before_small (limit : Nat) (evs : List Event) (h : EventsSmall evs) :
    destroyed_before limit evs < 2 ^ 127 :=
  Nat.lt_of_le_of_lt (destroyed_where_le _ evs) h

/-! ### Days

The model keeps two guards of the Rust code: the division guard, never taken, and the
conversion to 64 bits, which gives 0 for a day count that does not fit. The specification has
no such guard. So the equality holds when the day count fits 64 bits, and it does whenever
both times fit 64 bits (they are `u64` in Rust).
-/

theorem DAY_MS_eq : DAY_MS = Measures.dayMs := rfl

theorem daysQuotient_eq (diff : Int) : daysQuotient diff = diff / 86400000 := by
  unfold daysQuotient DAY_MS
  norm_num

/-- `days_between`: equal when the day count of the specification fits 64 bits. -/
theorem days_between_eq_of_fits (listing freeze : Nat)
    (h : -2 ^ 63 ≤ Measures.daysBetween listing freeze ∧
      Measures.daysBetween listing freeze < 2 ^ 63) :
    days_between listing freeze = Measures.daysBetween listing freeze := by
  rw [Measures.daysBetween_eq] at h ⊢
  unfold days_between
  simp only [daysQuotient_eq]
  split_ifs
  rfl

/-- `days_between`: equal when both times fit 64 bits. -/
theorem days_between_eq (listing freeze : Nat) (hl : listing < 2 ^ 64) (hf : freeze < 2 ^ 64) :
    days_between listing freeze = Measures.daysBetween listing freeze := by
  apply days_between_eq_of_fits
  rw [Measures.daysBetween_eq]
  omega

/-- Outside 64 bits the two disagree: with a listing time of (2 ^ 63 + 1) days in
milliseconds and a freeze time of 0, the specification counts -(2 ^ 63 + 1) days and the
model gives 0. This input cannot reach the Rust function, whose times are `u64`. -/
theorem days_between_differs_outside_64_bits :
    days_between ((2 ^ 63 + 1) * 86400000) 0 = 0 ∧
      Measures.daysBetween ((2 ^ 63 + 1) * 86400000) 0 = -(2 ^ 63 + 1) := by
  constructor
  · unfold days_between
    simp only [daysQuotient_eq]
    norm_num
  · rw [Measures.daysBetween_eq]
    norm_num

theorem freeze_time_lt (evs : List Event) (f : Nat) (hf : freeze_time evs = some f)
    (h : ∀ e ∈ evs, e.time < 2 ^ 64) : f < 2 ^ 64 := by
  rw [foldl_freezeStep_none] at hf
  rw [List.min?_eq_some_iff] at hf
  obtain ⟨e, he, rfl⟩ := List.mem_map.mp hf.1
  exact h e (List.mem_filter.mp he).1

/-- `days_listing_to_freeze`: equal when the listing time and the event times fit 64 bits. -/
theorem days_listing_to_freeze_eq (listing : Nat) (evs : List Event) (hl : listing < 2 ^ 64)
    (h : ∀ e ∈ evs, e.time < 2 ^ 64) :
    days_listing_to_freeze listing evs =
      Measures.daysListingToFreeze listing (evs.map encEvent) := by
  unfold days_listing_to_freeze Measures.daysListingToFreeze
  rw [<- freeze_time_eq]
  cases hf : freeze_time evs with
  | none => rfl
  | some f =>
    have := days_between_eq listing f hl (freeze_time_lt evs f hf h)
    simp [this]

/-! ### Shares

The model returns a share in ten-thousandths, rounded half to even on whole numbers. The
specification returns the fraction with 4 places, rounded half to even on the exact
fraction. No hypothesis: the model multiplies whole numbers with no limit.
-/

/-- Rounding the exact fraction `n / d` half to even gives the whole-number rounding of the
model. -/
theorem roundHalfEven_div (n d : Nat) (hd : d ≠ 0) :
    Measures.roundHalfEven ((n : ℚ) / (d : ℚ)) = ((round_half_even n d : Nat) : Int) := by
  have hdpos : 0 < d := Nat.pos_of_ne_zero hd
  have hdq : (0 : ℚ) < (d : ℚ) := by exact_mod_cast hdpos
  have hqr : d * (n / d) + n % d = n := Nat.div_add_mod n d
  have hr : n % d < d := Nat.mod_lt n hdpos
  have hqr' : (n : ℚ) = (d : ℚ) * ((n / d : Nat) : ℚ) + ((n % d : Nat) : ℚ) := by
    exact_mod_cast hqr.symm
  have hx : (n : ℚ) / (d : ℚ) = ((n / d : Nat) : ℚ) + ((n % d : Nat) : ℚ) / (d : ℚ) := by
    rw [eq_comm, hqr']
    field_simp
  have hρ0 : (0 : ℚ) ≤ ((n % d : Nat) : ℚ) / (d : ℚ) := by positivity
  have hρ1 : ((n % d : Nat) : ℚ) / (d : ℚ) < 1 := by
    rw [div_lt_one hdq]
    exact_mod_cast hr
  have hfloor : Int.floor ((n : ℚ) / (d : ℚ)) = ((n / d : Nat) : Int) := by
    rw [Int.floor_eq_iff, hx, Int.cast_natCast]
    constructor <;> linarith
  have hfrac : (n : ℚ) / (d : ℚ) - ((((n / d : Nat) : Int)) : ℚ) =
      ((n % d : Nat) : ℚ) / (d : ℚ) := by
    rw [hx, Int.cast_natCast]
    ring
  have hlt : ((n % d : Nat) : ℚ) / (d : ℚ) < 1 / 2 <-> n % d * 2 < d := by
    rw [div_lt_iff₀ hdq]
    constructor
    · intro h
      have h2 : (((n % d * 2 : Nat)) : ℚ) < ((d : Nat) : ℚ) := by push_cast; linarith
      exact_mod_cast h2
    · intro h
      have h2 : (((n % d * 2 : Nat)) : ℚ) < ((d : Nat) : ℚ) := by exact_mod_cast h
      push_cast at h2
      linarith
  have hgt : 1 / 2 < ((n % d : Nat) : ℚ) / (d : ℚ) <-> d < n % d * 2 := by
    rw [lt_div_iff₀ hdq]
    constructor
    · intro h
      have h2 : ((d : Nat) : ℚ) < (((n % d * 2 : Nat)) : ℚ) := by push_cast; linarith
      exact_mod_cast h2
    · intro h
      have h2 : ((d : Nat) : ℚ) < (((n % d * 2 : Nat)) : ℚ) := by exact_mod_cast h
      push_cast at h2
      linarith
  have hpar : (((n / d : Nat) : Int) % 2 = 0) <-> (n / d) % 2 = 0 := by omega
  unfold Measures.roundHalfEven round_half_even
  simp only [hfloor, hfrac, hlt, hgt, hpar, hd, ite_false]
  split_ifs <;> simp

/-- `share`: the fraction of the specification is the ten-thousandths of the model over
10000. No hypothesis. -/
theorem share_value (part whole : Nat) :
    Measures.share part whole = (share part whole).map shareValue := by
  unfold Measures.share share
  by_cases hw : whole = 0
  · simp [hw]
  · have hx : (part : ℚ) / (whole : ℚ) * 10000 = (((part * 10000 : Nat)) : ℚ) / (whole : ℚ) := by
      push_cast
      ring
    simp only [hw, ite_false, Option.map_some, hx, roundHalfEven_div _ _ hw, SHARE_UNIT,
      shareValue]
    simp

theorem shareCode_shareValue (n : Nat) : shareCode (shareValue n) = n := by
  unfold shareCode shareValue
  have h : (n : ℚ) / 10000 * 10000 = ((n : Int) : ℚ) := by
    push_cast
    ring
  rw [h, Int.floor_intCast]
  simp

/-- `share`: the ten-thousandths of the model are the code of the fraction of the
specification. No hypothesis. -/
theorem share_eq (part whole : Nat) :
    share part whole = (Measures.share part whole).map shareCode := by
  rw [share_value]
  cases share part whole <;> simp [shareCode_shareValue]

/-! ### The median

The model sorts by inserting each value in turn and returns twice the median. The
specification sorts by merging and returns the median as a fraction. No hypothesis.
-/

theorem insertBefore_perm (v : Int) (l : List Int) : (insertBefore v l).Perm (v :: l) := by
  induction l with
  | nil => exact List.Perm.refl _
  | cons x xs ih =>
    unfold insertBefore
    split_ifs with h
    · exact List.Perm.refl _
    · exact (ih.cons x).trans (List.Perm.swap v x xs)

theorem insertBefore_sorted (v : Int) (l : List Int)
    (h : l.Pairwise (fun x y => decide (x ≤ y) = true)) :
    (insertBefore v l).Pairwise (fun x y => decide (x ≤ y) = true) := by
  induction l with
  | nil => simp [insertBefore]
  | cons x xs ih =>
    have h' := List.pairwise_cons.mp h
    unfold insertBefore
    split_ifs with hv
    · rw [List.pairwise_cons]
      refine ⟨?_, h⟩
      intro y hy
      simp only [decide_eq_true_eq]
      rcases List.mem_cons.mp hy with hy' | hy'
      · rw [hy']; omega
      · have := h'.1 y hy'
        simp only [decide_eq_true_eq] at this
        omega
    · rw [List.pairwise_cons]
      refine ⟨?_, ih h'.2⟩
      intro y hy
      have hy' := (insertBefore_perm v xs).mem_iff.mp hy
      simp only [decide_eq_true_eq]
      rcases List.mem_cons.mp hy' with hy'' | hy''
      · rw [hy'']; omega
      · have := h'.1 y hy''
        simp only [decide_eq_true_eq] at this
        exact this

theorem foldl_insert_perm (values acc : List Int) :
    (values.foldl (fun sorted v => insertBefore v sorted) acc).Perm (acc ++ values) := by
  induction values generalizing acc with
  | nil => simp
  | cons v vs ih =>
    rw [List.foldl_cons]
    refine (ih _).trans ?_
    exact ((insertBefore_perm v acc).append_right vs).trans List.perm_middle.symm

theorem foldl_insert_sorted (values acc : List Int)
    (h : acc.Pairwise (fun x y => decide (x ≤ y) = true)) :
    (values.foldl (fun sorted v => insertBefore v sorted) acc).Pairwise
      (fun x y => decide (x ≤ y) = true) := by
  induction values generalizing acc with
  | nil => exact h
  | cons v vs ih =>
    rw [List.foldl_cons]
    exact ih _ (insertBefore_sorted v acc h)

/-- `sorted_copy`: the insertion sort of the model gives the merge sort of the
specification. -/
theorem sorted_copy_eq (values : List Int) :
    sorted_copy values = values.mergeSort (fun x y => decide (x ≤ y)) := by
  have htrans : ∀ a b c : Int, decide (a ≤ b) = true -> decide (b ≤ c) = true ->
      decide (a ≤ c) = true := by
    intro a b c hab hbc
    simp only [decide_eq_true_eq] at hab hbc ⊢
    omega
  have htotal : ∀ a b : Int, (decide (a ≤ b) || decide (b ≤ a)) = true := by
    intro a b
    simp only [Bool.or_eq_true, decide_eq_true_eq]
    omega
  apply List.Perm.eq_of_pairwise (le := fun x y => decide (x ≤ y) = true)
  · intro a b _ _ hab hba
    simp only [decide_eq_true_eq] at hab hba
    omega
  · exact foldl_insert_sorted values [] List.Pairwise.nil
  · exact List.pairwise_mergeSort htrans htotal values
  · exact (foldl_insert_perm values []).trans
      (by simpa using (List.mergeSort_perm values (fun x y => decide (x ≤ y))).symm)

theorem at_or_zero_eq (values : List Int) (i : Nat) : at_or_zero values i = values.getD i 0 := by
  unfold at_or_zero
  rw [List.getD_eq_getElem?_getD]
  cases values[i]? <;> rfl

/-- `median`: the median of the specification is half the value the model returns. -/
theorem median_value (values : List Int) :
    Measures.median values = (median values).map medianValue := by
  have h2 : ¬((2 : Nat) = 0) := by decide
  unfold Measures.median median
  simp only [sorted_copy_eq, at_or_zero_eq, h2, ite_false]
  split_ifs with h0 h1
  · rfl
  · simp only [Option.map_some, medianValue]
    congr 1
    push_cast
    ring
  · rfl

theorem medianCode_medianValue (k : Int) : medianCode (medianValue k) = k := by
  unfold medianCode medianValue
  have h : 2 * ((k : ℚ) / 2) = (k : ℚ) := by ring
  rw [h, Int.floor_intCast]

/-- `median`: the value the model returns is twice the median of the specification. -/
theorem median_eq (values : List Int) :
    median values = (Measures.median values).map medianCode := by
  rw [median_value]
  cases median values <;> simp [medianCode_medianValue]

/-! ### The flow record of a wallet -/

theorem any_map_enc {α β : Type} (enc : α -> β) (p : α -> Bool) (q : β -> Bool) (l : List α)
    (hp : ∀ x ∈ l, p x = q (enc x)) : l.any p = (l.map enc).any q := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    have hx := hp x (by simp)
    have ih' := ih (fun y hy => hp y (List.mem_cons_of_mem _ hy))
    simp [hx, ih']

theorem has_flow_eq (a : Asset) (ts : List Transfer) (evs : List Event) (cutoff : Nat) :
    has_flow a ts evs cutoff =
      Measures.hasFlow (encAsset a) (ts.map encTransfer) (evs.map encEvent) cutoff := by
  unfold has_flow Measures.hasFlow
  rw [any_map_enc encTransfer (fun t => t.asset == a)
      (fun t => decide (t.asset = encAsset a)) ts (fun t _ => asset_beq t.asset a),
    any_map_enc encEvent (fun e => is_destroy e && decide (e.time ≤ cutoff))
      (fun e => Measures.isDestroy e && decide (e.time ≤ cutoff)) evs
      (fun e _ => by rw [is_destroy_eq]; rfl),
    show (a == Asset.Stable) = decide (encAsset a = Measures.Asset.usdt) from
      asset_beq a Asset.Stable]

/-- `flow_of`: the record of the model is the code of the record of the specification,
field by field, when the rows and the events are small. -/
theorem flow_of_eq (a : Asset) (ts : List Transfer) (listing : Nat) (evs : List Event)
    (cluster : List Addr) (cutoff : Nat) (hts : RowsSmall ts) (hevs : EventsSmall evs) :
    flow_of a ts listing evs cluster cutoff =
      flowCode (Measures.flowOf (encAsset a) (ts.map encTransfer) listing (evs.map encEvent)
        (encCluster cluster) cutoff) := by
  unfold flow_of Measures.flowOf flowCode
  simp only [Spec.Model.Flow.mk.injEq]
  refine ⟨total_in_eq a ts, total_out_eq a ts,
    balance_now_eq a ts evs cutoff hts (destroyed_up_to_small cutoff evs hevs),
    balance_at_eq a listing ts evs hts (destroyed_before_small listing evs hevs),
    out_before_eq a listing ts, out_after_listing_eq a listing ts,
    in_after_listing_eq a listing ts, ?_, ?_, ?_, ?_, intra_in_eq a cluster ts,
    intra_out_eq a cluster ts, ?_, ?_⟩
  · rw [<- freeze_time_eq]
    by_cases ha : a = Asset.Stable
    · subst ha
      cases freeze_time evs with
      | none => simp [encAsset]
      | some f =>
        simp [encAsset,
          balance_at_eq Asset.Stable f ts evs hts (destroyed_before_small f evs hevs)]
    · have hne : encAsset a ≠ Measures.Asset.usdt := by
        cases a <;> simp_all [encAsset]
      simp [ha, hne]
  · rw [destroyed_up_to_eq]
    cases a <;> simp [encAsset]
  · rw [share_eq, out_before_eq, entered_eq]
  · rw [<- freeze_time_eq]
    cases freeze_time evs with
    | none => rfl
    | some f => simp [share_eq, out_before_eq, entered_eq]
  · exact count_rows_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_in_eq])
  · exact count_rows_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_out_eq])

/-- `wallet_flow`: present in the model exactly when present in the specification, and then
the code of it. -/
theorem wallet_flow_eq (a : Asset) (ts : List Transfer) (listing : Nat) (evs : List Event)
    (cluster : List Addr) (cutoff : Nat) (hts : RowsSmall ts) (hevs : EventsSmall evs) :
    wallet_flow a ts listing evs cluster cutoff =
      (Measures.walletFlow (encAsset a) (ts.map encTransfer) listing (evs.map encEvent)
        (encCluster cluster) cutoff).map flowCode := by
  unfold wallet_flow Measures.walletFlow
  rw [has_flow_eq, flow_of_eq a ts listing evs cluster cutoff hts hevs]
  split_ifs <;> rfl

theorem excluded_count_eq (x : Exclusion) (ts : List Transfer) :
    excluded_count x ts = Measures.excludedCount (encExclusion x) (ts.map encTransfer) :=
  count_rows_map _ _ ts (fun t _ => excluded_beq x t)

/-! ### Entry measures -/

theorem sum_nat_map (ws : List WalletInput) (f : WalletInput -> Nat)
    (g : Measures.WalletInput Addr -> Nat) (h : ∀ w ∈ ws, f w = g (encWallet w)) :
    sum_nat ws f = Measures.sumNat (ws.map encWallet) g := by
  unfold sum_nat Measures.sumNat
  rw [List.map_map]
  congr 1
  apply List.map_congr_left
  intro w hw
  exact h w hw

theorem sum_int_map (ws : List WalletInput) (f : WalletInput -> Int)
    (g : Measures.WalletInput Addr -> Int) (h : ∀ w ∈ ws, f w = g (encWallet w)) :
    sum_int ws f = Measures.sumInt (ws.map encWallet) g := by
  unfold sum_int Measures.sumInt
  rw [List.map_map]
  congr 1
  apply List.map_congr_left
  intro w hw
  exact h w hw

theorem entry_total_in_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_total_in a cluster ws =
      Measures.entryTotalIn (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold entry_total_in Measures.entryTotalIn
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers
    (fun t _ => by simp only [is_counted_eq, is_in_eq, in_cluster_eq])

theorem entry_total_out_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_total_out a cluster ws =
      Measures.entryTotalOut (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold entry_total_out Measures.entryTotalOut
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers
    (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq])

theorem entry_out_before_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_out_before a cluster ws =
      Measures.entryOutBefore (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold entry_out_before Measures.entryOutBefore
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers
    (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq]; rfl)

theorem entry_out_before_freeze_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_out_before_freeze a cluster ws =
      Measures.entryOutBeforeFreeze (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold entry_out_before_freeze Measures.entryOutBeforeFreeze
  apply sum_nat_map
  intro w _
  rw [encWallet_events, <- freeze_time_eq]
  cases freeze_time w.events with
  | none => rfl
  | some f =>
    exact total_map _ _ w.transfers
      (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq]; rfl)

theorem entry_in_after_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_in_after a cluster ws =
      Measures.entryInAfter (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold entry_in_after Measures.entryInAfter
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers
    (fun t _ => by simp only [is_counted_eq, is_in_eq, in_cluster_eq]; rfl)

theorem entry_entered_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_entered a cluster ws =
      Measures.entryEntered (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold entry_entered Measures.entryEntered
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers (fun t _ => by simp only [is_entered_eq, in_cluster_eq])

/-- `entry_balance_now`: equal when every wallet is small. -/
theorem entry_balance_now_eq (a : Asset) (ws : List WalletInput) (cutoff : Nat)
    (h : ∀ w ∈ ws, WalletSmall w) :
    entry_balance_now a ws cutoff =
      Measures.entryBalanceNow (encAsset a) (ws.map encWallet) cutoff := by
  unfold entry_balance_now Measures.entryBalanceNow
  apply sum_int_map
  intro w hw
  exact balance_now_eq a w.transfers w.events cutoff (h w hw).1
    (destroyed_up_to_small cutoff w.events (h w hw).2)

theorem any_frozen_eq (ws : List WalletInput) :
    any_frozen ws = Measures.anyFrozen (ws.map encWallet) := by
  unfold any_frozen Measures.anyFrozen
  apply any_map_enc
  intro w _
  rw [encWallet_events, <- freeze_time_eq]

theorem frozen_wallets_eq (ws : List WalletInput) :
    frozen_wallets ws = Measures.frozenWallets (ws.map encWallet) := by
  unfold frozen_wallets Measures.frozenWallets
  apply length_filter_map_enc
  intro w _
  rw [encWallet_events, <- freeze_time_eq]

theorem kind_beq_row (t : Transfer) :
    (t.kind == Kind.Transfer) = decide ((encTransfer t).kind = Measures.Kind.transfer) := by
  obtain ⟨w, a, d, c, amt, time, k, x⟩ := t
  cases k <;> rfl

theorem asset_beq_row (a : Asset) (t : Transfer) :
    (t.asset == a) = decide ((encTransfer t).asset = encAsset a) :=
  asset_beq t.asset a

theorem intra_in_all_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    intra_in_all a cluster ws =
      Measures.intraInAll (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold intra_in_all Measures.intraInAll
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers
    (fun t _ => by simp only [asset_beq_row, kind_beq_row, is_in_eq, in_cluster_eq])

theorem intra_out_all_eq (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    intra_out_all a cluster ws =
      Measures.intraOutAll (encAsset a) (encCluster cluster) (ws.map encWallet) := by
  unfold intra_out_all Measures.intraOutAll
  apply sum_nat_map
  intro w _
  exact total_map _ _ w.transfers
    (fun t _ => by simp only [asset_beq_row, kind_beq_row, is_out_eq, in_cluster_eq])

/-! ### Cash-out -/

theorem label_of_eq (labels : List (Addr × Service)) (t : Transfer) :
    label_of labels t = Measures.labelOf (encLabels labels) (encTransfer t) := by
  obtain ⟨w, a, d, c, amt, time, k, x⟩ := t
  cases c <;> rfl

theorem label_beq (labels : List (Addr × Service)) (s : Service) (t : Transfer) :
    (label_of labels t == some s) =
      decide (Measures.labelOf (encLabels labels) (encTransfer t) = some s) := by
  rw [label_of_eq, Bool.eq_iff_iff]
  simp

theorem outside_out_eq (a : Asset) (cluster : List Addr) (ts : List Transfer) :
    outside_out a cluster ts =
      Measures.outsideOut (encAsset a) (encCluster cluster) (ts.map encTransfer) :=
  total_map _ _ ts (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq])

theorem cash_out_amount_eq (a : Asset) (cluster : List Addr) (labels : List (Addr × Service))
    (s : Service) (ts : List Transfer) :
    cash_out_amount a cluster labels s ts =
      Measures.cashOutAmount (encAsset a) (encCluster cluster) (encLabels labels) s
        (ts.map encTransfer) :=
  total_map _ _ ts
    (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq, label_beq])

theorem cash_out_share_eq (a : Asset) (cluster : List Addr) (labels : List (Addr × Service))
    (s : Service) (ts : List Transfer) :
    cash_out_share a cluster labels s ts =
      (Measures.cashOutShare (encAsset a) (encCluster cluster) (encLabels labels) s
        (ts.map encTransfer)).map shareCode := by
  unfold cash_out_share Measures.cashOutShare
  rw [share_eq, cash_out_amount_eq, outside_out_eq]

/-! ### The flow record of an entry

The model runs one loop over the wallets and keeps running sums. The specification filters
the wallets that have a flow and sums over them. The loop is first put in closed form, on the
model alone, then compared with the specification.
-/

theorem filter_map_enc {α β : Type} (enc : α -> β) (p : α -> Bool) (q : β -> Bool)
    (l : List α) (hp : ∀ x ∈ l, p x = q (enc x)) :
    (l.map enc).filter q = (l.filter p).map enc := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    have hx := hp x (by simp)
    have ih' := ih (fun y hy => hp y (List.mem_cons_of_mem _ hy))
    cases hpx : p x
    · have hq : q (enc x) = false := by rw [<- hx, hpx]
      simp [hpx, hq, ih']
    · have hq : q (enc x) = true := by rw [<- hx, hpx]
      simp [hpx, hq, ih']

theorem filterMap_map_enc {α β γ : Type} (enc : α -> β) (f : α -> Option γ)
    (g : β -> Option γ) (l : List α) (h : ∀ x ∈ l, f x = g (enc x)) :
    l.filterMap f = (l.map enc).filterMap g := by
  induction l with
  | nil => rfl
  | cons x l ih =>
    have hx := h x (by simp)
    have ih' := ih (fun y hy => h y (List.mem_cons_of_mem _ hy))
    cases hfx : f x
    · rw [hfx] at hx
      simp [hfx, <- hx, ih']
    · rw [hfx] at hx
      simp [hfx, <- hx, ih']

/-- What the loop does to a running optional sum: nothing for an empty list, otherwise the
running value (0 when absent) plus the sum of the list. -/
def addOpt {M : Type} [AddMonoid M] (o : Option M) (l : List M) : Option M :=
  if l.isEmpty then o else some (o.getD 0 + l.sum)

theorem addOpt_cons {M : Type} [AddMonoid M] (o : Option M) (x : M) (l : List M) :
    addOpt o (x :: l) = addOpt (some (o.getD 0 + x)) l := by
  cases l <;> simp [addOpt, add_assoc]

theorem addOpt_filterMap_cons {α M : Type} [AddMonoid M] (o : Option M) (f : α -> Option M)
    (x : α) (l : List α) :
    addOpt (addOpt o (f x).toList) (l.filterMap f) = addOpt o ((x :: l).filterMap f) := by
  cases hfx : f x
  · simp [hfx, addOpt]
  · rw [List.filterMap_cons, hfx]
    simp only [Option.toList_some]
    rw [addOpt_cons o, addOpt_cons o]
    simp [addOpt]

/-- The wallet has a flow of the asset. -/
def hasPart (a : Asset) (cutoff : Nat) (w : WalletInput) : Bool :=
  has_flow a w.transfers w.events cutoff

/-- The balance at freeze a wallet adds: for the stable asset, when it has a freeze time. -/
def frozenOf (a : Asset) (w : WalletInput) : Option Int :=
  if a = Asset.Stable then
    (freeze_time w.events).map (fun f => balance_at a f w.transfers w.events)
  else none

/-- The destroyed amount a wallet adds: for the stable asset. -/
def lostOf (a : Asset) (cutoff : Nat) (w : WalletInput) : Option Nat :=
  if a = Asset.Stable then some (destroyed_up_to cutoff w.events) else none

/-- The running state after the loop has taken the wallets `parts`, all with a flow. -/
def accAdd (a : Asset) (cluster : List Addr) (cutoff : Nat) (acc : EntryAcc)
    (parts : List WalletInput) : EntryAcc :=
  { any_part := acc.any_part || !parts.isEmpty
    balance_now_sum := acc.balance_now_sum +
      (parts.map fun w => balance_now a w.transfers w.events cutoff).sum
    balance_at_listing_sum := acc.balance_at_listing_sum +
      (parts.map fun w => balance_at a w.listing w.transfers w.events).sum
    frozen := addOpt acc.frozen (parts.filterMap (frozenOf a))
    lost := addOpt acc.lost (parts.filterMap (lostOf a cutoff))
    intra_in_sum := acc.intra_in_sum + (parts.map fun w => intra_in a cluster w.transfers).sum
    intra_out_sum :=
      acc.intra_out_sum + (parts.map fun w => intra_out a cluster w.transfers).sum }

/-- One step of the loop on a wallet that has a flow. -/
theorem entryStep_pos (a : Asset) (cluster : List Addr) (cutoff : Nat) (acc : EntryAcc)
    (w : WalletInput) (hf : hasPart a cutoff w = true) :
    entryStep a cluster cutoff acc w =
      { any_part := true
        balance_now_sum := acc.balance_now_sum + balance_now a w.transfers w.events cutoff
        balance_at_listing_sum :=
          acc.balance_at_listing_sum + balance_at a w.listing w.transfers w.events
        frozen := addOpt acc.frozen (frozenOf a w).toList
        lost := addOpt acc.lost (lostOf a cutoff w).toList
        intra_in_sum := acc.intra_in_sum + intra_in a cluster w.transfers
        intra_out_sum := acc.intra_out_sum + intra_out a cluster w.transfers } := by
  unfold hasPart at hf
  unfold entryStep
  simp only [hf, ite_true, EntryAcc.mk.injEq, true_and, and_true]
  constructor
  · unfold frozenOf
    by_cases ha : a = Asset.Stable
    · cases hfr : freeze_time w.events <;> cases hacc : acc.frozen <;> simp [ha, addOpt]
    · simp [ha, addOpt]
  · unfold lostOf
    by_cases ha : a = Asset.Stable
    · cases hacc : acc.lost <;> simp [ha, addOpt]
    · simp [ha, addOpt]

/-- One step of the loop on a wallet that has no flow. -/
theorem entryStep_neg (a : Asset) (cluster : List Addr) (cutoff : Nat) (acc : EntryAcc)
    (w : WalletInput) (hf : hasPart a cutoff w = false) :
    entryStep a cluster cutoff acc w = acc := by
  unfold hasPart at hf
  unfold entryStep
  simp [hf]

/-- The loop of `entry_flow` in closed form. -/
theorem foldl_entryStep (a : Asset) (cluster : List Addr) (cutoff : Nat)
    (ws : List WalletInput) (acc : EntryAcc) :
    ws.foldl (entryStep a cluster cutoff) acc =
      accAdd a cluster cutoff acc (ws.filter (hasPart a cutoff)) := by
  induction ws generalizing acc with
  | nil =>
    cases acc
    simp [accAdd, addOpt]
  | cons w ws ih =>
    rw [List.foldl_cons, ih]
    cases hf : hasPart a cutoff w
    · rw [entryStep_neg a cluster cutoff acc w hf]
      simp [hf]
    · rw [entryStep_pos a cluster cutoff acc w hf]
      have hfilter : List.filter (hasPart a cutoff) (w :: ws) =
          w :: List.filter (hasPart a cutoff) ws := by simp [hf]
      rw [hfilter]
      unfold accAdd
      simp only [EntryAcc.mk.injEq, List.map_cons, List.sum_cons, addOpt_filterMap_cons,
        add_assoc, and_true]
      simp

/-- `entry_flow`: present in the model exactly when present in the specification, and then
the code of it, field by field, when every wallet is small. -/
theorem entry_flow_eq (a : Asset) (ws : List WalletInput) (cluster : List Addr) (cutoff : Nat)
    (h : ∀ w ∈ ws, WalletSmall w) :
    entry_flow a ws cluster cutoff =
      (Measures.entryFlow (encAsset a) (ws.map encWallet) (encCluster cluster) cutoff).map
        entryFlowCode := by
  have hmem : ∀ w ∈ ws.filter (hasPart a cutoff), WalletSmall w :=
    fun w hw => h w (List.mem_filter.mp hw).1
  have hP : (ws.map encWallet).filter
      (fun w => Measures.hasFlow (encAsset a) w.transfers w.events cutoff) =
      (ws.filter (hasPart a cutoff)).map encWallet :=
    filter_map_enc encWallet _ _ ws (fun w _ => has_flow_eq a w.transfers w.events cutoff)
  have hfrozen : ((ws.filter (hasPart a cutoff)).map encWallet).filterMap (fun w =>
        if encAsset a = Measures.Asset.usdt then
          (Measures.freezeTime w.events).map
            (fun f => Measures.balanceAt (encAsset a) f w.transfers w.events)
        else none) = (ws.filter (hasPart a cutoff)).filterMap (frozenOf a) := by
    symm
    apply filterMap_map_enc
    intro w hw
    unfold frozenOf
    rw [encWallet_events, encWallet_transfers, <- freeze_time_eq]
    by_cases ha : a = Asset.Stable
    · subst ha
      cases freeze_time w.events with
      | none => simp [encAsset]
      | some f =>
        simp [encAsset, balance_at_eq Asset.Stable f w.transfers w.events (hmem w hw).1
          (destroyed_before_small f w.events (hmem w hw).2)]
    · have hne : encAsset a ≠ Measures.Asset.usdt := by
        cases a <;> simp_all [encAsset]
      simp [ha, hne]
  have hlost : ((ws.filter (hasPart a cutoff)).map encWallet).filterMap (fun w =>
        if encAsset a = Measures.Asset.usdt then
          some (Measures.destroyedUpTo cutoff w.events)
        else none) = (ws.filter (hasPart a cutoff)).filterMap (lostOf a cutoff) := by
    symm
    apply filterMap_map_enc
    intro w _
    unfold lostOf
    rw [encWallet_events, <- destroyed_up_to_eq]
    cases a <;> simp [encAsset]
  unfold entry_flow Measures.entryFlow
  simp only [foldl_entryStep, hP, hfrozen, hlost]
  by_cases hempty : ws.filter (hasPart a cutoff) = []
  · simp [hempty, accAdd, EntryAcc.init]
  · have h1 : (ws.filter (hasPart a cutoff)).isEmpty = false := by simpa using hempty
    simp only [accAdd, EntryAcc.init, h1, List.isEmpty_map, Bool.not_false, Bool.or_true,
      Bool.not_true, Bool.false_eq_true, ite_false, Option.map_some, entryFlowCode,
      Option.some.injEq, Spec.Model.EntryFlow.mk.injEq]
    refine ⟨entry_total_in_eq a cluster ws, entry_total_out_eq a cluster ws, ?_, ?_,
      entry_out_before_eq a cluster ws, ?_, entry_in_after_eq a cluster ws, ?_, ?_, ?_, ?_,
      ?_, ?_, ?_, ?_⟩
    · rw [zero_add]
      exact sum_int_map _ _ _ (fun w hw =>
        balance_now_eq a w.transfers w.events cutoff (hmem w hw).1
          (destroyed_up_to_small cutoff w.events (hmem w hw).2))
    · rw [zero_add]
      exact sum_int_map _ _ _ (fun w hw =>
        balance_at_eq a w.listing w.transfers w.events (hmem w hw).1
          (destroyed_before_small w.listing w.events (hmem w hw).2))
    · rw [entry_total_out_eq, entry_out_before_eq]
      have hle := Measures.entryOutBefore_le_entryTotalOut (encAsset a) (encCluster cluster)
        (ws.map encWallet)
      omega
    · simp [addOpt]
    · simp [addOpt]
    · rw [share_eq, entry_out_before_eq, entry_entered_eq]
    · rw [any_frozen_eq, share_eq, entry_out_before_freeze_eq, entry_entered_eq]
      split_ifs <;> rfl
    · rw [zero_add]
      exact sum_nat_map _ _ _ (fun w _ => intra_in_eq a cluster w.transfers)
    · rw [zero_add]
      exact sum_nat_map _ _ _ (fun w _ => intra_out_eq a cluster w.transfers)
    · apply sum_nat_map
      intro w _
      exact count_rows_map _ _ w.transfers
        (fun t _ => by simp only [is_counted_eq, is_in_eq, in_cluster_eq])
    · apply sum_nat_map
      intro w _
      exact count_rows_map _ _ w.transfers
        (fun t _ => by simp only [is_counted_eq, is_out_eq, in_cluster_eq])

/-- `entry_median_days`: the value of the model is the code of the median of the
specification, when the listing time and the event times of every wallet fit 64 bits. -/
theorem entry_median_days_eq (ws : List WalletInput) (h : ∀ w ∈ ws, WalletTimesFit w) :
    entry_median_days ws = (Measures.entryMedianDays (ws.map encWallet)).map medianCode := by
  unfold entry_median_days Measures.entryMedianDays
  rw [median_eq]
  congr 2
  apply filterMap_map_enc
  intro w hw
  exact days_listing_to_freeze_eq w.listing w.events (h w hw).1 (h w hw).2

/-! ## Part 3. The 23 theorems of `Measures.lean`, on the functions of `Spec.Model`

Each statement below is about the whole-number functions of the model. Each proof rewrites
the model functions into the functions of the specification by the bridge, then applies the
theorem of `Measures.lean` named in its comment. `propertyN` carries the hypotheses that
property N of `rust/core/REQUIREMENTS.md` states, so it can be read against the property.
Where the proof needs less, the theorem just before it states the same fact with less.
-/

/-! ### Part 1 of the requirements. The split at a time adds up -/

/-- From `Measures.outBefore_add_outFrom`. No hypothesis. -/
theorem out_before_add_out_from (a : Asset) (limit : Nat) (ts : List Transfer) :
    out_before a limit ts + out_from a limit ts = total_out a ts := by
  rw [out_before_eq, out_from_eq, total_out_eq]
  exact Measures.outBefore_add_outFrom _ _ _

/-- Property 1, in the shape of the arithmetic part of `Spec.out_split_spec`. -/
theorem property1 (a : Asset) (limit : Nat) (ts : List Transfer) (_hb : RowsWithinBound ts) :
    out_before a limit ts + out_from a limit ts = total_out a ts :=
  out_before_add_out_from a limit ts

/-- From `Measures.outAfterListing_eq_outFrom`. No hypothesis. -/
theorem out_after_listing_eq_out_from (a : Asset) (listing : Nat) (ts : List Transfer) :
    out_after_listing a listing ts = ((out_from a listing ts : Nat) : Int) := by
  rw [out_after_listing_eq, out_from_eq, Measures.outAfterListing_eq_outFrom]

/-- Property 2. -/
theorem property2 (a : Asset) (listing : Nat) (ts : List Transfer) (_hb : RowsWithinBound ts) :
    out_after_listing a listing ts = ((out_from a listing ts : Nat) : Int) :=
  out_after_listing_eq_out_from a listing ts

/-- From `Measures.balanceNow_eq_balanceAt_add`, for small rows and events. -/
theorem balance_now_split (a : Asset) (ts : List Transfer) (evs : List Event)
    (listing cutoff : Nat) (hts : RowsSmall ts) (hevs : EventsSmall evs) (h : listing ≤ cutoff) :
    balance_now a ts evs cutoff =
      balance_at a listing ts evs + net a (fun t => decide (listing ≤ t.time)) ts
        - lost_term a
            (destroyed_where (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs) := by
  rw [balance_now_eq a ts evs cutoff hts (destroyed_up_to_small cutoff evs hevs),
    balance_at_eq a listing ts evs hts (destroyed_before_small listing evs hevs),
    net_map a (fun t => decide (listing ≤ t.time)) (fun t => decide (listing ≤ t.time)) ts
      (fun _ _ => rfl) hts,
    lost_term_eq a _ (Nat.lt_of_le_of_lt (destroyed_where_le _ evs) hevs),
    destroyed_where_eq]
  exact Measures.balanceNow_eq_balanceAt_add (encAsset a) _ _ listing cutoff h

/-- Property 3. -/
theorem property3 (a : Asset) (ts : List Transfer) (evs : List Event) (listing cutoff : Nat)
    (hb : RowsEventsWithinBound ts evs) (h : listing ≤ cutoff) :
    balance_now a ts evs cutoff =
      balance_at a listing ts evs + net a (fun t => decide (listing ≤ t.time)) ts
        - lost_term a
            (destroyed_where (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs) :=
  balance_now_split a ts evs listing cutoff (small_of_rowsEventsWithinBound ts evs hb).1
    (small_of_rowsEventsWithinBound ts evs hb).2 h

/-! ### Part 2 of the requirements. The table of a wallet and the table of an entry agree -/

/-- From `Measures.totalIn_eq_intra_add_outside`. No hypothesis. -/
theorem total_in_eq_intra_add_outside (a : Asset) (cluster : List Addr) (ts : List Transfer) :
    total_in a ts = intra_in a cluster ts +
      total (fun t => is_counted a t && is_in t && !in_cluster cluster t) ts := by
  rw [total_in_eq, intra_in_eq,
    total_map (fun t => is_counted a t && is_in t && !in_cluster cluster t)
      (fun t => Measures.isCounted (encAsset a) t && Measures.isIn t &&
        !Measures.inCluster (encCluster cluster) t) ts
      (fun t _ => by simp only [is_counted_eq, is_in_eq, in_cluster_eq])]
  exact Measures.totalIn_eq_intra_add_outside _ _ _

/-- Property 4. -/
theorem property4 (a : Asset) (cluster : List Addr) (ts : List Transfer)
    (_hb : RowsWithinBound ts) :
    total_in a ts = intra_in a cluster ts +
      total (fun t => is_counted a t && is_in t && !in_cluster cluster t) ts :=
  total_in_eq_intra_add_outside a cluster ts

/-- From `Measures.totalOut_eq_intra_add_outside`. No hypothesis. -/
theorem total_out_eq_intra_add_outside (a : Asset) (cluster : List Addr) (ts : List Transfer) :
    total_out a ts = intra_out a cluster ts + outside_out a cluster ts := by
  rw [total_out_eq, intra_out_eq, outside_out_eq]
  exact Measures.totalOut_eq_intra_add_outside _ _ _

/-- Property 5. -/
theorem property5 (a : Asset) (cluster : List Addr) (ts : List Transfer)
    (_hb : RowsWithinBound ts) :
    total_out a ts = intra_out a cluster ts + outside_out a cluster ts :=
  total_out_eq_intra_add_outside a cluster ts

/-- From `Measures.entryTotalIn_add_intra`. No hypothesis. -/
theorem entry_total_in_add_intra (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_total_in a cluster ws + sum_nat ws (fun w => intra_in a cluster w.transfers) =
      sum_nat ws (fun w => total_in a w.transfers) := by
  rw [entry_total_in_eq,
    sum_nat_map ws (fun w => intra_in a cluster w.transfers)
      (fun w => Measures.intraIn (encAsset a) (encCluster cluster) w.transfers)
      (fun w _ => intra_in_eq a cluster w.transfers),
    sum_nat_map ws (fun w => total_in a w.transfers)
      (fun w => Measures.totalIn (encAsset a) w.transfers)
      (fun w _ => total_in_eq a w.transfers)]
  exact Measures.entryTotalIn_add_intra _ _ _

/-- Property 6. -/
theorem property6 (a : Asset) (cluster : List Addr) (ws : List WalletInput)
    (_hb : WithinBound ws) :
    entry_total_in a cluster ws + sum_nat ws (fun w => intra_in a cluster w.transfers) =
      sum_nat ws (fun w => total_in a w.transfers) :=
  entry_total_in_add_intra a cluster ws

/-- From `Measures.entryTotalOut_add_intra`. No hypothesis. -/
theorem entry_total_out_add_intra (a : Asset) (cluster : List Addr) (ws : List WalletInput) :
    entry_total_out a cluster ws + sum_nat ws (fun w => intra_out a cluster w.transfers) =
      sum_nat ws (fun w => total_out a w.transfers) := by
  rw [entry_total_out_eq,
    sum_nat_map ws (fun w => intra_out a cluster w.transfers)
      (fun w => Measures.intraOut (encAsset a) (encCluster cluster) w.transfers)
      (fun w _ => intra_out_eq a cluster w.transfers),
    sum_nat_map ws (fun w => total_out a w.transfers)
      (fun w => Measures.totalOut (encAsset a) w.transfers)
      (fun w _ => total_out_eq a w.transfers)]
  exact Measures.entryTotalOut_add_intra _ _ _

/-- Property 7. -/
theorem property7 (a : Asset) (cluster : List Addr) (ws : List WalletInput)
    (_hb : WithinBound ws) :
    entry_total_out a cluster ws + sum_nat ws (fun w => intra_out a cluster w.transfers) =
      sum_nat ws (fun w => total_out a w.transfers) :=
  entry_total_out_add_intra a cluster ws

/-! ### Part 3 of the requirements. A share is at most 1 -/

theorem encAsset_ne_spam (a : Asset) (ha : a = Asset.Stable ∨ a = Asset.Native) :
    encAsset a ≠ Measures.Asset.spam := by
  rcases ha with h | h <;> rw [h] <;> simp [encAsset]

theorem wellFormed_map (ts : List Transfer) (hwf : ∀ t ∈ ts, well_formed t = true) :
    ∀ t ∈ ts.map encTransfer, Measures.WellFormed t := by
  intro t' ht'
  obtain ⟨t, ht, rfl⟩ := List.mem_map.mp ht'
  exact (well_formed_iff t).mp (hwf t ht)

/-- From `Measures.totalOut_le_entered`, for small rows and a small destroyed amount. -/
theorem total_out_le_entered (a : Asset) (ts : List Transfer) (evs : List Event) (cutoff : Nat)
    (hts : RowsSmall ts) (hd : destroyed_up_to cutoff evs < 2 ^ 127)
    (ha : a = Asset.Stable ∨ a = Asset.Native)
    (hwf : ∀ t ∈ ts, well_formed t = true)
    (hbal : 0 ≤ balance_now a ts evs cutoff) :
    total_out a ts ≤ entered a ts := by
  rw [balance_now_eq a ts evs cutoff hts hd] at hbal
  rw [total_out_eq, entered_eq]
  exact Measures.totalOut_le_entered (encAsset a) (encAsset_ne_spam a ha) _
    (evs.map encEvent) cutoff (wellFormed_map ts hwf) hbal

/-- Property 8. -/
theorem property8 (a : Asset) (ts : List Transfer) (evs : List Event) (cutoff : Nat)
    (hb : RowsEventsWithinBound ts evs)
    (ha : a = Asset.Stable ∨ a = Asset.Native)
    (hwf : ∀ t ∈ ts, well_formed t = true)
    (hbal : 0 ≤ balance_now a ts evs cutoff) :
    total_out a ts ≤ entered a ts :=
  total_out_le_entered a ts evs cutoff (small_of_rowsEventsWithinBound ts evs hb).1
    (destroyed_up_to_small cutoff evs (small_of_rowsEventsWithinBound ts evs hb).2) ha hwf hbal

/-- From `Measures.outBefore_le_totalOut`. No hypothesis. -/
theorem out_before_le_total_out (a : Asset) (limit : Nat) (ts : List Transfer) :
    out_before a limit ts ≤ total_out a ts := by
  rw [out_before_eq, total_out_eq]
  exact Measures.outBefore_le_totalOut _ _ _

/-- Property 9, in the shape of the arithmetic part of `Spec.property9_spec`. -/
theorem property9 (a : Asset) (limit : Nat) (ts : List Transfer) (_hb : RowsWithinBound ts) :
    out_before a limit ts ≤ total_out a ts :=
  out_before_le_total_out a limit ts

/-- From `Measures.entryTotalOut_le_entryEntered`, for small wallets. -/
theorem entry_total_out_le_entry_entered (a : Asset) (cluster : List Addr)
    (ws : List WalletInput) (cutoff : Nat)
    (hs : ∀ w ∈ ws, WalletSmall w)
    (ha : a = Asset.Stable ∨ a = Asset.Native)
    (hwf : ∀ w ∈ ws, ∀ t ∈ w.transfers, well_formed t = true)
    (hmirror : intra_in_all a cluster ws ≤ intra_out_all a cluster ws)
    (hbal : 0 ≤ entry_balance_now a ws cutoff) :
    entry_total_out a cluster ws ≤ entry_entered a cluster ws := by
  rw [entry_balance_now_eq a ws cutoff hs] at hbal
  rw [intra_in_all_eq, intra_out_all_eq] at hmirror
  rw [entry_total_out_eq, entry_entered_eq]
  refine Measures.entryTotalOut_le_entryEntered (encAsset a) (encAsset_ne_spam a ha) _ _ cutoff
    ?_ hmirror hbal
  intro w' hw' t' ht'
  obtain ⟨w, hw, rfl⟩ := List.mem_map.mp hw'
  exact wellFormed_map w.transfers (hwf w hw) t' ht'

/-- Property 10. -/
theorem property10 (a : Asset) (cluster : List Addr) (ws : List WalletInput) (cutoff : Nat)
    (hb : WithinBound ws)
    (ha : a = Asset.Stable ∨ a = Asset.Native)
    (hwf : ∀ w ∈ ws, ∀ t ∈ w.transfers, well_formed t = true)
    (hmirror : intra_in_all a cluster ws ≤ intra_out_all a cluster ws)
    (hbal : 0 ≤ entry_balance_now a ws cutoff) :
    entry_total_out a cluster ws ≤ entry_entered a cluster ws :=
  entry_total_out_le_entry_entered a cluster ws cutoff (walletSmall_of_withinBound ws hb) ha hwf
    hmirror hbal

/-- From `Measures.entryOutBefore_le_entryTotalOut`. No hypothesis. -/
theorem entry_out_before_le_entry_total_out (a : Asset) (cluster : List Addr)
    (ws : List WalletInput) :
    entry_out_before a cluster ws ≤ entry_total_out a cluster ws := by
  rw [entry_out_before_eq, entry_total_out_eq]
  exact Measures.entryOutBefore_le_entryTotalOut _ _ _

/-- Property 11, in the shape of the arithmetic part of `Spec.property11_spec`. -/
theorem property11 (a : Asset) (cluster : List Addr) (ws : List WalletInput)
    (_hb : WithinBound ws) :
    entry_out_before a cluster ws ≤ entry_total_out a cluster ws :=
  entry_out_before_le_entry_total_out a cluster ws

/-- From `Measures.entryOutBeforeFreeze_le_entryTotalOut`. No hypothesis. -/
theorem entry_out_before_freeze_le_entry_total_out (a : Asset) (cluster : List Addr)
    (ws : List WalletInput) :
    entry_out_before_freeze a cluster ws ≤ entry_total_out a cluster ws := by
  rw [entry_out_before_freeze_eq, entry_total_out_eq]
  exact Measures.entryOutBeforeFreeze_le_entryTotalOut _ _ _

/-- Property 12, in the shape of the arithmetic part of `Spec.property12_spec`. -/
theorem property12 (a : Asset) (cluster : List Addr) (ws : List WalletInput)
    (_hb : WithinBound ws) :
    entry_out_before_freeze a cluster ws ≤ entry_total_out a cluster ws :=
  entry_out_before_freeze_le_entry_total_out a cluster ws

/-- The row of property 13, as `Spec.property13_row` defines it. -/
def property13_row (c : Nat) (d : Direction) (amount : Nat) : Transfer :=
  { wallet := ⟨0⟩, asset := Asset.Stable, direction := d, counterparty := some ⟨c⟩,
    amount := amount, time := 0, kind := Kind.Transfer, excluded := none }

/-- The cluster of property 13: `[Addr(7)]`. -/
def property13_cluster : List Addr := [⟨7⟩]

/-- The wallets of property 13, as `Spec.property13_wallets` defines them. -/
def property13_wallets : List WalletInput :=
  [{ transfers := [property13_row 5 Direction.Incoming 1,
                   property13_row 7 Direction.Incoming 100,
                   property13_row 6 Direction.Outgoing 101],
     listing := 0, events := [] }]

/-- The cutoff of property 13: 0. -/
def property13_cutoff : Nat := 0

/-- The input of property 13 is the input of `Measures.entry_bound_needs_cluster_condition`
(addresses 0, 5, 6 and 7, amounts 1, 100 and 101), read through the encoding. The
specification's theorem only says that an input exists, so its input cannot be taken out of
it; the figures are computed here on the model, and the bridge gives the same figures on the
specification. -/
theorem property13_figures :
    WithinBound property13_wallets ∧
    (∀ w ∈ property13_wallets, ∀ t ∈ w.transfers, well_formed t = true) ∧
    entry_balance_now Asset.Stable property13_wallets property13_cutoff = 0 ∧
    entry_entered Asset.Stable property13_cluster property13_wallets = 1 ∧
    entry_total_out Asset.Stable property13_cluster property13_wallets = 101 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · unfold WithinBound
    decide
  · decide
  · decide
  · decide
  · decide

/-- The same three figures on the specification, for the encoded input: the bridge applied
to the input of property 13. -/
theorem property13_figures_measures :
    Measures.entryBalanceNow Measures.Asset.usdt (property13_wallets.map encWallet)
        property13_cutoff = 0 ∧
    Measures.entryEntered Measures.Asset.usdt (encCluster property13_cluster)
        (property13_wallets.map encWallet) = 1 ∧
    Measures.entryTotalOut Measures.Asset.usdt (encCluster property13_cluster)
        (property13_wallets.map encWallet) = 101 := by
  obtain ⟨hb, _, h1, h2, h3⟩ := property13_figures
  rw [entry_balance_now_eq Asset.Stable property13_wallets property13_cutoff
    (walletSmall_of_withinBound _ hb)] at h1
  rw [entry_entered_eq] at h2
  rw [entry_total_out_eq] at h3
  exact ⟨h1, h2, h3⟩

/-- Property 13, in the shape of the arithmetic part of `Spec.property13_spec`: an input
exists, made of values that fit their Rust types, and the input of the requirements is one,
with the figures 0, 1 and 101. -/
theorem property13 :
    (∃ (cluster : List Addr) (ws : List WalletInput) (cutoff : Nat),
      (∀ c ∈ cluster, c.val < 2 ^ 32) ∧
      (∀ w ∈ ws, ∀ t ∈ w.transfers, t.InRange) ∧
      (∀ w ∈ ws, w.listing < 2 ^ 64 ∧ ∀ e ∈ w.events, e.InRange) ∧
      cutoff < 2 ^ 64 ∧
      WithinBound ws ∧
      (∀ w ∈ ws, ∀ t ∈ w.transfers, well_formed t = true) ∧
      0 ≤ entry_balance_now Asset.Stable ws cutoff ∧
      entry_entered Asset.Stable cluster ws < entry_total_out Asset.Stable cluster ws) ∧
    (WithinBound property13_wallets ∧
      (∀ w ∈ property13_wallets, ∀ t ∈ w.transfers, well_formed t = true) ∧
      entry_balance_now Asset.Stable property13_wallets property13_cutoff = 0 ∧
      entry_entered Asset.Stable property13_cluster property13_wallets = 1 ∧
      entry_total_out Asset.Stable property13_cluster property13_wallets = 101) := by
  have hfig := property13_figures
  refine ⟨⟨property13_cluster, property13_wallets, property13_cutoff, ?_, ?_, ?_, ?_,
    hfig.1, hfig.2.1, ?_, ?_⟩, hfig⟩
  · decide
  · intro w hw t ht
    simp only [property13_wallets, List.mem_singleton] at hw
    subst hw
    simp only [List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with h | h | h <;> subst h <;>
      simp [Transfer.InRange, property13_row]
  · intro w hw
    simp only [property13_wallets, List.mem_singleton] at hw
    subst hw
    simp
  · decide
  · rw [hfig.2.2.1]
  · rw [hfig.2.2.2.1, hfig.2.2.2.2]
    decide

/-- From `Measures.share_bounds`. The whole needs no upper limit here. -/
theorem share_within (part whole : Nat) (hw : 0 < whole) (h : part ≤ whole) :
    ∃ n : Nat, share part whole = some n ∧ n ≤ 10000 ∧
      2 * ((n : Int) * whole - 10000 * part).natAbs ≤ whole := by
  obtain ⟨q, hq, _, hq1, habs⟩ := Measures.share_bounds part whole hw h
  have hne : whole ≠ 0 := Nat.pos_iff_ne_zero.mp hw
  have hsome : share part whole = some (round_half_even (part * SHARE_UNIT) whole) := by
    unfold share
    simp [hne]
  refine ⟨_, hsome, ?_⟩
  rw [share_value, hsome] at hq
  simp only [Option.map_some, Option.some.injEq] at hq
  generalize round_half_even (part * SHARE_UNIT) whole = n at hq ⊢
  subst hq
  unfold shareValue at hq1 habs
  have hwq : (0 : ℚ) < (whole : ℚ) := by exact_mod_cast hw
  constructor
  · have h1 : (n : ℚ) ≤ 10000 := by linarith
    exact_mod_cast h1
  · rw [abs_le] at habs
    obtain ⟨hlo, hhi⟩ := habs
    have e : (n : ℚ) / 10000 - (part : ℚ) / (whole : ℚ) =
        ((n : ℚ) * (whole : ℚ) - 10000 * (part : ℚ)) / (10000 * (whole : ℚ)) := by
      field_simp
    rw [e] at hlo hhi
    rw [div_le_iff₀ (by positivity)] at hhi
    rw [le_div_iff₀ (by positivity)] at hlo
    have h1 : 2 * ((n : ℚ) * (whole : ℚ) - 10000 * (part : ℚ)) ≤ (whole : ℚ) := by linarith
    have h2 : -(whole : ℚ) ≤ 2 * ((n : ℚ) * (whole : ℚ) - 10000 * (part : ℚ)) := by linarith
    have h1' : 2 * ((n : Int) * (whole : Int) - 10000 * (part : Int)) ≤ (whole : Int) := by
      exact_mod_cast h1
    have h2' : -(whole : Int) ≤ 2 * ((n : Int) * (whole : Int) - 10000 * (part : Int)) := by
      exact_mod_cast h2
    omega

/-- Property 14, in the shape of the arithmetic part of `Spec.property14_spec`. -/
theorem property14 (part whole : Nat) (hw : 0 < whole) (h : part ≤ whole)
    (_hlt : whole < 2 ^ 112) :
    ∃ n : Nat, share part whole = some n ∧ n ≤ 10000 ∧
      2 * ((n : Int) * whole - 10000 * part).natAbs ≤ whole :=
  share_within part whole hw h

/-! ### Part 4 of the requirements. The order of the input never matters -/

theorem eventsSmall_perm {evs evs2 : List Event} (he : evs.Perm evs2) (h : EventsSmall evs) :
    EventsSmall evs2 := by
  unfold EventsSmall eventsAmount at h ⊢
  rw [<- (he.map _).sum_eq]
  exact h

/-- From `Measures.walletFlow_perm`, for small rows and events. -/
theorem wallet_flow_perm (a : Asset) (listing : Nat) (cluster : List Addr) (cutoff : Nat)
    {ts ts2 : List Transfer} {evs evs2 : List Event} (hts : RowsSmall ts)
    (hevs : EventsSmall evs) (h : ts.Perm ts2) (he : evs.Perm evs2) :
    wallet_flow a ts listing evs cluster cutoff =
      wallet_flow a ts2 listing evs2 cluster cutoff := by
  have hts2 : RowsSmall ts2 := fun t ht => hts t (h.mem_iff.mpr ht)
  have hevs2 : EventsSmall evs2 := eventsSmall_perm he hevs
  rw [wallet_flow_eq a ts listing evs cluster cutoff hts hevs,
    wallet_flow_eq a ts2 listing evs2 cluster cutoff hts2 hevs2,
    Measures.walletFlow_perm (encAsset a) listing (encCluster cluster) cutoff
      (h.map encTransfer) (he.map encEvent)]

/-- Property 15. -/
theorem property15 (a : Asset) (listing : Nat) (cluster : List Addr) (cutoff : Nat)
    (ts ts2 : List Transfer) (evs evs2 : List Event) (hb : RowsEventsWithinBound ts evs)
    (h : ts.Perm ts2) (he : evs.Perm evs2) :
    wallet_flow a ts listing evs cluster cutoff =
      wallet_flow a ts2 listing evs2 cluster cutoff :=
  wallet_flow_perm a listing cluster cutoff (small_of_rowsEventsWithinBound ts evs hb).1
    (small_of_rowsEventsWithinBound ts evs hb).2 h he

/-- From `Measures.entryFlow_perm`, for small wallets. -/
theorem entry_flow_perm (a : Asset) (cluster : List Addr) (cutoff : Nat)
    {ws ws2 : List WalletInput} (hs : ∀ w ∈ ws, WalletSmall w) (h : ws.Perm ws2) :
    entry_flow a ws cluster cutoff = entry_flow a ws2 cluster cutoff := by
  have hs2 : ∀ w ∈ ws2, WalletSmall w := fun w hw => hs w (h.mem_iff.mpr hw)
  rw [entry_flow_eq a ws cluster cutoff hs, entry_flow_eq a ws2 cluster cutoff hs2,
    Measures.entryFlow_perm (encAsset a) (encCluster cluster) cutoff (h.map encWallet)]

/-- Property 16. -/
theorem property16 (a : Asset) (cluster : List Addr) (cutoff : Nat) (ws ws2 : List WalletInput)
    (hb : WithinBound ws) (h : ws.Perm ws2) :
    entry_flow a ws cluster cutoff = entry_flow a ws2 cluster cutoff :=
  entry_flow_perm a cluster cutoff (walletSmall_of_withinBound ws hb) h

/-- Property 17. From `Measures.excludedCount_perm`. No hypothesis but the reordering. -/
theorem property17 (x : Exclusion) (ts ts2 : List Transfer) (h : ts.Perm ts2) :
    excluded_count x ts = excluded_count x ts2 := by
  rw [excluded_count_eq, excluded_count_eq,
    Measures.excludedCount_perm (encExclusion x) (h.map encTransfer)]

/-! ### Part 5 of the requirements. Cash-out never passes the outflow outside the cluster -/

/-- From `Measures.cashOut_sum_le_outsideOut`. No bound is needed. -/
theorem cash_out_sum_le_outside_out (a : Asset) (cluster : List Addr)
    (labels : List (Addr × Service)) (ts : List Transfer) (services : List Service)
    (hnodup : services.Nodup) :
    (services.map (fun s => cash_out_amount a cluster labels s ts)).sum ≤
      outside_out a cluster ts := by
  have h := Measures.cashOut_sum_le_outsideOut (encAsset a) (encCluster cluster)
    (encLabels labels) (ts.map encTransfer) services hnodup
  have e : (fun s => cash_out_amount a cluster labels s ts) =
      (fun s => Measures.cashOutAmount (encAsset a) (encCluster cluster) (encLabels labels) s
        (ts.map encTransfer)) := by
    funext s
    exact cash_out_amount_eq a cluster labels s ts
  rw [outside_out_eq, e]
  exact h

/-- Property 18. -/
theorem property18 (a : Asset) (cluster : List Addr) (labels : List (Addr × Service))
    (ts : List Transfer) (services : List Service) (_hb : RowsWithinBound ts)
    (hnodup : services.Nodup) :
    (services.map (fun s => cash_out_amount a cluster labels s ts)).sum ≤
      outside_out a cluster ts :=
  cash_out_sum_le_outside_out a cluster labels ts services hnodup

/-! ### Part 6 of the requirements. Days and the median -/

/-- Property 19. From `Measures.daysBetween_neg_iff`. Both times fit 64 bits, as a `u64`
does. -/
theorem property19 (listing freeze : Nat) (hl : listing < 2 ^ 64) (hf : freeze < 2 ^ 64) :
    days_between listing freeze < 0 <-> freeze < listing := by
  rw [days_between_eq listing freeze hl hf]
  exact Measures.daysBetween_neg_iff listing freeze

/-- Without the 64 bits, property 19 is false on the model: the freeze is before the
listing and the model's day count is 0, not negative. -/
theorem property19_needs_64_bits :
    ¬(days_between ((2 ^ 63 + 1) * 86400000) 0 < 0 <-> 0 < (2 ^ 63 + 1) * 86400000) := by
  rw [days_between_differs_outside_64_bits.1]
  decide

/-- Property 20. From `Measures.daysBetween_floor`. Both times fit 64 bits. -/
theorem property20 (listing freeze : Nat) (hl : listing < 2 ^ 64) (hf : freeze < 2 ^ 64) :
    days_between listing freeze * (DAY_MS : Int) ≤ (freeze : Int) - (listing : Int) ∧
      (freeze : Int) - (listing : Int) < (days_between listing freeze + 1) * (DAY_MS : Int) := by
  rw [days_between_eq listing freeze hl hf, DAY_MS_eq]
  exact Measures.daysBetween_floor listing freeze

/-- Property 21. From `Measures.median_perm`. -/
theorem property21 (values values2 : List Int) (h : values.Perm values2) :
    median values = median values2 := by
  rw [median_eq, median_eq, Measures.median_perm h]

/-- From `Measures.median_two_mul_int`: the value the model returns is twice the median of
the specification, so that median is whole or ends in one half. -/
theorem median_twice (values : List Int) (m : Int) (h : median values = some m) :
    ∃ q : ℚ, Measures.median values = some q ∧ 2 * q = (m : ℚ) := by
  refine ⟨medianValue m, ?_, ?_⟩
  · rw [median_value, h]
    rfl
  · unfold medianValue
    ring

/-- Property 22, as the requirements state it: the median is absent exactly for an empty
list; otherwise, with `s` the values sorted from smallest to largest and `n` their count,
it is twice `s[n / 2]` when `n` is odd and `s[n / 2 - 1] + s[n / 2]` when `n` is even. -/
theorem property22 (values : List Int) :
    (median values = none <-> values = []) ∧
      ∃ s : List Int, s.Perm values ∧ s.Pairwise (fun x y => x ≤ y) ∧
        ∀ m, median values = some m ->
          (values.length % 2 = 1 -> m = 2 * s.getD (values.length / 2) 0) ∧
          (values.length % 2 = 0 ->
            m = s.getD (values.length / 2 - 1) 0 + s.getD (values.length / 2) 0) := by
  have htrans : ∀ a b c : Int, decide (a ≤ b) = true -> decide (b ≤ c) = true ->
      decide (a ≤ c) = true := by
    intro a b c hab hbc
    simp only [decide_eq_true_eq] at hab hbc ⊢
    omega
  have htotal : ∀ a b : Int, (decide (a ≤ b) || decide (b ≤ a)) = true := by
    intro a b
    simp only [Bool.or_eq_true, decide_eq_true_eq]
    omega
  have h2 : ¬((2 : Nat) = 0) := by decide
  have hlen : (values.mergeSort (fun x y => decide (x ≤ y))).length = values.length :=
    List.length_mergeSort values
  have hdef : median values =
      if values.length = 0 then none
      else if values.length % 2 = 1 then
        some ((values.mergeSort (fun x y => decide (x ≤ y))).getD (values.length / 2) 0 * 2)
      else some ((values.mergeSort (fun x y => decide (x ≤ y))).getD (values.length / 2 - 1) 0
        + (values.mergeSort (fun x y => decide (x ≤ y))).getD (values.length / 2) 0) := by
    unfold median
    simp only [sorted_copy_eq, at_or_zero_eq, h2, ite_false, hlen]
  constructor
  · rw [hdef]
    constructor
    · intro h
      split_ifs at h with h0
      exact List.length_eq_zero_iff.mp h0
    · intro h
      simp [h]
  · refine ⟨values.mergeSort (fun x y => decide (x ≤ y)), List.mergeSort_perm values _,
      (List.pairwise_mergeSort htrans htotal values).imp (by simp), ?_⟩
    intro m hm
    rw [hdef] at hm
    split_ifs at hm with h0 h1
    · have hm' := Option.some.inj hm
      constructor
      · intro _
        omega
      · intro h
        omega
    · have hm' := Option.some.inj hm
      constructor
      · intro h
        omega
      · intro _
        omega

/-- Property 23. From `Measures.median_between`. -/
theorem property23 (values : List Int) (m : Int) (h : median values = some m) :
    ∃ x ∈ values, ∃ y ∈ values, 2 * x ≤ m ∧ m ≤ 2 * y := by
  have hq : Measures.median values = some (medianValue m) := by
    rw [median_value, h]
    rfl
  obtain ⟨x, hx, y, hy, hxm, hmy⟩ := Measures.median_between values _ hq
  unfold medianValue at hxm hmy
  refine ⟨x, hx, y, hy, ?_, ?_⟩
  · have h1 : (2 : ℚ) * (x : ℚ) ≤ (m : ℚ) := by linarith
    exact_mod_cast h1
  · have h1 : (m : ℚ) ≤ (2 : ℚ) * (y : ℚ) := by linarith
    exact_mod_cast h1

end Bridge
