module

public import Spec.Rust
public import Spec.Model
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Representation of `measures_core` values

How the Rust values of `measures_core` are passed and stored. Values passed
or returned by value (`Asset`, `Exclusion`, `Service`, integers, `Option`s,
`Flow`, `EntryFlow`) are described as values (`tupleVal` with the fields in
declaration order, `variantVal` with the Rust discriminant). Values behind a
reference (`&[Transfer]`, `&[Event]`, `&[WalletInput]`, `&[Addr]`,
`&[(Addr, Service)]`, `&Transfer`, `&Event`) are described by the stored bytes
the reference points to: each field's byte range decodes to the field's value,
at the x86-64 layout of the crate recorded below. Padding bytes, and the
payload bytes of an `Option` that is `None`, are unconstrained. A slice of
`i64` is described as a typed array of `i64`.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/-! ## Layout facts (x86-64)

`Transfer`: size 48, alignment 16. `amount: u128` at 0; `counterparty:
Option<Addr>` at 16 (a `u32` tag at 16, 0 for `None` and 1 for `Some`, and
the `u32` address at 20); `time: u64` at 24; `wallet: Addr` (`u32`) at 32;
`direction` at 36, `asset` at 37, `excluded: Option<Exclusion>` at 38 and
`kind` at 39, one byte each; bytes 40 to 47 are padding.

`Event`: size 48, alignment 16. `amount: Option<u128>` at 0 (a 16-byte tag
at 0, 0 for `None` and 1 for `Some`, and the `u128` amount at 16); `time:
u64` at 32; `name` at 40, one byte; bytes 41 to 47 are padding.

`WalletInput`: size 40, alignment 8. `transfers: &[Transfer]` at 0 (16
bytes), `events: &[Event]` at 16 (16 bytes), `listing: u64` at 32.

`Addr` and `Service`: size 4, alignment 4, a `u32`. `(Addr, Service)`: size
8, alignment 4, the address at 0 and the service at 4.

Fieldless enums are one byte holding the discriminant: `Asset` (`Stable` 0,
`Native` 1, `Spam` 2), `Direction` (`Incoming` 0, `Outgoing` 1), `Kind`
(`Transfer` 0, `Fee` 1, `Stake` 2, `Unstake` 3, `Reward` 4), `Exclusion`
(`Spam` 0, `ZeroValue` 1, `Lookalike` 2), `EventName` (`Added` 0, `Removed`
1, `Destroyed` 2). `Option<Exclusion>` is one byte: the discriminant of the
exclusion for `Some`, and 255 for `None`.
-/

/-- Size in bytes of a `Transfer`. -/
def TRANSFER_SIZE : Nat := 48
/-- Alignment in bytes of a `Transfer`. -/
def TRANSFER_ALIGN : Nat := 16
/-- Size in bytes of an `Event`. -/
def EVENT_SIZE : Nat := 48
/-- Alignment in bytes of an `Event`. -/
def EVENT_ALIGN : Nat := 16
/-- Size in bytes of a `WalletInput`. -/
def WALLET_SIZE : Nat := 40
/-- Alignment in bytes of a `WalletInput`. -/
def WALLET_ALIGN : Nat := 8
/-- Size in bytes of an `Addr`. -/
def ADDR_SIZE : Nat := 4
/-- Alignment in bytes of an `Addr`. -/
def ADDR_ALIGN : Nat := 4
/-- Size in bytes of an `(Addr, Service)` pair. -/
def PAIR_SIZE : Nat := 8
/-- Alignment in bytes of an `(Addr, Service)` pair. -/
def PAIR_ALIGN : Nat := 4

/-- The `len` bytes of `bs` starting at offset `off`. -/
def seg {α : Type} (bs : List α) (off len : Nat) : List α := (bs.drop off).take len

/-! ## Discriminants -/

/-- Rust discriminant of an `Asset`. -/
def Model.Asset.tag : Asset → Int
  | .Stable => 0
  | .Native => 1
  | .Spam => 2

/-- Rust discriminant of a `Direction`. -/
def Model.Direction.tag : Direction → Int
  | .Incoming => 0
  | .Outgoing => 1

/-- Rust discriminant of a `Kind`. -/
def Model.Kind.tag : Kind → Int
  | .Transfer => 0
  | .Fee => 1
  | .Stake => 2
  | .Unstake => 3
  | .Reward => 4

/-- Rust discriminant of an `Exclusion`. -/
def Model.Exclusion.tag : Exclusion → Int
  | .Spam => 0
  | .ZeroValue => 1
  | .Lookalike => 2

