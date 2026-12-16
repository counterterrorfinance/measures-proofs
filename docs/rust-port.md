> Working record, written while the work was done (15 to 16 December 2026). Steps are those
> of the lab's work plan: step 3 compared Lean with the engine, step 4 built the upload guard,
> step 5 proved the theorems, step 6 ported to Rust, step 7 sent the Rust to Aristotle.
> "The owner" is the lab. The engine and the guard are not in this repository.

# Step 6. The Rust port

Built on 15 December 2026, on Fable 5.2 at high effort, on branch `rust`, against the engine at
commit `e98e4db`. Nothing was sent anywhere. Nothing was written in the engine.

## Result

The Rust core gives the engine's figures and Lean's figures on every case tried.

- **Against the engine and the mirror:** 15,000 cases and 15,000 single lines, the same lines
  as step 3 (same file digest). 3,712,121 values compared, 0 different. 0 lines refused.
- **Against Lean:** the Lean program of step 3, built from the proved `Measures.lean`, ran on
  the same lines. 3,721,982 values compared with Rust's, 0 different.
- **Close to the bound:** 1,800 more cases with amounts multiplied until their sum is just below
  the bound, and 2,000 single shares just below it. 455,499 values compared with the engine and
  the mirror, 456,796 with Lean, 0 different. 200 cases pushed just over the bound: the harness
  refused exactly those 200.
- **The comparison checked against itself:** it noticed every one of 196,010 changes made to
  Rust's answers, and it caught 41 of 42 wrong copies of the Rust core. The one it could not catch is caught
  by a harness test.
- **The guard of step 4** passes all 4 files of `rust/core`, after one refusal that was right
  (below).

## What was built

| Path | What it is | Sent? |
| --- | --- | --- |
| `rust/core/src/lib.rs` | The measures: 57 public functions, 864 lines. | Only this folder may be sent |
| `rust/core/REQUIREMENTS.md` | 25 properties in plain words. | |
| `rust/core/Cargo.toml`, `Cargo.lock` | The crate, with an empty list of dependencies. | |
| `rust/harness` | Reads the case lines, prints every figure, holds the tests. | Never |
| `rust/rust-toolchain.toml` | Pins Rust 1.100.1. | Never |
| `checks/rust_vs_engine.py`, `checks/rust_mutants.py` | The comparison and its check. | Never |
| `tools/check_core.py`, `tools/wsl_cargo.sh` | A text check of the core, and the build wrapper. | Never |

**One function per definition.** A script matched the 67 declarations above the Theorems
section of `Measures.lean` against the Rust items by name (`outBefore` to `out_before`,
`dayMs` to `DAY_MS`): every one has its Rust item. Five Rust functions have no Lean
definition: `within_bound` (the test of the bound) and four private helpers (`to_signed`,
`contains`, `sorted_copy`, `at_or_zero`).

**What the core may not do, and how that was checked.**

| Promise | Check |
| --- | --- |
| No unsafe code | `#![forbid(unsafe_code)]`: the compiler refuses any |
| No input or output, no standard library | `#![no_std]`: the compiler gives the crate no file, clock, print or network call. The one thing used beyond the language core is `Vec`, in the median |
| No dependency | `Cargo.toml` lists none; `Cargo.lock` holds the crate alone; no crate was downloaded |
| No float, no cast, no bare `+ - * / %`, no index, no unwrap, no panic, no `loop` or `while`, no recursion | `tools/check_core.py` reads the code with comments taken out: 0 found. Its tests (`tools/test_check_core.py`) add 22 forbidden lines one at a time, a function that calls itself, a dependency and a missing `no_std` line: each is noticed. It is a text check, no proof |
| No panic on any input | A harness test calls every measure on 2,000 random inputs with amounts and times at the limits of their types (0, 1, the largest value, the bound): no panic. The tests also pass in the checked build, where Rust stops on any overflow |

**The harness tests.** 10 tests, all pass, in the checked build and the optimised one: fixed
examples of rounding, days and the median; the witness of property 13; properties 1 to 12, 15
to 18 and 25 on 6,000 random cases (the wallet bound tried more than 5,000 times, the entry
bound more than 1,000); properties 14 and 19 to 23 on 20,000 random values; the inputs outside
the bound; the first label rule; the printing of fractions.

## The comparison

`checks/rust_vs_engine.py` uses the code of step 3 for everything but the program it runs: the
same generators and seeds, the same expected values from the engine and the mirror, the same
field by field comparer and the same rules for a share and a median.

Rust returns a share in ten-thousandths and a median as twice its value. The harness prints
both as exact fractions in lowest terms, as Lean does (2500 becomes "1/4"), so one comparer
serves both and the Rust answers can be set against Lean's value by value.

