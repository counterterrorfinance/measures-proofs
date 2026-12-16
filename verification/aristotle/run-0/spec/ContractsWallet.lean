module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the wallet balances and the flow record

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
`balance_now(a, ts, evs, cutoff)` does not unwind, gives back its slices and
returns a valid `i128`, which within the bound is the exact signed sum of
the rows of `a` less the funds destroyed up to `cutoff`.
-/
def balance_now_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte)
    (cutoff : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::balance_now» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::balance_now» 2) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then balance_now(a, ts, evs, cutoff) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::balance_now»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::balance_now» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::balance_now» 1)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::balance_now» 2)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_core::balance_now» 3))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::balance_now» v⌋ ∗
          -- and, if the rows and events are within the bound, v
          -- is the value of the exact model.
          ⌊RowsEventsWithinBound ts evs → v = S.intVal (balance_now a ts evs cutoff)⌋))

/--
`balance_at(a, limit, ts, evs)` does not unwind, gives back its slices and
returns a valid `i128`, which within the bound is the exact balance just
before `limit`.
-/
def balance_at_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (limit : Nat)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- limit is a `u64`,
    limit < 2 ^ 64 →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::balance_at» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::balance_at» 3) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then balance_at(a, limit, ts, evs) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::balance_at»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::balance_at» 0)),
         (natVal S limit, (S.argTy Mir.Fn.«measures_core::balance_at» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::balance_at» 2)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::balance_at» 3))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::balance_at» v⌋ ∗
          -- and, if the rows and events are within the bound, v
          -- is the value of the exact model.
          ⌊RowsEventsWithinBound ts evs → v = S.intVal (balance_at a limit ts evs)⌋))

/--
`has_flow(a, ts, evs, cutoff)` does not unwind, gives back its slices and
returns whether the wallet has a row of `a` or, for the stable asset, a
destroy event up to `cutoff`.
-/
def has_flow_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte)
    (cutoff : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::has_flow» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::has_flow» 2) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then has_flow(a, ts, evs, cutoff) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::has_flow»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::has_flow» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::has_flow» 1)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::has_flow» 2)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_core::has_flow» 3))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::has_flow» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (has_flow a ts evs cutoff)⌋))

/--
`flow_of(a, ts, listing, evs, cluster, cutoff)` does not unwind, gives back
its slices and returns a valid `Flow`, which within the bound is the exact
flow record.
-/
def flow_of_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte)
    (listing : Nat)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (cutoff : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::flow_of» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::flow_of» 3) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::flow_of» 4) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ⊢
      -- then flow_of(a, ts, listing, evs, cluster, cutoff) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::flow_of»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::flow_of» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::flow_of» 1)),
         (natVal S listing, (S.argTy Mir.Fn.«measures_core::flow_of» 2)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::flow_of» 3)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::flow_of» 4)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_core::flow_of» 5))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- v is a valid `Flow`,
          ⌊validResult S Mir.Fn.«measures_core::flow_of» v⌋ ∗
          -- and, if the rows and events are within the bound, v
          -- is the value of the exact model.
          ⌊RowsEventsWithinBound ts evs → v = flowVal S (flow_of a ts listing evs cluster cutoff)⌋))

/--
`wallet_flow(a, ts, listing, evs, cluster, cutoff)` does not unwind, gives
back its slices and returns a valid `Option<Flow>`, which within the bound
is the exact flow record when the wallet has a flow of `a`, and `None`
otherwise.
-/
def wallet_flow_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ts : List Transfer) (p_ts : S.Ptr) (q_ts : Qp) (bs_ts : List S.Byte)
    (listing : Nat)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (cutoff : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_core::wallet_flow» 1) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::wallet_flow» 3) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::wallet_flow» 4) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ⊢
      -- then wallet_flow(a, ts, listing, evs, cluster, cutoff) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::wallet_flow»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::wallet_flow» 0)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_core::wallet_flow» 1)),
         (natVal S listing, (S.argTy Mir.Fn.«measures_core::wallet_flow» 2)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::wallet_flow» 3)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::wallet_flow» 4)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_core::wallet_flow» 5))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- v is a valid `Option<Flow>`,
          ⌊validResult S Mir.Fn.«measures_core::wallet_flow» v⌋ ∗
          -- and, if the rows and events are within the bound, v
          -- is the value of the exact model.
          ⌊RowsEventsWithinBound ts evs → v = optionVal S (flowVal S) (wallet_flow a ts listing evs cluster cutoff)⌋))

end Spec
