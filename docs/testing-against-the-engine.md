> Working record, written while the work was done (15 to 16 December 2026). Steps are those
> of the lab's work plan: step 3 compared Lean with the engine, step 4 built the upload guard,
> step 5 proved the theorems, step 6 ported to Rust, step 7 sent the Rust to Aristotle.
> "The owner" is the lab. The engine and the guard are not in this repository.

# Step 3: Lean against the engine, case by case

Run on 15 December 2026, against the engine at commit `e98e4db` (the lab's measurement code for
method 1.1.0, kept private).

## Result

No mismatch. The Lean definitions in `Measures.lean` gave the engine's figures on every one of
15,000 cases and 15,000 single-definition lines: 3,712,121 values compared, 0 different.

- 2,321,853 values were set against the engine itself.
- 1,390,268 values were set against the Python mirror, for the definitions the engine does not
  print.
- The comparison was itself checked in two ways, and passed both: it noticed every one of
  196,010 deliberate changes to Lean's answers, and it caught every one of 33 wrong copies of
  the specification.

One finding, at the end: the two generators never put a row at the exact listing
time, so the statement tests do not try the rule "a time of exactly L counts as after L".

## What was run

**The program.** `CaseFigures.lean`, target `casefigures` in the Lake project. It reads cases
as JSON lines and prints every figure as JSON. It defines no measure: every number it prints is
the value of a definition in the namespace `Measures`, called by its full name. What it adds is
reading and printing. A share and a median are printed as exact fractions.

It was run twice on the same 30,000 lines, as a native program (11.5 seconds) and in Lean's
interpreter (69 seconds). The two answer files are the same, byte for byte, and both give 0
mismatches.

**The cases.** 15,000, in four families, all from `ledger_case` and `raw_case` of
`test_statements.py`, half from each generator:

| Family | Cases | What it is |
| --- | --- | --- |
| The statement tests | 6,000 | The same cases as `test_statements.py`, seed 20261215 |
| Second seed | 6,000 | Fresh cases, seed 20261216 |
| Boundaries | 2,000 | Generated cases (seed 20261219) moved onto the boundaries: a listing time equal to the time of one of the wallet's own rows or events, a cutoff equal to such a time, and in 4 of 10 a label on a wallet of the cluster |
| Large amounts | 1,000 | Generated cases (seed 20261218) with every amount multiplied by a large factor, up to 10 to the power 20. The largest amount is 97,687,651,136,355,160,706,000,000 |

Together: 33,602 wallets, 210,311 rows, 27,603 events.

Names became numbers for Lean: W0 to W9 are 0 to 9, X0 to X9 are 100 to 109, and the services
S1 to S3 are 1 to 3.

**Single-definition lines.** 5,000 each for `share`, `median` and `daysBetween`, seed 20261217.
Of the share lines, 569 are exact ties at the fourth place, and some have a part above the
whole.

## What was compared

Against the engine (`metrics.wallet`, `metrics.entry`, `metrics.cash_out`, `metrics.median`,
`metrics._share`):

| Figures | Values compared | Of them present | Of them not zero |
| --- | --- | --- | --- |
| Wallet flows, both assets, all 15 fields | 801,980 | 658,225 | 258,462 |
| Entry flows, both assets, all 15 fields | 415,490 | 353,492 | 161,019 |
| Wallet cash-out: amount, share and transfers for each service | 613,438 | 613,003 | 226,378 |
| Entry cash-out: the same | 277,935 | 277,586 | 112,847 |
| The three excluded counts | 100,806 | 100,806 | 37,742 |
| Days from listing to freeze | 33,602 | 9,678 | 8,001 |
| Freeze time, to the second | 33,602 | 9,678 | 9,678 |
| Entry median | 15,000 | 7,745 | 6,464 |
| Frozen wallets | 15,000 | 15,000 | 7,745 |
| `share` alone | 5,000 | 4,530 | 3,956 |
| `median` alone | 5,000 | 4,496 | 4,493 |
| `daysBetween` alone | 5,000 | 5,000 | 4,527 |

"Present" means the engine gave a value and no null. A flow the engine does not print counts
as one compared value: Lean must give none too.

How each kind of value was compared:

- Whole numbers: equal, and of the same type.
- A share: Lean's exact fraction, converted to a float, equals the engine's float, and the
  fraction is a whole number of ten-thousandths.
- The median: Lean's fraction equals the engine's number, and the engine's number is an int
  exactly when the fraction is whole.