| | Count |
| --- | --- |
| Cases | 15,000, with 33,602 wallets, 210,311 rows and 27,603 events |
| Rows at the exact listing time | 3,363 |
| Single lines | 5,000 shares, 5,000 medians, 5,000 day counts |
| Values compared with the engine | 2,321,853 |
| Values compared with the mirror | 1,390,268 |
| Values compared with Lean | 3,721,982 |
| Different | 0 |
| Largest amount in a case | about 9.8 x 10^25 |
| Largest sum of amounts in a case | about 1.8 x 10^26 |
| The bound | about 5.2 x 10^33 |

## Close to the bound

This is the one place where the Rust differs in kind from the engine and from Lean: it holds
an amount in 128 bits, and they have no limit. The cases above stay far below the bound, so a
second file was made for it (`checks/out/rust-bound-cases.jsonl`, seed 20261220).

- 2,000 cases from the two generators. For each, every amount is multiplied by the largest
  whole number that keeps the sum of the case below 2 to the power 112. The closest case is 1
  below the bound.
- One case in ten is multiplied by one more than that, which puts its sum at the bound or over
  it. The harness must refuse those and no others: it refused 200, exactly the 200.
- 2,000 single shares with a whole within 2 to the power 111 of the bound, most of them within
  a million of it, and a part up to the bound.

| | Count |
| --- | --- |
| Cases below the bound | 1,800 |
| Single shares below it | 2,000 |
| Values compared with the engine and the mirror | 455,499 |
| Values compared with Lean | 456,796 |
| Different | 0 |
| Cases over the bound, all refused | 200 |

## The comparison checked against itself

**Changes to the answers.** Each value of 2,000 Rust answers was changed in turn: 196,010
changes, all noticed.

**Wrong copies of the core.** `checks/rust_mutants.py` makes 42 copies of `lib.rs`, each with one
function changed, builds the harness on each in a build folder of its own, and runs the
comparison on 8,500 cases and 6,000 single lines. Changes 1 to 33 are the 33 tried on
`Measures.lean` in step 3, in Rust spelling. Changes 34 to 42 are ones only a version on
bounded numbers, or this port, can have.

The unchanged file gives no difference. 41 of the 42 changed copies are caught.

The one not caught is number 41: a later label for the same address wins over the first. The
case lines give each address one label at most, as the engine's table does, so no line can
show it. The script lists it as expected and says why. A harness test,
`the_first_label_of_an_address_wins`, tries that rule directly: it passes on the core and
fails on that wrong copy (I ran both).

| No. | The change | Outcome | Values that differ | Lines |
| --- | --- | --- | --- | --- |
| 0 | the file unchanged | no difference | 0 | 0 |
| 1 | out_before counts a row at the limit itself | caught | 1,729 | 606 |
| 2 | out_from leaves out a row at the limit itself | caught | 560 | 482 |
| 3 | in_after_listing leaves out a row at the listing time | caught | 1,070 | 787 |
| 4 | balance_at counts a row at the limit itself | caught | 4,199 | 1,490 |
| 5 | destroyed_before counts an event at the limit itself | caught | 110 | 55 |
| 6 | destroyed_up_to leaves out an event at the cutoff | caught | 95 | 19 |
| 7 | entered leaves out rewards | caught | 12,927 | 3,522 |
| 8 | entered leaves out every excluded row | caught | 10,102 | 2,755 |
| 9 | entered counts rows of the spam asset | caught | 8,081 | 1,740 |
| 10 | an unstake changes the balance | caught | 13,973 | 3,176 |
| 11 | a row with no counterparty is inside the cluster | caught | 24,691 | 4,601 |
| 12 | a destroy event with no amount counts as one | caught | 188 | 79 |
| 13 | the freeze time is the latest added event | caught | 5,866 | 1,075 |
| 14 | destroyed funds lower the native balance and leave the stable one alone | caught | 8,847 | 1,166 |
| 15 | days are rounded toward zero | caught | 6,026 | 3,363 |
| 16 | a tie in rounding goes down | caught | 135 | 124 |
| 17 | a tie in rounding goes to the odd number | caught | 268 | 243 |
| 18 | a share is rounded to 3 places | caught | 13,762 | 3,729 |
| 19 | a destroy event alone gives a native flow and no stable flow | caught | 1,596 | 383 |
| 20 | every asset has a balance at freeze | caught | 7,490 | 3,940 |
| 21 | every asset has a destroyed figure | caught | 22,745 | 7,940 |
| 22 | the three excluded counts are one count | caught | 32,681 | 7,527 |
| 23 | a counted row may be an excluded one | caught | 99,343 | 7,153 |
| 24 | entry out before listing counts a row at the listing time | caught | 790 | 274 |
| 25 | entry out before freeze counts a row at the freeze time | caught | 176 | 86 |
| 26 | entry in after listing leaves out a row at the listing time | caught | 698 | 609 |
| 27 | entry entered counts what came from the cluster | caught | 11,108 | 4,865 |
| 28 | entry share before freeze is given when no wallet was frozen | caught | 5,192 | 3,267 |
| 29 | entry balance at freeze is never absent | caught | 17,464 | 8,172 |
| 30 | the median skips the sort | caught | 1,255 | 1,255 |
| 31 | the median of an even count is the lower middle value | caught | 1,545 | 1,545 |
| 32 | outside_out counts what went to the cluster | caught | 34,397 | 4,494 |
| 33 | cash-out counts a labelled wallet of the cluster | caught | 1,097 | 249 |
| 34 | the share uses only the low 64 bits of the part | caught | 1,011 | 167 |
| 35 | a sum of amounts stops at 2 to the power 64 | caught | 6,966 | 287 |
| 36 | the bound is 2 to the power 64 | caught | 306 | 306 |
| 37 | an entry flow is given when no wallet has a flow of the asset | caught | 4,264 | 3,153 |
| 38 | frozen_wallets counts every wallet | caught | 7,111 | 7,111 |
| 39 | net counts rows of every asset | caught | 115,372 | 8,006 |
| 40 | a row out adds to the balance | caught | 76,174 | 7,243 |
| 41 | the first label of an address loses to a later one | no difference | 0 | 0 |
| 42 | an entry sums the destroyed funds of the frozen wallets only | caught | 555 | 555 |

