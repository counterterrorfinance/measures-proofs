module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the median functions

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
`at_or_zero(values, i)` does not unwind, gives back the values and returns
the value at place `i`, or 0 when the slice is shorter.
-/
def at_or_zero_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (values : List Int) (p_values : S.Ptr) (q_values : Qp)
    (i : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_values with values.length elements
    -- is a valid `&[i64]`,
    S.loadable (S.slicePtrVal p_values values.length) (S.argTy Mir.Fn.«measures_core::at_or_zero» 0) →
    -- every value of values is an `i64`,
    AllI64 values →
    -- i is a `usize`,
    i < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_values of the `i64` values values,
    i64sOwn S p_values q_values values ⊢
      -- then at_or_zero(values, i) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::at_or_zero»
        [(S.slicePtrVal p_values values.length, (S.argTy Mir.Fn.«measures_core::at_or_zero» 0)),
         (natVal S i, (S.argTy Mir.Fn.«measures_core::at_or_zero» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_values of the `i64` values values is
          -- given back,
          i64sOwn S p_values q_values values ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::at_or_zero» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.intVal (at_or_zero values i)⌋))

/--
`median(values)` returns or unwinds. On normal return it leaves the pending
panic payloads unchanged, gives back the values, and returns the exact result:
`None` for no values, otherwise twice the median of the values. Unwinding is
possible only when `values` is non-empty; this is proven separately.
(Informally, the only step of the implementation that may unwind is a failed
memory allocation while building the sorted copy; every other call is
verified not to unwind.) The 2 ^ 56-byte object bound is a precondition.
-/
def median_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (values : List Int) (p_values : S.Ptr) (q_values : Qp),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_values with values.length elements
    -- is a valid `&[i64]`,
    S.loadable (S.slicePtrVal p_values values.length) (S.argTy Mir.Fn.«measures_core::median» 0) →
    -- every value of values is an `i64`,
    AllI64 values →
    -- the values occupy fewer than 2^56 bytes (every object
    -- is smaller than 2^56 bytes in the standard Rust
    -- environment),
    values.length * 8 < 2 ^ 56 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_values of the `i64` values values,
    i64sOwn S p_values q_values values ⊢
      -- then, for any pending panic payloads before, the
      -- call median(values) either returns or unwinds:
      ∀ before : List S.Ptr,
      S.callUnwind Mir.Fn.«measures_core::median»
        [(S.slicePtrVal p_values values.length, (S.argTy Mir.Fn.«measures_core::median» 0))]
        before (fun o after => match o with
          -- POSTCONDITIONS
          -- on normal return with value v,
          | .returned v => iprop(
            -- the pending panic payloads are unchanged,
            ⌊after = before⌋ ∗
            -- the read-only constants are given back,
            S.readOnlyGlobals ∗
            -- the share q_values of the `i64` values values is
            -- given back,
            i64sOwn S p_values q_values values ∗
            -- v is a valid `Option<i128>`,
            ⌊validResult S Mir.Fn.«measures_core::median» v⌋ ∗
            -- and v is the value of the exact model.
            ⌊v = optionVal S S.intVal (median values)⌋)
          -- on unwinding, possible only when values is
          -- non-empty (informally, only a failed memory
          -- allocation for the sorted copy may unwind),
          | .unwound => iprop(
            -- the read-only constants are given back,
            S.readOnlyGlobals ∗
            -- the share q_values of the `i64` values values is
            -- given back,
            i64sOwn S p_values q_values values))

/--
`entry_median_days(ws)` returns or unwinds. On normal return it leaves the
pending panic payloads unchanged, gives back the wallets, and returns the
exact result: twice the median of the day counts of the frozen wallets.
Unwinding is possible only when some wallet has a freeze time
(`days_listing_to_freeze` is not `None` for some wallet); this is proven
separately. (Informally, the only step that may unwind is a failed memory
allocation while computing a median; every other call is verified not to
unwind.)
-/
def entry_median_days_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (ws : List WalletInput) (p_ws : S.Ptr) (q_ws : Qp) (bs_ws : List S.Byte)
    (locs_ws : List (WalletLoc S)),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_ws with ws.length elements is a
    -- valid `&[WalletInput]`,
    S.loadable (S.slicePtrVal p_ws ws.length) (S.argTy Mir.Fn.«measures_core::entry_median_days» 0) →
    -- the bytes bs_ws store the wallets ws, whose rows and
    -- events are stored at locs_ws,
    walletsBytes S bs_ws locs_ws ws →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_ws of the stored wallets of ws, with the
    -- shares of their rows and events at locs_ws,
    walletsOwn S p_ws q_ws bs_ws locs_ws ⊢
      -- then, for any pending panic payloads before, the
      -- call entry_median_days(ws) either returns or unwinds:
      ∀ before : List S.Ptr,
      S.callUnwind Mir.Fn.«measures_core::entry_median_days»
        [(S.slicePtrVal p_ws ws.length, (S.argTy Mir.Fn.«measures_core::entry_median_days» 0))]
        before (fun o after => match o with
          -- POSTCONDITIONS
          -- on normal return with value v,
          | .returned v => iprop(
            -- the pending panic payloads are unchanged,
            ⌊after = before⌋ ∗
            -- the read-only constants are given back,
            S.readOnlyGlobals ∗
            -- the share q_ws of the stored wallets of ws, with
            -- the shares of their rows and events at locs_ws is
            -- given back,
            walletsOwn S p_ws q_ws bs_ws locs_ws ∗
            -- v is a valid `Option<i128>`,
            ⌊validResult S Mir.Fn.«measures_core::entry_median_days» v⌋ ∗
            -- and v is the value of the exact model.
            ⌊v = optionVal S S.intVal (entry_median_days ws)⌋)
          -- on unwinding, possible only when some wallet has
          -- a freeze time (informally, only a failed memory
          -- allocation while computing a median may unwind),
          | .unwound => iprop(
            -- the read-only constants are given back,
            S.readOnlyGlobals ∗
            -- the share q_ws of the stored wallets of ws, with
            -- the shares of their rows and events at locs_ws is
            -- given back,
            walletsOwn S p_ws q_ws bs_ws locs_ws))

end Spec