- A null on one side needs a null on the other.
- `metrics.cash_out` and `metrics.median` were also called alone, and gave what
  `metrics.wallet` and `metrics.entry` hold.

Against the mirror (`spec_mirror.py`), for what the engine does not print:

| Definitions | Values compared |
| --- | --- |
| `entered`, `outFrom` at the listing, `outsideOut`, `hasFlow`, for USDT, TRX and SPAM | 403,224 |
| `entryEntered`, `entryOutBeforeFreeze`, `entryBalanceNow`, `intraInAll`, `intraOutAll`, for the three assets | 225,000 |
| The wallet flow and the entry flow of the SPAM asset, all 15 fields | 388,228 |
| The cash-out share of every service, also where the engine prints no item | 291,612 |
| `freezeTime`, to the millisecond | 33,602 |
| `WellFormed` over a wallet's rows | 33,602 |
| `anyFrozen` | 15,000 |

## What the cases tried

Counted in Lean's answers of the run of record:

- 52,484 wallet flows and 27,535 entry flows.
- 9,678 day counts: 4,906 negative, 1,677 zero.
- 7,745 entry medians: 730 end in one half, 4,038 are negative.
- 76,271 shares in flows: 15,901 strictly between 0 and 1, 1,531 exactly 1, 1,784 above 1.
- 17,761 flows with a negative balance (from the raw cases).
- 14,954 flows with a balance at freeze, 3,485 with destroyed funds.
- 16,537 cash-out items, 784 of them with no share because the outflow outside the cluster is 0.
- 12,579 wallets whose rows are not well formed, 21,023 whose rows are.
- 3,363 rows at the exact listing time, all in the boundary family.

## The comparison checked against itself

**Changed answers.** For 2,000 of the lines, each value in Lean's answer was changed in turn
(a number raised by 1, a null made 0, a fraction raised by 1) and compared again. 196,010
changes were tried and all 196,010 were noticed.

**Wrong specifications.** `checks/lean_mutants.py` made 33 copies of `Measures.lean`, each
with one definition changed, built each in a scratch folder inside WSL, and ran the same
program on 8,000 cases (the 6,000 of the tests and the 2,000 boundary cases) and 6,000
single-definition lines. The unchanged copy gave no difference. All 33 changed copies were
caught. The repository's `Measures.lean` was only read.

| # | The change | Values that differed | First seen in |
| --- | --- | --- | --- |
| 1 | `outBefore` counts a row at the limit itself | 1,724 | wallet out before listing |
| 2 | `outFrom` leaves out a row at the limit itself | 560 | out from listing (mirror) |
| 3 | `inAfterListing` leaves out a row at the listing time | 1,070 | wallet in after listing |
| 4 | `balanceAt` counts a row at the limit itself | 4,183 | balance at listing |
| 5 | `destroyedBefore` counts an event at the limit itself | 110 | balance at listing |
| 6 | `destroyedUpTo` leaves out an event at the cutoff | 95 | balance now, destroyed |
| 7 | `entered` leaves out rewards | 12,126 | entered (mirror), shares |
| 8 | `entered` leaves out every excluded row | 9,493 | entered (mirror), shares |
| 9 | `entered` counts rows of the SPAM asset | 7,632 | SPAM flow (mirror) |
| 10 | An unstake changes the balance | 13,100 | balance now |
| 11 | A row with no counterparty is inside the cluster | 23,372 | entry entered, cash-out |
| 12 | A destroy event with no amount counts as one | 178 | which flows exist |
| 13 | The freeze time is the latest added event | 5,528 | freeze time |
| 14 | Destroyed funds lower the TRX balance and leave USDT alone | 8,281 | balance now |
| 15 | Days are rounded toward zero | 5,729 | wallet days, entry median |
| 16 | A tie in rounding goes down | 131 | `share` alone |
| 17 | A tie in rounding goes to the odd number | 258 | `share` alone |
| 18 | A share is rounded to 3 places | 12,914 | shares |
| 19 | A destroy event alone gives a TRX flow and no USDT flow | 1,511 | which flows exist |
| 20 | Every asset has a balance at freeze | 7,087 | balance at freeze |
| 21 | Every asset has a destroyed figure | 21,407 | destroyed |
| 22 | The three excluded counts are one count | 30,782 | excluded counts |
| 23 | A counted row may be an excluded one | 93,492 | transfers in and out |
| 24 | Entry out before listing counts a row at the listing time | 790 | entry out before listing |
| 25 | Entry out before freeze counts a row at the freeze time | 172 | entry share before freeze |
| 26 | Entry in after listing leaves out a row at the listing time | 698 | entry in after listing |
| 27 | Entry entered counts what came from the cluster | 10,434 | entry entered, entry shares |
| 28 | Entry share before freeze is given when no wallet was frozen | 4,872 | entry share before freeze |
| 29 | Entry balance at freeze is never absent | 16,435 | entry balance at freeze |
| 30 | The median skips the sort | 1,252 | `median` alone |
| 31 | The median of an even count is the lower middle value | 1,505 | `median` alone, entry median |
| 32 | Outside out counts what went to the cluster | 32,276 | cash-out shares |
| 33 | Cash-out counts a labelled wallet of the cluster | 1,097 | cash-out amounts |

