//! Property 13: the input given in REQUIREMENTS.md, run through the unchanged crate.
//!
//! Cluster `[Addr(7)]`, cutoff 0, one wallet with listing time 0, no events and three rows,
//! all with wallet `Addr(0)`, asset `Asset::Stable`, kind `Kind::Transfer`, time 0 and no
//! exclusion: incoming from `Addr(5)` amount 1, incoming from `Addr(7)` amount 100, outgoing
//! to `Addr(6)` amount 101. Expected figures: 0, 1 and 101.

use measures_core::{
    entry_balance_now, entry_entered, entry_total_out, well_formed, within_bound, Addr, Asset,
    Direction, Kind, Transfer, WalletInput,
};

fn row(counterparty: u32, direction: Direction, amount: u128) -> Transfer {
    Transfer {
        wallet: Addr(0),
        asset: Asset::Stable,
        direction,
        counterparty: Some(Addr(counterparty)),
        amount,
        time: 0,
        kind: Kind::Transfer,
        excluded: None,
    }
}

fn main() {
    let rows = [
        row(5, Direction::Incoming, 1),
        row(7, Direction::Incoming, 100),
        row(6, Direction::Outgoing, 101),
    ];
    let ws = [WalletInput { transfers: &rows, listing: 0, events: &[] }];
    let cluster = [Addr(7)];
    let cutoff = 0;

    let bound = within_bound(&ws);
    let all_wf = rows.iter().all(well_formed);
    let balance = entry_balance_now(Asset::Stable, &ws, cutoff);
    let entered = entry_entered(Asset::Stable, &cluster, &ws);
    let out = entry_total_out(Asset::Stable, &cluster, &ws);

    println!("within_bound(ws) = {}", bound);
    println!("every row well_formed = {}", all_wf);
    println!("entry_balance_now(Stable, ws, 0) = {}", balance);
    println!("entry_entered(Stable, cluster, ws) = {}", entered);
    println!("entry_total_out(Stable, cluster, ws) = {}", out);

    let ok = bound && all_wf && balance == 0 && entered == 1 && out == 101 && 0 <= balance && entered < out;
    println!("{}", if ok { "INPUT CONFIRMED: 0 <= balance and entered < total_out" } else { "not reproduced" });
}
