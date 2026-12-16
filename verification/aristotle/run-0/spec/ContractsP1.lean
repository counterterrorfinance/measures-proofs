module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of `out_before`, `out_from` and `total_out`, and property 1

Property 1: for every asset `a`, limit `limit` and rows `ts` within the bound,
`out_before(a, limit, ts) + out_from(a, limit, ts) == total_out(a, ts)` as
exact whole numbers.
-/

namespace Spec
open Iris Iris.BI Rust2Lean.Public MiniRust.SepLogic
open Spec.Model

/--
`total_out(a, ts)` does not unwind. On normal return it gives back the
borrowed rows and returns a valid `u128`; when the amounts of `ts` add up to
less than 2 ^ 112, that value is the exact sum of the amounts of the counted
outgoing rows of asset `a`.
-/
def total_out_spec : Property := fun S =>
  -- For any asset a, rows ts, slice pointer p, share q
  -- and stored bytes bs,
  ∀ (a : Asset) (ts : List Transfer) (p : S.Ptr) (q : Qp)
    (bs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer with ts.length elements is a valid
    -- `&[Transfer]`,
    S.loadable (S.slicePtrVal p ts.length)
      (S.argTy Mir.Fn.«measures_core::total_out» 1) →
    -- the bytes bs store the rows ts,
    transfersBytes S bs ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q of the stored rows,
    transfersOwn S p q bs ⊢
      -- then total_out(a, ts) does not unwind; on normal return
      -- with value v,
      S.call Mir.Fn.«measures_core::total_out»
        [(assetVal S a, S.argTy Mir.Fn.«measures_core::total_out» 0),
         (S.slicePtrVal p ts.length,
          S.argTy Mir.Fn.«measures_core::total_out» 1)]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q of the rows is given back,
          transfersOwn S p q bs ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::total_out» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- exact counted outflow of a.
          ⌊RowsWithinBound ts → v = natVal S (total_out a ts)⌋))

/--
`out_before(a, limit, ts)` does not unwind. On normal return it gives back
the borrowed rows and returns a valid `u128`; when the amounts of `ts` add up
to less than 2 ^ 112, that value is the exact sum of the amounts of the
counted outgoing rows of asset `a` whose time is strictly before `limit`.
-/
def out_before_spec : Property := fun S =>
  -- For any asset a, limit, rows ts, slice pointer p,
  -- share q and stored bytes bs,
  ∀ (a : Asset) (limit : Nat) (ts : List Transfer) (p : S.Ptr) (q : Qp)
    (bs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- limit is a `u64`,
    limit < 2 ^ 64 →
    -- the slice pointer with ts.length elements is a valid
    -- `&[Transfer]`,
    S.loadable (S.slicePtrVal p ts.length)
      (S.argTy Mir.Fn.«measures_core::out_before» 2) →
    -- the bytes bs store the rows ts,
    transfersBytes S bs ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q of the stored rows,
    transfersOwn S p q bs ⊢
      -- then out_before(a, limit, ts) does not unwind; on
      -- normal return with value v,
      S.call Mir.Fn.«measures_core::out_before»
        [(assetVal S a, S.argTy Mir.Fn.«measures_core::out_before» 0),
         (natVal S limit, S.argTy Mir.Fn.«measures_core::out_before» 1),
         (S.slicePtrVal p ts.length,
          S.argTy Mir.Fn.«measures_core::out_before» 2)]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q of the rows is given back,
          transfersOwn S p q bs ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::out_before» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- exact counted outflow of a before limit.
          ⌊RowsWithinBound ts → v = natVal S (out_before a limit ts)⌋))

/--
`out_from(a, limit, ts)` does not unwind. On normal return it gives back the
borrowed rows and returns a valid `u128`; when the amounts of `ts` add up to
less than 2 ^ 112, that value is the exact sum of the amounts of the counted
outgoing rows of asset `a` whose time is `limit` or later.
-/
def out_from_spec : Property := fun S =>
  -- For any asset a, limit, rows ts, slice pointer p,
  -- share q and stored bytes bs,
  ∀ (a : Asset) (limit : Nat) (ts : List Transfer) (p : S.Ptr) (q : Qp)
    (bs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- limit is a `u64`,
    limit < 2 ^ 64 →
    -- the slice pointer with ts.length elements is a valid
    -- `&[Transfer]`,
    S.loadable (S.slicePtrVal p ts.length)
      (S.argTy Mir.Fn.«measures_core::out_from» 2) →
    -- the bytes bs store the rows ts,
    transfersBytes S bs ts →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q of the stored rows,
    transfersOwn S p q bs ⊢
      -- then out_from(a, limit, ts) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::out_from»
        [(assetVal S a, S.argTy Mir.Fn.«measures_core::out_from» 0),
         (natVal S limit, S.argTy Mir.Fn.«measures_core::out_from» 1),
         (S.slicePtrVal p ts.length,
          S.argTy Mir.Fn.«measures_core::out_from» 2)]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q of the rows is given back,
          transfersOwn S p q bs ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::out_from» v⌋ ∗
          -- and, if the rows are within the bound, v is the
          -- exact counted outflow of a from limit on.
          ⌊RowsWithinBound ts → v = natVal S (out_from a limit ts)⌋))

/--
Property 1. The three calls `out_before(a, limit, ts)`, `out_from(a, limit,
ts)` and `total_out(a, ts)` each satisfy their contract, so that within the
bound each returns its exact model; and the exact models satisfy
`out_before(a, limit, ts) + out_from(a, limit, ts) == total_out(a, ts)` for
every `a`, every `u64` `limit` and all rows `ts` within the bound.
-/
def out_split_spec : Property := fun S =>
  -- out_before meets its contract,
  out_before_spec S ∧
  -- out_from meets its contract,
  out_from_spec S ∧
  -- total_out meets its contract,
  total_out_spec S ∧
  -- and for any asset a, limit and rows ts,
  (∀ (a : Asset) (limit : Nat) (ts : List Transfer),
    -- PRECONDITIONS
    -- if the rows are within the bound,
    RowsWithinBound ts →
    -- POSTCONDITIONS
    -- the outflow before limit plus the outflow from limit
    -- is the whole outflow, as whole numbers.
    out_before a limit ts + out_from a limit ts = total_out a ts)

end Spec
