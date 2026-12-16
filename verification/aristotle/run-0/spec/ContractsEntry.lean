module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the entry measures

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
`within_bound(ws)` does not unwind, gives back the wallets and returns
whether the amounts of all rows and the stated amounts of all events add up
to less than 2 ^ 112.
-/
def within_bound_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::within_bound» 0) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then within_bound(ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::within_bound»
        [(S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::within_bound» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::within_bound» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (within_bound ws)⌋))

/--
`entry_total_in(a, cluster, ws)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact counted inflow
from outside the cluster.
-/
def entry_total_in_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_total_in» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_total_in» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_total_in(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_total_in»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_total_in» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_total_in» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_total_in» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_total_in» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (entry_total_in a cluster ws)⌋))

/--
`entry_total_out(a, cluster, ws)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact counted outflow
to outside the cluster.
-/
def entry_total_out_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_total_out» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_total_out» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_total_out(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_total_out»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_total_out» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_total_out» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_total_out» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_total_out» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (entry_total_out a cluster ws)⌋))

/--
`entry_out_before(a, cluster, ws)` does not unwind, gives back its slices
and returns a valid `u128`, which within the bound is the exact outflow
outside the cluster before each wallet's listing time.
-/
def entry_out_before_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_out_before» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_out_before» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_out_before(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_out_before»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_out_before» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_out_before» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_out_before» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_out_before» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (entry_out_before a cluster ws)⌋))

/--
`entry_out_before_freeze(a, cluster, ws)` does not unwind, gives back its
slices and returns a valid `u128`, which within the bound is the exact
outflow outside the cluster before each wallet's freeze time.
-/
def entry_out_before_freeze_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_out_before_freeze» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_out_before_freeze» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_out_before_freeze(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_out_before_freeze»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_out_before_freeze» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_out_before_freeze» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_out_before_freeze» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_out_before_freeze» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (entry_out_before_freeze a cluster ws)⌋))

/--
`entry_in_after(a, cluster, ws)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact inflow from
outside the cluster at or after each wallet's listing time.
-/
def entry_in_after_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_in_after» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_in_after» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_in_after(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_in_after»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_in_after» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_in_after» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_in_after» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_in_after» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (entry_in_after a cluster ws)⌋))

/--
`entry_entered(a, cluster, ws)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact value that
entered from outside the cluster.
-/
def entry_entered_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_entered» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_entered» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_entered(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_entered»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_entered» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_entered» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_entered» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_entered» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (entry_entered a cluster ws)⌋))

/--
`entry_balance_now(a, ws, cutoff)` does not unwind, gives back the wallets
and returns a valid `i128`, which within the bound is the exact sum of the
wallets' balances now.
-/
def entry_balance_now_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S))
    (cutoff : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_balance_now» 1) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then entry_balance_now(a, ws, cutoff) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_balance_now»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_balance_now» 0)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_balance_now» 1)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_core::entry_balance_now» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::entry_balance_now» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = S.intVal (entry_balance_now a ws cutoff)⌋))

/--
`any_frozen(ws)` does not unwind, gives back the wallets and returns whether
some wallet has a freeze time.
-/
def any_frozen_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::any_frozen» 0) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then any_frozen(ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::any_frozen»
        [(S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::any_frozen» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::any_frozen» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (any_frozen ws)⌋))

/--
`entry_flow(a, ws, cluster, cutoff)` does not unwind, gives back its slices
and returns a valid `Option<EntryFlow>`, which within the bound is the exact
entry flow record (absent when no wallet has a flow of `a`).
-/
def entry_flow_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S))
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (cutoff : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_flow» 1) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::entry_flow» 2) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ⊢
      -- then entry_flow(a, ws, cluster, cutoff) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::entry_flow»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::entry_flow» 0)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_flow» 1)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::entry_flow» 2)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_core::entry_flow» 3))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- v is a valid `Option<EntryFlow>`,
          ⌊validResult S Mir.Fn.«measures_core::entry_flow» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = optionVal S (entryFlowVal S) (entry_flow a ws cluster cutoff)⌋))

/--
`frozen_wallets(ws)` does not unwind, gives back the wallets and returns the
exact number of wallets with a freeze time (a count never exceeds the slice
length, so it never saturates).
-/
def frozen_wallets_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::frozen_wallets» 0) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then frozen_wallets(ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::frozen_wallets»
        [(S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::frozen_wallets» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::frozen_wallets» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = natVal S (frozen_wallets ws)⌋))

/--
`intra_in_all(a, cluster, ws)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact sum of every
transfer row of `a` paid in by a wallet of the cluster, exclusions included.
-/
def intra_in_all_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::intra_in_all» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::intra_in_all» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then intra_in_all(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::intra_in_all»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::intra_in_all» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::intra_in_all» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::intra_in_all» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::intra_in_all» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (intra_in_all a cluster ws)⌋))

/--
`intra_out_all(a, cluster, ws)` does not unwind, gives back its slices and
returns a valid `u128`, which within the bound is the exact sum of every
transfer row of `a` paid out to a wallet of the cluster, exclusions
included.
-/
def intra_out_all_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (cluster : List Addr) (p_cluster : S.Ptr) (q_cluster : Qp) (bs_cluster : List S.Byte)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_cluster with cluster.length elements
    -- is a valid `&[Addr]`,
    S.loadable (S.slicePtrVal p_cluster cluster.length) (S.argTy Mir.Fn.«measures_core::intra_out_all» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::intra_out_all» 2) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_cluster of the stored addresses of
    -- cluster,
    addrsOwn S p_cluster q_cluster bs_cluster ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then intra_out_all(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::intra_out_all»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::intra_out_all» 0)),
         (S.slicePtrVal p_cluster cluster.length, (S.argTy Mir.Fn.«measures_core::intra_out_all» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::intra_out_all» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_cluster of the stored addresses of
          -- cluster is given back,
          addrsOwn S p_cluster q_cluster bs_cluster ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::intra_out_all» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model.
          ⌊WithinBound ws → v = natVal S (intra_out_all a cluster ws)⌋))

end Spec