/-- Rust discriminant of an `EventName`. -/
def Model.EventName.tag : EventName → Int
  | .Added => 0
  | .Removed => 1
  | .Destroyed => 2

/-- The byte stored for an `Option<Exclusion>`: the exclusion's
discriminant, or 255 for `None`. -/
def optExclusionByte : Option Exclusion → Int
  | none => 255
  | some x => x.tag

section Values
variable {PROP : Type} [BI PROP] (S : Vocab PROP)

/-! ## Values passed or returned by value -/

/-- An `Asset` value. -/
def assetVal (a : Asset) : S.Value := S.variantVal a.tag S.unitVal

/-- An `Exclusion` value. -/
def exclusionVal (x : Exclusion) : S.Value := S.variantVal x.tag S.unitVal

/-- An `Addr` value: a struct with one `u32` field. -/
def addrVal (c : Addr) : S.Value := S.tupleVal [S.intVal c.val]

/-- A `Service` value: a struct with one `u32` field. -/
def serviceVal (s : Service) : S.Value := S.tupleVal [S.intVal s.val]

/-- An `Option<T>` value: `None` (discriminant 0) or `Some(x)`
(discriminant 1, with the one field `x`). -/
def optionVal {α : Type} (f : α → S.Value) : Option α → S.Value
  | none => S.variantVal 0 S.unitVal
  | some x => S.variantVal 1 (S.tupleVal [f x])

/-- An integer value (`u64`, `u128`, `i64`, `i128`, ...). -/
def natVal (n : Nat) : S.Value := S.intVal (n : Int)

/-- A `Flow` value, its fields in declaration order. -/
def flowVal (fl : Flow) : S.Value :=
  S.tupleVal [S.intVal fl.total_in, S.intVal fl.total_out, S.intVal fl.balance_now,
    S.intVal fl.balance_at_listing, S.intVal fl.out_before_listing,
    S.intVal fl.out_after_listing, S.intVal fl.in_after_listing,
    optionVal S S.intVal fl.balance_at_freeze,
    optionVal S (fun n : Nat => S.intVal n) fl.destroyed,
    optionVal S (fun n : Nat => S.intVal n) fl.share_out_before_listing,
    optionVal S (fun n : Nat => S.intVal n) fl.share_out_before_freeze,
    S.intVal fl.intra_cluster_in, S.intVal fl.intra_cluster_out,
    S.intVal fl.transfers_in, S.intVal fl.transfers_out]

/-- An `EntryFlow` value, its fields in declaration order. -/
def entryFlowVal (fl : EntryFlow) : S.Value :=
  S.tupleVal [S.intVal fl.total_in, S.intVal fl.total_out, S.intVal fl.balance_now,
    S.intVal fl.balance_at_listing, S.intVal fl.out_before_listing,
    S.intVal fl.out_after_listing, S.intVal fl.in_after_listing,
    optionVal S S.intVal fl.balance_at_freeze,
    optionVal S (fun n : Nat => S.intVal n) fl.destroyed,
    optionVal S (fun n : Nat => S.intVal n) fl.share_out_before_listing,
    optionVal S (fun n : Nat => S.intVal n) fl.share_out_before_freeze,
    S.intVal fl.intra_cluster_in, S.intVal fl.intra_cluster_out,
    S.intVal fl.transfers_in, S.intVal fl.transfers_out]

/-! ## Reference types used inside `WalletInput` -/

/-- The type `&[Transfer]`, read from the signature of `total_out`. -/
def transfersRefTy : S.Ty := S.argTy Mir.Fn.«measures_core::total_out» 1

/-- The type `&[Event]`, read from the signature of `freeze_time`. -/
def eventsRefTy : S.Ty := S.argTy Mir.Fn.«measures_core::freeze_time» 0

/-! ## Stored bytes of one element -/

/-- The bytes `bs` (one byte decoded at `u8`) hold the integer `k`. -/
def byteIs (bs : List S.Byte) (k : Int) : Prop := S.decodesRaw (S.intTy false 1) bs (S.intVal k)

/-- The 8 bytes `bs` store an `Option<Addr>` equal to `c`: a `u32` tag (0 for
`None`, 1 for `Some`) and, for `Some`, the `u32` address after it. -/
def optAddrBytes (bs : List S.Byte) : Option Addr → Prop
  | none => S.decodesRaw (S.intTy false 4) (seg bs 0 4) (S.intVal 0)
  | some c => S.decodesRaw (S.intTy false 4) (seg bs 0 4) (S.intVal 1) ∧
      S.decodesRaw (S.intTy false 4) (seg bs 4 4) (S.intVal c.val)

