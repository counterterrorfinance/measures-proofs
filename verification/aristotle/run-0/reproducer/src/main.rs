//! Property 24, second half, for `sum_nat` and `sum_int`.
//!
//! The input below is within the bound: two wallets with no rows and no events, so the sum of
//! all amounts is 0 < 2^112 and `within_bound` returns true. The closures return and do not
//! panic. The saturating addition inside `sum_nat` / `sum_int` still reaches its limit, so the
//! result differs from the same computation on whole numbers with no limit.

use measures_core::{sum_int, sum_nat, within_bound, WalletInput};

fn main() {
    let w = WalletInput { transfers: &[], listing: 0, events: &[] };
    let ws = [w, w];
    assert!(within_bound(&ws), "the input must be within the bound");

    // sum_nat: each closure value is u128::MAX = 2^128 - 1.
    let got = sum_nat(&ws, |_| u128::MAX);
    println!("within_bound(ws) = {}", within_bound(&ws));
    println!("sum_nat(ws, |_| u128::MAX) = {}", got);
    println!("exact sum on whole numbers = 2 * (2^128 - 1) = 2^129 - 2 = 680564733841876926926749214863536422910");
    println!("sum_nat result == u128::MAX (limit reached): {}", got == u128::MAX);

    // sum_int: each closure value is i128::MAX = 2^127 - 1.
    let got_i = sum_int(&ws, |_| i128::MAX);
    println!("sum_int(ws, |_| i128::MAX) = {}", got_i);
    println!("exact sum on whole numbers = 2 * (2^127 - 1) = 2^128 - 2 = 340282366920938463463374607431768211454");
    println!("sum_int result == i128::MAX (limit reached): {}", got_i == i128::MAX);

    let ok = got == u128::MAX && got_i == i128::MAX;
    println!("{}", if ok { "COUNTEREXAMPLE CONFIRMED" } else { "not reproduced" });
}
