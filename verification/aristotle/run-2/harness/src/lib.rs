//! Calls of the closure-taking functions of `measures_core` with exactly the closures written
//! in properties 3, 4, 6 and 7 of REQUIREMENTS.md, through the crate's unchanged public API.

use measures_core::{
    destroyed_where, in_cluster, intra_in, intra_out, is_counted, is_in, net, sum_nat, total,
    total_in, total_out, Addr, Asset, Event, Transfer, WalletInput,
};

/// Property 3: `net(a, |t| listing <= t.time, ts)`.
pub fn p3_net_from(a: Asset, listing: u64, ts: &[Transfer]) -> i128 {
    net(a, |t| listing <= t.time, ts)
}

/// Property 3: `destroyed_where(|t| listing <= t && t <= cutoff, evs)`.
pub fn p3_destroyed_between(listing: u64, cutoff: u64, evs: &[Event]) -> u128 {
    destroyed_where(|t| listing <= t && t <= cutoff, evs)
}

/// Property 4: `total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)`.
pub fn p4_total_in_outside(a: Asset, cluster: &[Addr], ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), ts)
}

/// Property 6: `sum_nat(ws, |w| intra_in(a, cluster, w.transfers))`.
pub fn p6_sum_intra_in(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| intra_in(a, cluster, w.transfers))
}

/// Property 6: `sum_nat(ws, |w| total_in(a, w.transfers))`.
pub fn p6_sum_total_in(a: Asset, ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| total_in(a, w.transfers))
}

/// Property 7: `sum_nat(ws, |w| intra_out(a, cluster, w.transfers))`.
pub fn p7_sum_intra_out(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| intra_out(a, cluster, w.transfers))
}

/// Property 7: `sum_nat(ws, |w| total_out(a, w.transfers))`.
pub fn p7_sum_total_out(a: Asset, ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| total_out(a, w.transfers))
}
