module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the cash-out functions

Each contract states, for any arguments with any borrowed inputs held at
any share, that the call does not unwind (except where stated), that on
normal return it gives back every borrowed input and the read-only
constants, that the returned value is a valid value of the return type, and
that this value is the encoding of the exact model of `Spec.Model`, either
unconditionally or when the input is within the bound.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
`label_of(labels, t)` does not unwind, gives back the labels and the row,
and returns the service of the first pair for the row's counterparty, if
any.
-/
def label_of_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (labels : List (Addr × Service)) (p_labels : S.Ptr) (q_labels : Qp) (bs_labels : List S.Byte)
    (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_labels with labels.length elements
    -- is a valid `&[(Addr, Service)]`,
    S.loadable (S.slicePtrVal p_labels labels.length) (S.argTy Mir.Fn.«measures_core::label_of» 0) →
    -- the bytes bs_labels store the pairs labels,
    pairsBytes S bs_labels labels →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::label_of» 1) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_labels of the stored pairs of labels,
    pairsOwn S p_labels q_labels bs_labels ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then label_of(labels, t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::label_of»
        [(S.slicePtrVal p_labels labels.length, (S.argTy Mir.Fn.«measures_core::label_of» 0)),
         (S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::label_of» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_labels of the stored pairs of labels is
          -- given back,
          pairsOwn S p_labels q_labels bs_labels ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `Option<Service>`,
          ⌊validResult S Mir.Fn.«measures_core::label_of» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = optionVal S (serviceVal S) (label_of labels t)⌋))

/--
`cash_out_amount(a, cluster, labels, s, ts)` does not unwind, gives back its
slices and returns a valid `u128`, which within the bound is the exact
counted outflow outside the cluster to counterparties labelled `s`.
-/
def cash_out_amount_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (labels : List (Addr × Service)) (p_labels : S.Ptr) (q_labels : Qp) (bs_labels : List S.Byte)
    (s : Service)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::cash_out_amount» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_labels with labels.length elements
    -- is a valid `&[(Addr, Service)]`,
    S.loadable (S.slicePtrVal p_labels labels.length) (S.argTy Mir.Fn.«measures_core::cash_out_amount» 2) →
    -- the bytes bs_labels store the pairs labels,
    pairsBytes S bs_labels labels →
    -- s is a `Service` (a `u32`),
    s.val < 2 ^ 32 →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::cash_out_amount» 4) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_labels of the stored pairs of labels,
    pairsOwn S p_labels q_labels bs_labels ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then cash_out_amount(a, cluster, labels, s, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::cash_out_amount»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::cash_out_amount» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::cash_out_amount» 1)),
         (S.slicePtrVal p_labels labels.length, (S.argTy Mir.Fn.«measures_core::cash_out_amount» 2)),
         (serviceVal S s, (S.argTy Mir.Fn.«measures_core::cash_out_amount» 3)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::cash_out_amount» 4))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_labels of the stored pairs of labels is
          -- given back,
          pairsOwn S p_labels q_labels bs_labels ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::cash_out_amount» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (cash_out_amount a cluster labels s ts)⌋))

/--
`cash_out_share(a, cluster, labels, s, ts)` does not unwind, gives back its
slices and returns a valid `Option<u128>`, which within the bound is the
exact share of the cash-out amount in the outflow outside the cluster.
-/
def cash_out_share_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (labels : List (Addr × Service)) (p_labels : S.Ptr) (q_labels : Qp) (bs_labels : List S.Byte)
    (s : Service)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::cash_out_share» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_labels with labels.length elements
    -- is a valid `&[(Addr, Service)]`,
    S.loadable (S.slicePtrVal p_labels labels.length) (S.argTy Mir.Fn.«measures_core::cash_out_share» 2) →
    -- the bytes bs_labels store the pairs labels,
    pairsBytes S bs_labels labels →
    -- s is a `Service` (a `u32`),
    s.val < 2 ^ 32 →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::cash_out_share» 4) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_labels of the stored pairs of labels,
    pairsOwn S p_labels q_labels bs_labels ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then cash_out_share(a, cluster, labels, s, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::cash_out_share»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::cash_out_share» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::cash_out_share» 1)),
         (S.slicePtrVal p_labels labels.length, (S.argTy Mir.Fn.«measures_core::cash_out_share» 2)),
         (serviceVal S s, (S.argTy Mir.Fn.«measures_core::cash_out_share» 3)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::cash_out_share» 4))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_labels of the stored pairs of labels is
          -- given back,
          pairsOwn S p_labels q_labels bs_labels ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `Option<u128>`,
          ⌊validResult S Mir.Fn.«measures_core::cash_out_share» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = optionVal S (natVal S) (cash_out_share a cluster labels s ts)⌋))

end Spec