/-- The 32 bytes `bs` store an `Option<u128>` equal to `m`: a 16-byte tag
(0 for `None`, 1 for `Some`) and, for `Some`, the `u128` after it. -/
def optU128Bytes (bs : List S.Byte) : Option Nat → Prop
  | none => S.decodesRaw (S.intTy false 16) (seg bs 0 16) (S.intVal 0)
  | some m => S.decodesRaw (S.intTy false 16) (seg bs 0 16) (S.intVal 1) ∧
      S.decodesRaw (S.intTy false 16) (seg bs 16 16) (S.intVal m)

/-- The 48 bytes `bs` store the `Transfer` `t`, field by field. -/
def transferBytes (bs : List S.Byte) (t : Transfer) : Prop :=
  bs.length = TRANSFER_SIZE ∧
  S.decodesRaw (S.intTy false 16) (seg bs 0 16) (S.intVal t.amount) ∧
  optAddrBytes S (seg bs 16 8) t.counterparty ∧
  S.decodesRaw (S.intTy false 8) (seg bs 24 8) (S.intVal t.time) ∧
  S.decodesRaw (S.intTy false 4) (seg bs 32 4) (S.intVal t.wallet.val) ∧
  byteIs S (seg bs 36 1) t.direction.tag ∧
  byteIs S (seg bs 37 1) t.asset.tag ∧
  byteIs S (seg bs 38 1) (optExclusionByte t.excluded) ∧
  byteIs S (seg bs 39 1) t.kind.tag

/-- The 48 bytes `bs` store the `Event` `e`, field by field. -/
def eventBytes (bs : List S.Byte) (e : Event) : Prop :=
  bs.length = EVENT_SIZE ∧
  optU128Bytes S (seg bs 0 32) e.amount ∧
  S.decodesRaw (S.intTy false 8) (seg bs 32 8) (S.intVal e.time) ∧
  byteIs S (seg bs 40 1) e.name.tag

/-- The 4 bytes `bs` store the `Addr` `c`. -/
def addrBytes (bs : List S.Byte) (c : Addr) : Prop :=
  bs.length = ADDR_SIZE ∧ S.decodesRaw (S.intTy false 4) bs (S.intVal c.val)

/-- The 8 bytes `bs` store the pair `(c, s)` of an address and a service. -/
def pairBytes (bs : List S.Byte) (pr : Addr × Service) : Prop :=
  bs.length = PAIR_SIZE ∧
  S.decodesRaw (S.intTy false 4) (seg bs 0 4) (S.intVal pr.1.val) ∧
  S.decodesRaw (S.intTy false 4) (seg bs 4 4) (S.intVal pr.2.val)

/-! ## Stored bytes of a slice -/

/-- `bs` is the concatenation of the stored bytes of the elements `xs`,
`size` bytes each, each related by `elem`. -/
def elemsBytes {α : Type} (size : Nat) (elem : List S.Byte → α → Prop) :
    List S.Byte → List α → Prop
  | bs, [] => bs = []
  | bs, x :: xs => elem (bs.take size) x ∧ size ≤ bs.length ∧
      elemsBytes size elem (bs.drop size) xs

/-- `bs` stores the rows `ts` in order. -/
def transfersBytes (bs : List S.Byte) (ts : List Transfer) : Prop :=
  elemsBytes S TRANSFER_SIZE (transferBytes S) bs ts

/-- `bs` stores the events `evs` in order. -/
def eventsBytes (bs : List S.Byte) (evs : List Event) : Prop :=
  elemsBytes S EVENT_SIZE (eventBytes S) bs evs

/-- `bs` stores the addresses `cluster` in order. -/
def addrsBytes (bs : List S.Byte) (cluster : List Addr) : Prop :=
  elemsBytes S ADDR_SIZE (addrBytes S) bs cluster

/-- `bs` stores the pairs `labels` in order. -/
def pairsBytes (bs : List S.Byte) (labels : List (Addr × Service)) : Prop :=
  elemsBytes S PAIR_SIZE (pairBytes S) bs labels

/-! ## Wallets -/

/-- Where the two slices of one `WalletInput` are: the pointer, the share
held and the stored bytes of its rows, and the same for its events. -/
structure WalletLoc where
  tp : S.Ptr
  tq : Qp
  tbs : List S.Byte
  ep : S.Ptr
  eq : Qp
  ebs : List S.Byte

