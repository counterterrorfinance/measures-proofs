module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the calls of properties 3, 4, 6 and 7

The functions of the crate `measures_harness` call the closure-taking
functions `net`, `destroyed_where`, `total` and `sum_nat` of `measures_core`
with exactly the closures written in properties 3, 4, 6 and 7 of
REQUIREMENTS.md, through the unchanged public API of `measures_core`:

* `p3_net_from(a, listing, ts)` is `net(a, |t| listing <= t.time, ts)`;
* `p3_destroyed_between(listing, cutoff, evs)` is
  `destroyed_where(|t| listing <= t && t <= cutoff, evs)`;
* `p4_total_in_outside(a, cluster, ts)` is
  `total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)`;
* `p6_sum_intra_in(a, cluster, ws)` is
  `sum_nat(ws, |w| intra_in(a, cluster, w.transfers))`;
* `p6_sum_total_in(a, ws)` is `sum_nat(ws, |w| total_in(a, w.transfers))`;
* `p7_sum_intra_out(a, cluster, ws)` is
  `sum_nat(ws, |w| intra_out(a, cluster, w.transfers))`;
* `p7_sum_total_out(a, ws)` is `sum_nat(ws, |w| total_out(a, w.transfers))`.

Each contract states, for any arguments with any borrowed inputs held at
any share, that the call does not unwind, that on normal return it gives
back every borrowed input and the read-only constants, that the returned
value is a valid value of the return type, and that this value is the
encoding of the exact model of `Spec.Model` when the input is within the
bound. The model of each closure is the Boolean or whole-number function
that the closure computes.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
`p3_net_from(a, listing, ts)`, that is `net(a, |t| listing <= t.time, ts)`,
does not unwind, gives back the rows and returns a valid `i128`, which
within the bound is the exact signed sum of the rows of asset `a` at
`listing` or later.
-/
def p3_net_from_spec : Property := fun S =>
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
    S.loadable (S.slicePtrVal p_ts ts.length) (S.argTy Mir.Fn.«measures_harness::p3_net_from» 2) →
    -- the bytes bs_ts store the rows ts,
    transfersBytes S bs_ts ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ts of the stored rows of ts,
    transfersOwn S p_ts q_ts bs_ts ⊢
      -- then p3_net_from(a, listing, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_harness::p3_net_from»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_harness::p3_net_from» 0)),
         (natVal S listing, (S.argTy Mir.Fn.«measures_harness::p3_net_from» 1)),
         (S.slicePtrVal p_ts ts.length, (S.argTy Mir.Fn.«measures_harness::p3_net_from» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ts of the stored rows of ts is given
          -- back,
          transfersOwn S p_ts q_ts bs_ts ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_harness::p3_net_from» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|t| listing <= t.time`.
          ⌊RowsWithinBound ts →
            v = S.intVal (net a (fun t => decide (listing ≤ t.time)) ts)⌋))

/--
`p3_destroyed_between(listing, cutoff, evs)`, that is
`destroyed_where(|t| listing <= t && t <= cutoff, evs)`, does not unwind,
gives back the events and returns a valid `u128`, which within the bound is
the exact amount destroyed from `listing` up to and including `cutoff`.
-/
def p3_destroyed_between_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (listing cutoff : Nat)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length)
      (S.argTy Mir.Fn.«measures_harness::p3_destroyed_between» 2) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then p3_destroyed_between(listing, cutoff, evs) does not unwind;
      -- on normal return with value v,
      S.call Mir.Fn.«measures_harness::p3_destroyed_between»
        [(natVal S listing, (S.argTy Mir.Fn.«measures_harness::p3_destroyed_between» 0)),
         (natVal S cutoff, (S.argTy Mir.Fn.«measures_harness::p3_destroyed_between» 1)),
         (S.slicePtrVal p_evs evs.length,
           (S.argTy Mir.Fn.«measures_harness::p3_destroyed_between» 2))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_harness::p3_destroyed_between» v⌋ ∗
          -- and, if the events are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|t| listing <= t && t <= cutoff`.
          ⌊RowsEventsWithinBound [] evs →
            v = natVal S (destroyed_where
              (fun t => decide (listing ≤ t) && decide (t ≤ cutoff)) evs)⌋))

