module

public import Spec.Rust
public import Spec.Model
public import Spec.Repr
public import SepLogic.Public
public import SepLogic.Pure

@[expose] public section

/-!
# Contracts of the issuer-event functions and day counts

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
`is_added(e)` does not unwind, gives back the event and returns whether it
is an "added" event.
-/
def is_added_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (e : Event) (p_e : S.Ptr) (q_e : Qp) (bs_e : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_e is a valid `&Event`,
    S.loadable (S.ptrVal p_e) (S.argTy Mir.Fn.«measures_core::is_added» 0) →
    -- the bytes bs_e store the event e,
    eventBytes S bs_e e →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_e of the stored event e,
    eventOwn S p_e q_e bs_e ⊢
      -- then is_added(e) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::is_added»
        [(S.ptrVal p_e, (S.argTy Mir.Fn.«measures_core::is_added» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_e of the stored event e is given back,
          eventOwn S p_e q_e bs_e ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::is_added» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (is_added e)⌋))

/--
`is_destroy(e)` does not unwind, gives back the event and returns whether it
is a destroy event that states its amount.
-/
def is_destroy_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (e : Event) (p_e : S.Ptr) (q_e : Qp) (bs_e : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the pointer p_e is a valid `&Event`,
    S.loadable (S.ptrVal p_e) (S.argTy Mir.Fn.«measures_core::is_destroy» 0) →
    -- the bytes bs_e store the event e,
    eventBytes S bs_e e →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_e of the stored event e,
    eventOwn S p_e q_e bs_e ⊢
      -- then is_destroy(e) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::is_destroy»
        [(S.ptrVal p_e, (S.argTy Mir.Fn.«measures_core::is_destroy» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_e of the stored event e is given back,
          eventOwn S p_e q_e bs_e ∗
          -- v is a valid `bool`,
          ⌊validResult S Mir.Fn.«measures_core::is_destroy» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.boolVal (is_destroy e)⌋))

/--
`freeze_time(evs)` does not unwind, gives back the events and returns the
time of the earliest "added" event, if any.
-/
def freeze_time_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::freeze_time» 0) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then freeze_time(evs) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::freeze_time»
        [(S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::freeze_time» 0))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `Option<u64>`,
          ⌊validResult S Mir.Fn.«measures_core::freeze_time» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = optionVal S (natVal S) (freeze_time evs)⌋))

/--
`destroyed_before(limit, evs)` does not unwind, gives back the events and
returns a valid `u128`, which within the bound is the exact amount destroyed
strictly before `limit`.
-/
def destroyed_before_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (limit : Nat)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- limit is a `u64`,
    limit < 2 ^ 64 →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::destroyed_before» 1) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then destroyed_before(limit, evs) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::destroyed_before»
        [(natVal S limit, (S.argTy Mir.Fn.«measures_core::destroyed_before» 0)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::destroyed_before» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::destroyed_before» v⌋ ∗
          -- and, if the events are within the bound, v is the
          -- value of the exact model.
          ⌊RowsEventsWithinBound [] evs → v = natVal S (destroyed_before limit evs)⌋))

/--
`destroyed_up_to(cutoff, evs)` does not unwind, gives back the events and
returns a valid `u128`, which within the bound is the exact amount destroyed
up to and including `cutoff`.
-/
def destroyed_up_to_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (cutoff : Nat)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- cutoff is a `u64`,
    cutoff < 2 ^ 64 →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::destroyed_up_to» 1) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then destroyed_up_to(cutoff, evs) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::destroyed_up_to»
        [(natVal S cutoff, (S.argTy Mir.Fn.«measures_core::destroyed_up_to» 0)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::destroyed_up_to» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `u128`,
          ⌊validResult S Mir.Fn.«measures_core::destroyed_up_to» v⌋ ∗
          -- and, if the events are within the bound, v is the
          -- value of the exact model.
          ⌊RowsEventsWithinBound [] evs → v = natVal S (destroyed_up_to cutoff evs)⌋))

/--
`lost_term(a, d)` does not unwind and returns `d` as a signed number for the
stable asset and 0 otherwise (exact model, including the branch of
`to_signed` for amounts of at least 2 ^ 127).
-/
def lost_term_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (a : Asset)
    (d : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- d is a `u128`,
    d < 2 ^ 128 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ⊢
      -- then lost_term(a, d) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::lost_term»
        [(assetVal S a, (S.argTy Mir.Fn.«measures_core::lost_term» 0)),
         (natVal S d, (S.argTy Mir.Fn.«measures_core::lost_term» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- v is a valid `i128`,
          ⌊validResult S Mir.Fn.«measures_core::lost_term» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.intVal (lost_term a d)⌋))

/--
`days_between(listing, freeze)` does not unwind and returns, on any input,
the exact model: the whole days from `listing` to `freeze`, rounded down
(the model keeps the fallback branches of the code).
-/
def days_between_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (listing : Nat)
    (freeze : Nat),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- freeze is a `u64`,
    freeze < 2 ^ 64 →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ⊢
      -- then days_between(listing, freeze) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::days_between»
        [(natVal S listing, (S.argTy Mir.Fn.«measures_core::days_between» 0)),
         (natVal S freeze, (S.argTy Mir.Fn.«measures_core::days_between» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- v is a valid `i64`,
          ⌊validResult S Mir.Fn.«measures_core::days_between» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = S.intVal (days_between listing freeze)⌋))

/--
`days_listing_to_freeze(listing, evs)` does not unwind, gives back the
events and returns the day count from `listing` to the freeze time, if any.
-/
def days_listing_to_freeze_spec : Property := fun S =>
  -- For any arguments, their stored bytes, the pointers
  -- and shares at which borrowed inputs are held,
  ∀ (listing : Nat)
    (evs : List Event) (p_evs : S.Ptr) (q_evs : Qp) (bs_evs : List S.Byte),
    -- PRECONDITIONS
    -- if every program global has its place, as after startup,
    S.globalsPlaced →
    -- listing is a `u64`,
    listing < 2 ^ 64 →
    -- the slice pointer p_evs with evs.length elements is a
    -- valid `&[Event]`,
    S.loadable (S.slicePtrVal p_evs evs.length) (S.argTy Mir.Fn.«measures_core::days_listing_to_freeze» 1) →
    -- the bytes bs_evs store the events evs,
    eventsBytes S bs_evs evs →
    -- and we hold the program's read-only constants (panic
    -- messages and locations), as after startup,
    S.readOnlyGlobals ∗
    -- and a share q_evs of the stored events of evs,
    eventsOwn S p_evs q_evs bs_evs ⊢
      -- then days_listing_to_freeze(listing, evs) does not unwind; on normal
      -- return with value v,
      S.call Mir.Fn.«measures_core::days_listing_to_freeze»
        [(natVal S listing, (S.argTy Mir.Fn.«measures_core::days_listing_to_freeze» 0)),
         (S.slicePtrVal p_evs evs.length, (S.argTy Mir.Fn.«measures_core::days_listing_to_freeze» 1))]
        (S.returns fun v => iprop(
          -- POSTCONDITIONS
          -- the read-only constants are given back,
          S.readOnlyGlobals ∗
          -- the share q_evs of the stored events of evs is given
          -- back,
          eventsOwn S p_evs q_evs bs_evs ∗
          -- v is a valid `Option<i64>`,
          ⌊validResult S Mir.Fn.«measures_core::days_listing_to_freeze» v⌋ ∗
          -- and v is the value of the exact model.
          ⌊v = optionVal S S.intVal (days_listing_to_freeze listing evs)⌋))

end Spec
