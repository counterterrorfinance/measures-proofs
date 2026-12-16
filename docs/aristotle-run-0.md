> Working record, written on 16 December 2026 when the first run came back. Step 7d is the
> lab's step for checking what Aristotle returns. "The owner" is the lab. The files returned
> are in `verification/aristotle/run-0/`.

# What Aristotle's run 0 returned

Checked on 2026-12-16. Run 0 asked for property 1 and property
24 of `rust/core/REQUIREMENTS.md`. Project `67dd2972-1021-5c6f-adb3-75ca2a463f3b`.

The summary, the properties table, the questions and their answers, the formal statements
(`spec/`) and the counterexample program are in `verification/aristotle/run-0/`. The
statements import a vocabulary library that came with them (`SepLogic/`); it is not
published here, since it is Aristotle's own and not about this code.

## The table

Aristotle split the two properties into eight parts.

| Part | Status | Formal statement returned |
|---|---|---|
| Property 1 (`out_before`, `out_from`, `total_out`) | Proved | `spec/ContractsP1.lean`, `out_split_spec` |
| 24, no panic: the 49 public functions with no closure, without the two medians | Proved | `spec/Property24.lean`, `property24_no_panic_spec` |
| 24, exact within the bound: all 51 public functions with no closure | Proved | `spec/Property24.lean`, `property24_exact_spec` |
| 24, no panic: the 6 functions that take a closure | Proved | none: prose in the properties table |
| 24, exact within the bound: `total`, `count_rows`, `net`, `destroyed_where` | Proved | none: prose in the properties table |
| 24, exact within the bound: `sum_nat`, `sum_int` | Refuted | a program, see below |
| 24, no panic: `median`, `entry_median_days` | Unresolved | `spec/ContractsMedian.lean` holds what was proved in its place |
| 24, every public function returns | Unresolved | none |

## The returned sources

`Cargo.toml`, `Cargo.lock`, `REQUIREMENTS.md` and `src/lib.rs` came back with the same sha256
as the files in `rust/core` that were sent. Aristotle
changed nothing, and its summary says so. There is no diff to show.

## Assumptions the result rests on

An assumption we had not stated is a finding. All of these are.

From the summary, for every proof:

1. The proofs are about a formal model of the code "for the release build on x86-64 Linux with
   panic = unwind". Aristotle's compiler is nightly-2026-05-01; the comparison of step 6 ran
   with 1.100.1.
2. "Every object occupies fewer than 2^56 bytes." In `median_spec` this is written out as a
   premise: the values take fewer than 2^56 bytes.
3. Each result "says what holds when a call returns; none of them proves that the call
   returns".

From reading the contracts (`spec/Contracts*.lean`, 55 of them):

4. Every contract asks that the arguments are valid values of their Rust types (a slice
   pointer that is a valid `&[Transfer]` and so on) and that the program's globals are placed
   as after startup. Safe Rust gives a caller no way to break this. I found no premise on the
   numbers beyond the bound, `u64` for times, and point 2.

Accepted in answers to Aristotle's four questions, all for the six closure-taking functions
called by outside code with a closure of its own (`verification/aristotle/run-0/questions.json` has each question and answer):

5. The standard slice iteration (`into_iter` and `next` on `&[T]`) behaves as documented.
6. The caller's build is a well-formed compilation.
7. The caller's build uses the same layouts and statically dispatched calls as this crate's.
8. Inside `net` and `destroyed_where`, the helpers `signed` and `is_destroy` behave as their
   verified contracts state.
9. Closures that change interior-mutable state stored inline in the closure are left out.

One more, in the properties table and in no question:

10. The closure's drop returns without panicking. `REQUIREMENTS.md` asks only that the closure
    returns and does not panic.

The answers to questions 2 and 3 were sent after their 15 minutes had passed. The summary
lists both assumptions as accepted, so the run did use them.

## Each proved part against REQUIREMENTS.md and Measures.lean