/--
`p4_total_in_outside(a, cluster, ts)`, that is
`total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)`,
does not unwind, gives back its slices and returns a valid `u128`, which
within the bound is the exact counted inflow from outside the cluster.
-/
def p4_total_in_outside_spec : Property := fun S =>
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
    S.loadable (S.slicePtrVal p_cluster cluster.length)
      (S.argTy Mir.Fn.«measures_harness::p4_total_in_outside» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ts with ts.length elements is a
    -- valid `&[Transfer]`,
    S.loadable (S.slicePtrVal p_ts ts.length)
      (S.argTy Mir.Fn.«measures_harness::p4_total_in_outside» 2) →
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
      -- then p4_total_in_outside(a, cluster, ts) does not unwind; on
      -- normal return with value v,
      S.call Mir.Fn.«measures_harness::p4_total_in_outside»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_harness::p4_total_in_outside» 0)),
         (S.slicePtrVal p_cluster cluster.length,
           (S.argTy Mir.Fn.«measures_harness::p4_total_in_outside» 1)),
         (S.slicePtrVal p_ts ts.length,
           (S.argTy Mir.Fn.«measures_harness::p4_total_in_outside» 2))]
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
          ⌊validResult S Mir.Fn.«measures_harness::p4_total_in_outside» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t)`.
          ⌊RowsWithinBound ts →
            v = natVal S (total (fun t => is_counted a t && is_in t &&
              !in_cluster cluster t) ts)⌋))

/--
`p6_sum_intra_in(a, cluster, ws)`, that is
`sum_nat(ws, |w| intra_in(a, cluster, w.transfers))`, does not unwind,
gives back its slices and returns a valid `u128`, which within the bound is
the exact sum over the wallets of their counted inflow from the cluster.
-/
def p6_sum_intra_in_spec : Property := fun S =>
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
    S.loadable (S.slicePtrVal p_cluster cluster.length)
      (S.argTy Mir.Fn.«measures_harness::p6_sum_intra_in» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length)
      (S.argTy Mir.Fn.«measures_harness::p6_sum_intra_in» 2) →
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
      -- then p6_sum_intra_in(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_harness::p6_sum_intra_in»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_harness::p6_sum_intra_in» 0)),
         (S.slicePtrVal p_cluster cluster.length,
           (S.argTy Mir.Fn.«measures_harness::p6_sum_intra_in» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_harness::p6_sum_intra_in» 2))]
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
          ⌊validResult S Mir.Fn.«measures_harness::p6_sum_intra_in» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|w| intra_in(a, cluster, w.transfers)`.
          ⌊WithinBound ws →
            v = natVal S (sum_nat ws fun w => intra_in a cluster w.transfers)⌋))

/--
`p6_sum_total_in(a, ws)`, that is `sum_nat(ws, |w| total_in(a,
w.transfers))`, does not unwind, gives back the wallets and returns a valid
`u128`, which within the bound is the exact sum over the wallets of their
counted inflow.
-/
def p6_sum_total_in_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length)
      (S.argTy Mir.Fn.«measures_harness::p6_sum_total_in» 1) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then p6_sum_total_in(a, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_harness::p6_sum_total_in»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_harness::p6_sum_total_in» 0)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_harness::p6_sum_total_in» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_harness::p6_sum_total_in» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|w| total_in(a, w.transfers)`.
          ⌊WithinBound ws →
            v = natVal S (sum_nat ws fun w => total_in a w.transfers)⌋))

/--
`p7_sum_intra_out(a, cluster, ws)`, that is
`sum_nat(ws, |w| intra_out(a, cluster, w.transfers))`, does not unwind,
gives back its slices and returns a valid `u128`, which within the bound is
the exact sum over the wallets of their counted outflow to the cluster.
-/
def p7_sum_intra_out_spec : Property := fun S =>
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
    S.loadable (S.slicePtrVal p_cluster cluster.length)
      (S.argTy Mir.Fn.«measures_harness::p7_sum_intra_out» 1) →
    -- the bytes bs_cluster store the addresses cluster,
    addrsBytes S bs_cluster cluster →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length)
      (S.argTy Mir.Fn.«measures_harness::p7_sum_intra_out» 2) →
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
      -- then p7_sum_intra_out(a, cluster, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_harness::p7_sum_intra_out»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_harness::p7_sum_intra_out» 0)),
         (S.slicePtrVal p_cluster cluster.length,
           (S.argTy Mir.Fn.«measures_harness::p7_sum_intra_out» 1)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_harness::p7_sum_intra_out» 2))]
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
          ⌊validResult S Mir.Fn.«measures_harness::p7_sum_intra_out» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|w| intra_out(a, cluster, w.transfers)`.
          ⌊WithinBound ws →
            v = natVal S (sum_nat ws fun w => intra_out a cluster w.transfers)⌋))

/--
`p7_sum_total_out(a, ws)`, that is `sum_nat(ws, |w| total_out(a,
w.transfers))`, does not unwind, gives back the wallets and returns a valid
`u128`, which within the bound is the exact sum over the wallets of their
counted outflow.
-/
def p7_sum_total_out_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length)
      (S.argTy Mir.Fn.«measures_harness::p7_sum_total_out» 1) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then p7_sum_total_out(a, ws) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_harness::p7_sum_total_out»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_harness::p7_sum_total_out» 0)),
         (S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_harness::p7_sum_total_out» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_ws of the stored wallets of ws, with the
          -- shares of their rows and events at locs_ws is given
          -- back,
          walletsOwn S p_ws q_ws bs_ws locs_ws ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_harness::p7_sum_total_out» v⌋ ∗
          -- and, if the wallets are within the bound, v is the
          -- value of the exact model, with the closure
          -- `|w| total_out(a, w.transfers)`.
          ⌊WithinBound ws →
            v = natVal S (sum_nat ws fun w => total_out a w.transfers)⌋))

end Spec
