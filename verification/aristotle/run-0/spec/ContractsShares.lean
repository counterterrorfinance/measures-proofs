module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the rounding and share functions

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
`round_half_even(numerator, denominator)` does not unwind and returns a
valid `u128`; when `denominator` is at most 2 ^ 127 it is the exact model:
the fraction rounded to the nearest whole number, a tie to the even one, and
0 for a denominator of 0.
-/
def round_half_even_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (numerator : Nat)
    (denominator : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- numerator is a `u128`,
    numerator < 2 ^ 128 →
    -- denominator is a `u128`,
    denominator < 2 ^ 128 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ⊢
      -- then round_half_even(numerator, denominator) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::round_half_even»
        [(natVal S numerator, (S.argTy Mir.Fn.«measures_core::round_half_even» 0)),
         (natVal S denominator, (S.argTy Mir.Fn.«measures_core::round_half_even» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::round_half_even» v⌋ ∗
          -- and, if the denominator is at most 2 ^ 127, v is the
          -- value of the exact model.
          ⌊denominator ≤ 2 ^ 127 → v = natVal S (round_half_even numerator denominator)⌋))

/--
`share(part, whole)` does not unwind and returns a valid `Option<u128>`;
when `part` and `whole` are less than 2 ^ 112 it is the exact model: `None`
for a whole of 0, otherwise the share in ten-thousandths rounded half to
even.
-/
def share_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (part : Nat)
    (whole : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- part is a `u128`,
    part < 2 ^ 128 →
    -- whole is a `u128`,
    whole < 2 ^ 128 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ⊢
      -- then share(part, whole) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::share»
        [(natVal S part, (S.argTy Mir.Fn.«measures_core::share» 0)),
         (natVal S whole, (S.argTy Mir.Fn.«measures_core::share» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- v is a valid `Option<u128>`,
          ⌊validResult S Mir.Fn.«measures_core::share» v⌋ ∗
          -- and, if part and whole are less than 2 ^ 112, v is
          -- the value of the exact model.
          ⌊part < 2 ^ 112 ∧ whole < 2 ^ 112 → v = optionVal S (natVal S) (share part whole)⌋))

end Spec