## Finding: the listing boundary in the statement tests

In the 6,000 cases of `test_statements.py`, and in the 6,000 of the second seed, no row has
the exact listing time: 0 of 168,434 rows. The generators draw the listing time from a range of
more than a day, in milliseconds, so a hit is almost impossible. No generated case labels a
wallet of the cluster either.

So five of the wrong copies above pass unseen when the boundary family is left out. I ran ten
of them against the 6,000 cases of the tests alone:

| # | The change | Against the generators alone |
| --- | --- | --- |
| 1 | `outBefore` counts a row at the limit itself | caught, at the freeze time only |
| 2 | `outFrom` leaves out a row at the limit itself | not caught |
| 3 | `inAfterListing` leaves out a row at the listing time | not caught |
| 4 | `balanceAt` counts a row at the limit itself | caught, at the freeze time only |
| 5 | `destroyedBefore` counts an event at the limit itself | caught, in 1 case |
| 6 | `destroyedUpTo` leaves out an event at the cutoff | caught, in 2 cases |
| 24 | Entry out before listing counts a row at the listing time | not caught |
| 25 | Entry out before freeze counts a row at the freeze time | caught |
| 26 | Entry in after listing leaves out a row at the listing time | not caught |
| 33 | Cash-out counts a labelled wallet of the cluster | not caught |

What this means:

- For step 3 the gap is closed: the boundary family has 3,363 rows at the exact listing time
  and 828 cases with a label inside the cluster, Lean and the engine agree on all of them, and
  all 33 wrong copies are caught.
- `test_statements.py` (the lab's statement tests, kept with the engine) itself still has the
  gap. Adding a boundary family there, like `edged` in the comparison script, would close it.

## What this does not show

- It is a test. It shows agreement on these cases and proves nothing for all inputs. The
  proofs of step 5 are about the Lean definitions; this step is what ties those definitions to
  the engine.
- The definitions the engine does not print were set against the mirror only. The mirror was
  written by hand to follow `Measures.lean`, and the statement tests tie it to the engine for
  the printed figures.
- Freeze time is set against the engine to the second, since the engine prints it so. The
  millisecond value is set against the mirror. Days from listing to freeze are set against the
  engine and depend on the exact freeze time.
- The number of transfers of a cash-out item is no definition of the specification. The
  program counts it with the predicate of `cashOutAmount`, so that the comparison can tell when
  the engine prints an item.
- Inputs outside the types of the specification were not tried, because Lean cannot hold them:
  an asset other than USDT, TRX and SPAM, a kind of row or an exclusion outside the lists, a
  negative amount, an event name outside the three. The engine accepts some of these.
- What `Measures.lean` leaves out on purpose is not covered: the window and first block of a
  wallet, the float a share is written as, withheld assets.
- The error `metrics.entry` raises when a row belongs to a wallet missing from the cluster has
  no counterpart in the specification. No case here triggers it.
- The reading and printing code in `CaseFigures.lean` and the comparison script are mine and
  are not proved. An error there would have shown as a mismatch, or was open to the two checks
  above.

## Files of the run of record

| File | sha256 |
| --- | --- |
| `Measures.lean` | `3fd3d42a13fae6be4c8d51cf65a712d6a6ae5ad34cf96abafc0cafe832fbdd25` |
| `CaseFigures.lean` | `a669f1451dfe6da69bc6744a9e85fdc850e206455172db68facf3ccf17b0181d` |
| `checks/out/cases.jsonl` (30,000 lines) | `8e1a612051a1c76c21990cde79080f8fb31d1b7de81c1f3e33ff83c67e783be8` |
| `checks/out/figures-native.jsonl` | `3c032b21f2a98a7c3d1996cd84ac87186d48eb57b0e14d29843bb9787c3dcad6` |
