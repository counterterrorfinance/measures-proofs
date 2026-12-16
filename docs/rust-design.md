> Working record, written while the work was done (15 to 16 December 2026). Steps are those
> of the lab's work plan: step 3 compared Lean with the engine, step 4 built the upload guard,
> step 5 proved the theorems, step 6 ported to Rust, step 7 sent the Rust to Aristotle.
> "The owner" is the lab. The engine and the guard are not in this repository.

# Step 6. Design of the Rust port

Status: **approved on 15 December 2026, and built.** `docs/rust-port.md` has the
result and the places where the code differs from this page.

`rust/core` is a library crate with no dependencies, no `unsafe` (`#![forbid(unsafe_code)]`), no
floats, no I/O and no panic on any input. It holds one function per definition of
`Measures.lean`, same name in Rust spelling (`outBefore` becomes `out_before`). It names no
address, no label, no service and no asset by its real name.

## Types

| Lean | Rust | Note |
|---|---|---|
| `Asset` (3 values) | `enum Asset { Stable, Native, Spam }` | The two real names are replaced. Nothing else is renamed. |
| `Direction`, `Kind`, `Exclusion`, `EventName` | enums with the same values | |
| `Addr` (abstract) | `struct Addr(pub u32)` | A number the harness gives each address. Core never sees an address. |
| `Service` (abstract) | `struct Service(pub u32)` | The same, for labels. |
| amount, `ℕ` | `u128` | See the bound below. |
| time, `ℕ` (milliseconds) | `u64` | |
| balance and net, `ℤ` | `i128` | |
| `Finset Addr` (cluster) | `&[Addr]` | Membership by a scan. A repeated address changes nothing. |
| `labels : Addr -> Option Service` | `&[(Addr, Service)]` | The first pair for an address is its label. |
| `Transfer`, `Event`, `WalletInput`, `Flow`, `EntryFlow` | structs with the same fields | `WalletInput` borrows its rows and events as slices. |
| `WellFormed` (a proposition) | `fn well_formed(t) -> bool` | Used as a hypothesis in the requirements. |

## Amounts and sums: the bound

Lean adds whole numbers of any size. Rust cannot, so core states one bound and one check.

- **The bound.** Add up the amount of every row and the stated amount of every event passed to
  a function. That grand total must be **below 2^112** (about 5.19 x 10^33).
- **Why 2^112.** Every sum in core is then at most the grand total, so it fits `u128`. Every
  signed sum lies between minus twice and plus once the grand total, so it fits `i128`. A share
  multiplies a sum by 10,000 (below 2^14) and doubles a remainder: both stay below 2^127.
- **The check.** `within_bound(wallets) -> bool` adds the amounts with `checked_add` and answers
  false when the grand total reaches 2^112. The harness refuses a case that fails it.
- **Outside the bound.** Every addition, subtraction and multiplication in core is the
  saturating kind (`saturating_add` and so on). So no input can make core panic or wrap. Within
  the bound no sum ever saturates, and each result is the exact value.
- **For scale.** The largest amount in the step 3 cases is about 9.77 x 10^25. The whole supply
  of the stable asset is near 10^17 base units. A token with 18 decimals reaches 2^112 at about
  5 x 10^15 whole tokens in one input; such an input is refused and reported, never rounded.

## Shares, with no float

`share(part, whole) -> Option<u128>` returns the share **in ten-thousandths**: 2,500 means 0.2500.
It is absent when `whole` is 0. `round_half_even(numerator, denominator) -> u128` does the
rounding on whole numbers: quotient and remainder, then twice the remainder against the
denominator, a tie going to the even quotient. It returns 0 for a denominator of 0, so it cannot
divide by zero; `share` never calls it that way. This is the one function whose arguments differ
from Lean's, which takes a fraction. A share above 1 is possible, as in Lean, when the part
passes the whole.

## Days and the median, with no float

- `days_between(listing, freeze) -> i64`: the difference as `i128`, divided by 86,400,000 with
  `div_euclid`, which rounds down for a divisor above 0. No pair of `u64` times can overflow it.
- `median(values: &[i64]) -> Option<i128>` returns **twice the median**: twice the middle value,
  or the sum of the two middle values. It is absent for an empty list. It sorts a copy with a
  plain insertion sort written in core, then reads the middle with `get`, so no index can be out
  of range. The sum of two `i64` always fits `i128`.

## Absent values

`Option` exactly where Lean has `Option`: a counterparty, an exclusion, an event amount, the
freeze time, the balance at freeze, the destroyed amount, both shares, the day count, the median,
and the wallet and entry flows themselves. There is no sentinel value and no error type.

## Filters

`total`, `count_rows` and `net` take their filter as a closure, and `sum_nat` and `sum_int` take
the per wallet function as a closure, as in Lean. Loops are plain `for` loops over slices.

## What stays out of `rust/core`

- Tests. They live in `rust/harness`, so what goes out is code and `REQUIREMENTS.md` only.
- `rust/harness`: a second crate, never sent. It reads the step 3 case lines with a small JSON
  reader written in it (no dependency either, so cargo downloads nothing), turns addresses and
  services into numbers, and prints one line of figures per case.
- The comparison. The same cases as step 3 (15,000 cases and 15,000 single lines, well above the
  6,000 asked), Rust against the engine field by field, and Rust against Lean's own answers as a
  second tie. A mismatch stops the work. A wrong copy check like step 3's follows.

## Build

With Cargo, on Linux. The Rust version is pinned in `rust/rust-toolchain.toml`.

## What step 7a may change

I have not read Aristotle's documentation yet; that is step 7a. Three choices here are the most
likely to need a second look once I have: closures as filters (fallback: one plain loop per
measure), the `Vec` copy inside `median` (fallback: selection by counting, with no copy), and
`u128` with saturating arithmetic (fallback: `checked` arithmetic that returns an absent value).
Each fallback keeps the names and the results, and the comparison would be run again.