/-- The 40 bytes `bs` store a `WalletInput` whose two slice references point
at `loc.tp` and `loc.ep`, with the lengths of `w`'s rows and events, and
whose listing time is `w.listing`; the bytes at those places store the rows
and the events of `w`. -/
def walletBytes (bs : List S.Byte) (loc : WalletLoc S) (w : WalletInput) : Prop :=
  bs.length = WALLET_SIZE ∧
  S.decodesRaw (transfersRefTy S) (seg bs 0 16) (S.slicePtrVal loc.tp w.transfers.length) ∧
  S.decodesRaw (eventsRefTy S) (seg bs 16 16) (S.slicePtrVal loc.ep w.events.length) ∧
  S.decodesRaw (S.intTy false 8) (seg bs 32 8) (S.intVal w.listing) ∧
  transfersBytes S loc.tbs w.transfers ∧
  eventsBytes S loc.ebs w.events

/-- `bs` stores the wallets `ws` in order, their slices at `locs`. -/
def walletsBytes : List S.Byte → List (WalletLoc S) → List WalletInput → Prop
  | bs, [], [] => bs = []
  | bs, loc :: locs, w :: ws => walletBytes S (bs.take WALLET_SIZE) loc w ∧
      WALLET_SIZE ≤ bs.length ∧ walletsBytes (bs.drop WALLET_SIZE) locs ws
  | _, _, _ => False

/-- The shares of the rows and the events of every wallet, each slice at the
share recorded in its location. -/
def walletSlicesOwn : List (WalletLoc S) → PROP
  | [] => iprop(emp)
  | loc :: locs => iprop(
    -- a share of the stored rows of this wallet,
    S.pointsToBytes loc.tp TRANSFER_ALIGN loc.tq loc.tbs ∗
    -- a share of the stored events of this wallet,
    S.pointsToBytes loc.ep EVENT_ALIGN loc.eq loc.ebs ∗
    -- and the same for the remaining wallets.
    walletSlicesOwn locs)

/-! ## Ownership of borrowed inputs -/

/-- A share `q` of the stored bytes `bs` of a `&[Transfer]` at `p`. -/
def transfersOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) : PROP :=
  S.pointsToBytes p TRANSFER_ALIGN q bs

/-- A share `q` of the stored bytes `bs` of a `&[Event]` at `p`. -/
def eventsOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) : PROP :=
  S.pointsToBytes p EVENT_ALIGN q bs

/-- A share `q` of the stored bytes `bs` of a `&[Addr]` at `p`. -/
def addrsOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) : PROP :=
  S.pointsToBytes p ADDR_ALIGN q bs

/-- A share `q` of the stored bytes `bs` of a `&[(Addr, Service)]` at `p`. -/
def pairsOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) : PROP :=
  S.pointsToBytes p PAIR_ALIGN q bs

/-- A share `q` of the stored bytes `bs` of a `&[WalletInput]` at `p`,
together with the shares of every wallet's rows and events at `locs`. -/
def walletsOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) (locs : List (WalletLoc S)) :
    PROP :=
  iprop(
    -- a share of the stored wallets,
    S.pointsToBytes p WALLET_ALIGN q bs ∗
    -- and the shares of their rows and events.
    walletSlicesOwn S locs)

/-- A share `q` of the stored bytes `bs` of a `&Transfer` at `p`. -/
def transferOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) : PROP :=
  S.pointsToBytes p TRANSFER_ALIGN q bs

/-- A share `q` of the stored bytes `bs` of a `&Event` at `p`. -/
def eventOwn (p : S.Ptr) (q : Qp) (bs : List S.Byte) : PROP :=
  S.pointsToBytes p EVENT_ALIGN q bs

/-- Every value of `values` fits an `i64`. -/
def AllI64 (values : List Int) : Prop := ∀ x ∈ values, -2 ^ 63 ≤ x ∧ x < 2 ^ 63

/-- A share `q` of a `&[i64]` at `p` holding `values`, as a typed array of
`i64`. -/
def i64sOwn (p : S.Ptr) (q : Qp) (values : List Int) : PROP :=
  S.pointsToF p q (S.arrayTy (S.intTy true 8) values.length)
    (S.tupleVal (values.map S.intVal))

/-! ## Results -/

/-- The returned value `v` is a valid value of the return type of `f`. -/
def validResult (f : RustFn) (v : S.Value) : Prop := S.loadable v (S.retTy f)

end Values

end Spec