**Property 1.** `out_split_spec` says four things: each of the three functions meets its
contract (it does not unwind; when it returns, the value is a valid `u128` and, when the rows
are within the bound, it is the value of Aristotle's whole-number model), and the three models
satisfy `out_before a limit ts + out_from a limit ts = total_out a ts`.

- Against `REQUIREMENTS.md`: the same statement and the same hypothesis. It is weaker in one
  way: it holds when the three calls return, and that they return is not proved.
- Against `outBefore_add_outFrom` in `Measures.lean`: Aristotle's models in `spec/Model.lean`
  (`total`, `is_counted`, `is_out`, `out_before`, `out_from`, `total_out`) are written the same
  way as our `total`, `isCounted`, `isOut`, `outBefore`, `outFrom`, `totalOut`, with an address
  as a number where ours is any type. I compared them by reading. Nothing proves that the two
  sets of definitions are equal. The model equation has the bound as a premise it does not
  need; ours has none.

**Property 24, no panic, 49 functions.** `property24_no_panic_spec` is the conjunction of the
49 contracts, each of which shuts out unwinding on every input. Against `REQUIREMENTS.md`:
"none panics, none indexes out of range, none divides by zero, none overflows" is covered.
"Every public function returns" and "none loops without end" are not: see Unresolved.
Aristotle counts the 57 `pub fn` items; methods the compiler derives (`Clone`, `PartialEq`,
`Debug`) are outside.

**Property 24, exact within the bound, 51 functions.** `property24_exact_spec` is the
conjunction of the 51 contracts and 14 facts about the models. I read the value line of every
contract. Each ties the returned value to the model, with no condition for the functions that
cannot saturate and otherwise under the bound exactly as `REQUIREMENTS.md` states it:
`RowsWithinBound ts`, `RowsEventsWithinBound ts evs`, `WithinBound ws`, `part < 2^112 ∧ whole <
2^112` for `share`, `denominator ≤ 2^127` for `round_half_even`. The 14 facts are the ones the
requirement lists: the fallback arms of `to_signed`, `days_between`, `median`, `at_or_zero` and
`destroyed_where` are never taken, the sorted copy is a sorted reordering of the input, and
`round_half_even` rounds to nearest with ties to even. I found nothing weaker than the
requirement here, apart from points 1 to 3 above.

The models are Aristotle's own reading of the Rust. Where they differ in form from
`Measures.lean` they follow the port: a share in ten-thousandths, a median as twice its value,
`out_after_listing` as a signed subtraction, the freeze time as a fold. That the Rust agrees
with the engine and with `Measures.lean` on those is still the testing of step 6.

**Property 24, the six closure-taking functions.** Proved for no panic (all six) and for exact
results (`total`, `count_rows`, `net`, `destroyed_where`), under assumptions 5 to 10. No Lean
statement came back for these: the summary says "these six results have no Lean specification
file; they are described in prose in the properties table". There is nothing formal here to
read against the requirement. The crate's own calls of the six are inside the 51 contracts
above, with no such assumption.

## Refuted: `sum_nat` and `sum_int`, exact within the bound

The requirement, as I wrote it, says that within the bound no saturating operation reaches its
limit. For these two functions that is false: the bound limits the amounts of rows and events,
and it says nothing about what the closure returns.

Aristotle's program takes two wallets with no rows and no events (within the bound) and calls
`sum_nat(&ws, |_| u128::MAX)` and `sum_int(&ws, |_| i128::MAX)`. I read the program (it only
prints), copied it without a change into WSL, pointed its one dependency at `rust/core` of this
repository, and ran it with Rust 1.100.1:

    within_bound(ws) = true
    sum_nat(ws, |_| u128::MAX) = 340282366920938463463374607431768211455
    sum_nat result == u128::MAX (limit reached): true
    sum_int(ws, |_| i128::MAX) = 170141183460469231731687303715884105727
    sum_int result == i128::MAX (limit reached): true
    COUNTEREXAMPLE CONFIRMED

Against the engine there is nothing to run. `engine/metrics.py` has no function that sums a
caller's function over the wallets, and Python integers have no limit.

What this means:

- **The fault is in property 24 as I worded it, and the code is as designed.** The design page
  chose saturating sums so that no input can overflow.
- **No figure the crate computes is touched.** Every call of `sum_nat` and `sum_int` inside the
  crate passes a closure whose values are sums or counts over the wallet's own rows and events. Those
  callers (`entry_total_in`, `entry_balance_now` and the others) are among the 51 functions
  proved exact within the bound.
- **Properties 6 and 7 call `sum_nat` with a closure in their statements.** Their closures are
  bounded in the same way, so I expect them to hold, but that is for their own run to show.
- **Wording changed on 16 December 2026:** the second half of property 24 now assumes that,
  for `sum_nat(ws, f)`, the values `f(w)` over `ws` add up to less than `u128::MAX`, and for
  `sum_int(ws, f)`, every partial sum of the values `f(w)` stays strictly inside `i128`.

## Unresolved

- **Every public function returns.** Aristotle's method proves what holds when a call returns.
  Its documentation says the same of termination in general. No run will settle this part.
  The loops of the crate are `for` loops over slices and the insertion in `sorted_copy`; that
  they end is plain to read, and it stays an argument by reading.
- **No panic for `median` and `entry_median_days`.** These two allocate a copy. In Aristotle's
  model the allocator may refuse any request, and it could not state "except when memory runs
  out" formally. What `median_spec` and `entry_median_days_spec` do state: no undefined
  behaviour; the call returns the exact result or unwinds; with no values (no frozen wallet)
  it never unwinds. The summary adds, in words only, that the one step that can unwind is a
  failed allocation.

## Could the proofs be rebuilt here?

No. "The proof source is not included in the result archive" (Aristotle's documentation), and
the archive holds none: its Lean files contain definitions of statements and no theorem, no
axiom and no `sorry`. Each `..._spec` is a definition of type `Property`, a statement about
any model of the Rust semantics. That the crate's code meets these statements was checked on
Harmonic's side only. The evidence on this PC is the status Proved in the properties table.

`spec/BUILD.md` gives steps to check that the statements compile: Lean v4.34.0 with iris-lean,
Qq, batteries and Mathlib at fixed commits. That is a second Lean toolchain and a second
Mathlib beside ours (v4.36.0), several GB. I have not installed them. It would show that the
statements are well typed and would not rerun any proof.

## What I would change before another run

- Take the general closure case out of property 24. Three of the four questions and a share of
  the cost I cannot measure went on outside code calling six functions with its own closure.
  Nothing in this project does that.
- Fix the wording for `sum_nat` and `sum_int` as above (done).
- Move "every public function returns" out of the requirements sent to Aristotle and keep it
  as an argument by reading, said plainly in the report.
- One idea that costs no credits: `spec/Model.lean` is plain Lean over Mathlib. A file here
  could prove that its models equal the definitions of `Measures.lean` (where the forms differ,
  up to the port's encodings). The 23 theorems would then speak about the same functions
  Aristotle tied to the Rust, where today that link is by reading and by test.
