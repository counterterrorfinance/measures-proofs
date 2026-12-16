module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the row filters and row sums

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
`to_signed(x)` does not unwind and returns `x` as an `i128`, or the largest
`i128` when `x` is at least 2 ^ 127 (exact model with that branch).
-/
def to_signed_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (x : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- x is a `u128`,
    x < 2 ^ 128 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ⊢
      -- then to_signed(x) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::to_signed»
        [(natVal S x, (S.argTy Mir.Fn.«measures_core::to_signed» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::to_signed» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.intVal (to_signed x)⌋))

/--
`contains(cluster, c)` does not unwind, gives back the cluster and returns
whether `c` is one of its addresses.
-/
def contains_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (c : Addr),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::contains» 0) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- c is an `Addr` (a `u32`),
    c.val < 2 ^ 32 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ⊢
      -- then contains(cluster, c) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::contains»
        [(S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::contains» 0)),
         (addrVal S c, (S.argTy Mir.Fn.«measures_core::contains» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::contains» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (contains cluster c)⌋))

/--
`in_cluster(cluster, t)` does not unwind, gives back the cluster and the
row, and returns whether the row has a counterparty in the cluster.
-/
def in_cluster_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::in_cluster» 0) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::in_cluster» 1) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then in_cluster(cluster, t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::in_cluster»
        [(S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::in_cluster» 0)),
         (S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::in_cluster» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::in_cluster» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (in_cluster cluster t)⌋))

/--
`is_in(t)` does not unwind, gives back the row and returns whether it is
incoming.
-/
def is_in_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::is_in» 0) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then is_in(t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::is_in»
        [(S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::is_in» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::is_in» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (is_in t)⌋))

/--
`is_out(t)` does not unwind, gives back the row and returns whether it is
outgoing.
-/
def is_out_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::is_out» 0) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then is_out(t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::is_out»
        [(S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::is_out» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::is_out» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (is_out t)⌋))

/--
`is_counted(a, t)` does not unwind, gives back the row and returns whether
it is a counted row of asset `a` (kind transfer, no exclusion).
-/
def is_counted_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::is_counted» 1) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then is_counted(a, t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::is_counted»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::is_counted» 0)),
         (S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::is_counted» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::is_counted» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (is_counted a t)⌋))

/--
`is_entered(a, t)` does not unwind, gives back the row and returns whether
it brings value of asset `a` in.
-/
def is_entered_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::is_entered» 1) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then is_entered(a, t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::is_entered»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::is_entered» 0)),
         (S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::is_entered» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::is_entered» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (is_entered a t)⌋))

/--
`signed(t)` does not unwind, gives back the row and returns what the row
adds to the balance of its asset (exact model, including the branch of
`to_signed` for amounts of at least 2 ^ 127).
-/
def signed_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::signed» 0) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then signed(t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::signed»
        [(S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::signed» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::signed» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.intVal (signed t)⌋))

/--
`total_in(a, ts)` does not unwind, gives back the rows and returns a valid
`u128`, which within the bound is the exact counted inflow of asset `a`.
-/
def total_in_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::total_in» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then total_in(a, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::total_in»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::total_in» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::total_in» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::total_in» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (total_in a ts)⌋))

/--
`out_after_listing(a, listing, ts)` does not unwind, gives back the rows and
returns a valid `u128`, which within the bound is the exact difference of
the whole counted outflow and the counted outflow before `listing`.
-/
def out_after_listing_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (listing : Nat)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::out_after_listing» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then out_after_listing(a, listing, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::out_after_listing»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::out_after_listing» 0)),
         (natVal S listing, (S.argTy Mir.Fn.«measures_core::out_after_listing» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::out_after_listing» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::out_after_listing» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = S.intVal (out_after_listing a listing ts)⌋))

/--
`in_after_listing(a, listing, ts)` does not unwind, gives back the rows and
returns a valid `u128`, which within the bound is the exact counted inflow
at `listing` or later.
-/
def in_after_listing_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (listing : Nat)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::in_after_listing» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then in_after_listing(a, listing, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::in_after_listing»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::in_after_listing» 0)),
         (natVal S listing, (S.argTy Mir.Fn.«measures_core::in_after_listing» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::in_after_listing» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::in_after_listing» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (in_after_listing a listing ts)⌋))

/--
`intra_in(a, cluster, ts)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact counted inflow
from the cluster.
-/
def intra_in_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::intra_in» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::intra_in» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then intra_in(a, cluster, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::intra_in»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::intra_in» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::intra_in» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::intra_in» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::intra_in» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (intra_in a cluster ts)⌋))

/--
`intra_out(a, cluster, ts)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact counted outflow
to the cluster.
-/
def intra_out_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::intra_out» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::intra_out» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then intra_out(a, cluster, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::intra_out»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::intra_out» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::intra_out» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::intra_out» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::intra_out» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (intra_out a cluster ts)⌋))

/--
`entered(a, ts)` does not unwind, gives back the rows and returns a valid
`u128`, which within the bound is the exact value of asset `a` that entered.
-/
def entered_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::entered» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then entered(a, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entered»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entered» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::entered» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entered» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (entered a ts)⌋))

/--
`excluded_count(x, ts)` does not unwind, gives back the rows and returns the
exact number of rows excluded for reason `x` (a count never exceeds the
slice length, so it never saturates).
-/
def excluded_count_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (x : Exclusion)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::excluded_count» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then excluded_count(x, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::excluded_count»
        [(exclusionVal S x, (S.argTy Mir.Fn.«measures_core::excluded_count» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::excluded_count» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::excluded_count» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = natVal S (excluded_count x ts)⌋))

/--
`outside_out(a, cluster, ts)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact counted outflow
to outside the cluster.
-/
def outside_out_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::outside_out» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::outside_out» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then outside_out(a, cluster, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::outside_out»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::outside_out» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::outside_out» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::outside_out» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::outside_out» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model.
          ⌊RowsWithinBound ts → v = natVal S (outside_out a cluster ts)⌋))

/--
`well_formed(t)` does not unwind, gives back the row and returns whether the
row has the shape the share bounds need.
-/
def well_formed_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (t : Transfer) (p_t : S.Ptr) (q_t : Qp) (bs_t : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_t is a valid `&Transfer`,
    S.loadable (S.ptrVal p_t) (S.argTy Mir.Fn.«measures_core::well_formed» 0) →
    -- the bytes bs_t store the row t,
    transferBytes S bs_t t →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_t of the stored row t,
    transferOwn S p_t q_t bs_t ⊢
      -- then well_formed(t) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::well_formed»
        [(S.ptrVal p_t, (S.argTy Mir.Fn.«measures_core::well_formed» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_t of the stored row t is given back,
          transferOwn S p_t q_t bs_t ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::well_formed» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (well_formed t)⌋))

end Spec