## The requirements file

`rust/core/REQUIREMENTS.md` states 25 properties. Properties 1 to 23 are the 23 theorems of
`Measures.lean` in the same order, each with the Rust functions it is about and its
hypotheses. Properties 24 and 25 are the two the step asks for. The file names no asset, no
lab, no engine and no tracker, since it is sent to an outside service.

Four things in it differ from a word for word copy of the Lean statements. Each was a choice
for the owner before anything was sent.

1. **Every property about sums has the hypothesis "within the bound".** Lean adds numbers of
   any size, so its theorems need none. Properties 17 and 19 to 23 need none in Rust either.
2. **Property 22 says more than theorem 22.** The theorem says twice the median is whole. In
   Rust that is true by the type of the result, so it would ask for nothing. The property
   states what the result is: absent for an empty list, otherwise twice the middle value of
   the sorted values, or the sum of the two middle values.
3. **Property 14 is stated on whole numbers:** the result `n` is at most 10000 and
   `2 * |n * whole - 10000 * part| <= whole`. That is theorem 14 multiplied through.
4. **Property 25 says more than theorems 15 to 17.** It also asks that the flow of an entry
   stays the same when rows are reordered inside a wallet. No Lean theorem states that today
   (the open question of a 24th statement, from step 5).

Property 24 names the branches that exist only so the code cannot panic, and states which can
never be taken. One can: `round_half_even` with a denominator of 0 returns 0. `share` never
calls it that way.

## Where the code differs from the design page

- **`#![no_std]`.** The page promised no input or output. The crate now cannot have any: it is
  built without the standard library, and takes only `Vec` from `alloc`. If Aristotle cannot
  read a crate built this way, removing two lines undoes it with no other change.
- **The flow of an entry is one loop over the wallets.** Lean builds lists of the wallets that
  have a flow and sums them. The Rust keeps running sums. The figures are the same on every
  case.
- **More cases than promised:** the family close to the bound.

## What I could not do or could not check

- **No proof.** Everything above is testing. That the Rust satisfies the 25 properties for
  every input is what step 7 asks Aristotle to prove.
- **Clippy is not installed,** so the lints named at the top of `lib.rs` are enforced by no
  tool. `tools/check_core.py` is a text check in their place.
- **I do not know yet what Aristotle accepts.** Closures, `no_std` with `alloc`, and the `Vec`
  in the median may need the fallbacks of the design page. Step 7a reads its documentation
  first.
- **Labels.** The lines give each address one label at most, as the engine's table does, so
  the comparison cannot tell which of two labels for one address wins. One harness test tries
  that rule, on one example.
- **Times.** The cases use times up to about 10^12 milliseconds. Times near the largest
  `u64` are tried by the harness tests only, since the engine prints a freeze time as a date
  and cannot print one that far out.
- **Amounts over the bound** are refused by the harness. What the core returns for them is
  tested only for "no panic", never for a value.
- **Memory.** `median` copies its input. A machine with no memory left stops the program; no
  test tries that.
- **The requirements file is my reading of the theorems in plain words.** Nobody else has
  read it against `Measures.lean` yet. Step 7d does that for each property Aristotle returns.

## To run it again

    cd rust/harness && cargo test --release

The comparison with the engine needs the engine, which is not in this repository.
