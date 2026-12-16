//! Measures of one wallet and of a group of wallets (an entry).
//!
//! Everything here is a pure function on whole numbers. There is no float, no input or output,
//! no unsafe code and no dependency. No function panics, whatever it is given.
//!
//! Amounts are whole base units held as `u128`. Times are milliseconds held as `u64`.
//! Balances are `i128`. A share is returned in ten-thousandths (2500 means 0.2500). A median
//! is returned as twice its value, so it is always whole.
//!
//! The bound. Every addition, subtraction and multiplication below is the saturating kind, so
//! no input can overflow. Results are exact when the input is within the bound: the amounts of
//! all rows and the stated amounts of all events, added up, are below `BOUND` (2 to the power
//! 112). `within_bound` tests it. See REQUIREMENTS.md.

#![no_std]
#![forbid(unsafe_code)]
#![deny(clippy::arithmetic_side_effects)]
#![deny(clippy::indexing_slicing)]
#![deny(clippy::unwrap_used)]
#![deny(clippy::expect_used)]
#![deny(clippy::panic)]
#![deny(clippy::float_arithmetic)]
#![deny(clippy::as_conversions)]

extern crate alloc;

use alloc::vec::Vec;

// ---------------------------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------------------------

/// The three assets a row can be in. `Spam` is every token that is neither of the other two.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Asset {
    Stable,
    Native,
    Spam,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Direction {
    Incoming,
    Outgoing,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Kind {
    Transfer,
    Fee,
    Stake,
    Unstake,
    Reward,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Exclusion {
    Spam,
    ZeroValue,
    Lookalike,
}

/// An address, as a number. The caller chooses the numbers.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Addr(pub u32);

/// A service, as a number. The caller chooses the numbers.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Service(pub u32);

/// One row of a wallet's history. `counterparty` is absent for fees, stakes and rewards.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Transfer {
    pub wallet: Addr,
    pub asset: Asset,
    pub direction: Direction,
    pub counterparty: Option<Addr>,
    pub amount: u128,
    pub time: u64,
    pub kind: Kind,
    pub excluded: Option<Exclusion>,
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum EventName {
    Added,
    Removed,
    Destroyed,
}

/// One issuer event on a wallet: added to the list, removed from it, or funds destroyed.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Event {
    pub name: EventName,
    pub time: u64,
    pub amount: Option<u128>,
}

/// What the entry measures take for each wallet: its rows, its listing time and its events.
#[derive(Clone, Copy, Debug)]
pub struct WalletInput<'a> {
    pub transfers: &'a [Transfer],
    pub listing: u64,
    pub events: &'a [Event],
}

/// Milliseconds in a day.
pub const DAY_MS: u64 = 86_400_000;

/// The bound on the amounts of an input, added up: 2 to the power 112.
pub const BOUND: u128 = 5_192_296_858_534_827_628_530_496_329_220_096;

/// A share is counted in this many parts of one.
pub const SHARE_UNIT: u128 = 10_000;

// ---------------------------------------------------------------------------------------------
// Small helpers (not definitions of the specification)
// ---------------------------------------------------------------------------------------------

/// An amount as a signed number. An amount too large for `i128` gives the largest `i128`;
/// that cannot happen within the bound.
fn to_signed(x: u128) -> i128 {
    match i128::try_from(x) {
        Ok(v) => v,
        Err(_) => i128::MAX,
    }
}

fn contains(cluster: &[Addr], c: Addr) -> bool {
    for member in cluster {
        if *member == c {
            return true;
        }
    }
    false
}

/// True when the amounts of the rows and the stated amounts of the events of all the wallets,
/// added up, are below `BOUND`. This sum is made with checked additions, so it cannot overflow.
pub fn within_bound(ws: &[WalletInput<'_>]) -> bool {
    let mut sum: u128 = 0;
    for w in ws {
        for t in w.transfers {
            sum = match sum.checked_add(t.amount) {
                Some(s) => s,
                None => return false,
            };
        }
        for e in w.events {
            if let Some(m) = e.amount {
                sum = match sum.checked_add(m) {
                    Some(s) => s,
                    None => return false,
                };
            }
        }
    }
    sum < BOUND
}

// ---------------------------------------------------------------------------------------------
// Rows: filters and sums
// ---------------------------------------------------------------------------------------------

/// The sum of the amounts of the rows that satisfy `p`.
pub fn total<P: Fn(&Transfer) -> bool>(p: P, ts: &[Transfer]) -> u128 {
    let mut sum: u128 = 0;
    for t in ts {
        if p(t) {
            sum = sum.saturating_add(t.amount);
        }
    }
    sum
}

/// The number of rows that satisfy `p`.
pub fn count_rows<P: Fn(&Transfer) -> bool>(p: P, ts: &[Transfer]) -> u128 {
    let mut count: u128 = 0;
    for t in ts {
        if p(t) {
            count = count.saturating_add(1);
        }
    }
    count
}

/// The counterparty is a wallet of the cluster. A row with no counterparty is outside it.
pub fn in_cluster(cluster: &[Addr], t: &Transfer) -> bool {
    match t.counterparty {
        None => false,
        Some(c) => contains(cluster, c),
    }
}

pub fn is_in(t: &Transfer) -> bool {
    t.direction == Direction::Incoming
}

pub fn is_out(t: &Transfer) -> bool {
    t.direction == Direction::Outgoing
}

/// A counted row of asset `a`: kind transfer with no exclusion.
pub fn is_counted(a: Asset, t: &Transfer) -> bool {
    t.asset == a && t.kind == Kind::Transfer && t.excluded.is_none()
}

/// A row that brings value of asset `a` in: a reward, or a transfer in that is no spam.
pub fn is_entered(a: Asset, t: &Transfer) -> bool {
    t.asset == a
        && is_in(t)
        && t.asset != Asset::Spam
        && ((t.kind == Kind::Transfer && t.excluded != Some(Exclusion::Spam))
            || t.kind == Kind::Reward)
}

/// What one row adds to the balance of its asset, or takes from it. A stake or an unstake keeps
/// the native asset in the wallet, so it counts as 0.
pub fn signed(t: &Transfer) -> i128 {
    if t.asset == Asset::Native && (t.kind == Kind::Stake || t.kind == Kind::Unstake) {
        0
    } else if t.direction == Direction::Incoming {
        to_signed(t.amount)
    } else {
        to_signed(t.amount).saturating_neg()
    }
}

/// The signed sum of the rows of asset `a` that satisfy `p`.
pub fn net<P: Fn(&Transfer) -> bool>(a: Asset, p: P, ts: &[Transfer]) -> i128 {
    let mut sum: i128 = 0;
    for t in ts {
        if t.asset == a && p(t) {
            sum = sum.saturating_add(signed(t));
        }
    }
    sum
}

// ---------------------------------------------------------------------------------------------
// Issuer events
// ---------------------------------------------------------------------------------------------

pub fn is_added(e: &Event) -> bool {
    e.name == EventName::Added
}

/// A destroy event that states its amount.
pub fn is_destroy(e: &Event) -> bool {
    e.name == EventName::Destroyed && e.amount.is_some()
}

/// The freeze time: the earliest "added" event, if any.
pub fn freeze_time(evs: &[Event]) -> Option<u64> {
    let mut earliest: Option<u64> = None;
    for e in evs {
        if is_added(e) {
            earliest = match earliest {
                None => Some(e.time),
                Some(f) => {
                    if e.time < f {
                        Some(e.time)
                    } else {
                        Some(f)
                    }
                }
            };
        }
    }
    earliest
}

/// The amounts destroyed by the events whose time satisfies `p`.
pub fn destroyed_where<P: Fn(u64) -> bool>(p: P, evs: &[Event]) -> u128 {
    let mut sum: u128 = 0;
    for e in evs {
        if is_destroy(e) && p(e.time) {
            let amount = match e.amount {
                Some(m) => m,
                None => 0,
            };
            sum = sum.saturating_add(amount);
        }
    }
    sum
}

/// Destroyed strictly before `limit`.
pub fn destroyed_before(limit: u64, evs: &[Event]) -> u128 {
    destroyed_where(|t| t < limit, evs)
}

/// Destroyed up to and including the cutoff.
pub fn destroyed_up_to(cutoff: u64, evs: &[Event]) -> u128 {
    destroyed_where(|t| t <= cutoff, evs)
}

/// Destroyed funds lower the balance of the stable asset and no other.
pub fn lost_term(a: Asset, d: u128) -> i128 {
    if a == Asset::Stable {
        to_signed(d)
    } else {
        0
    }
}

// ---------------------------------------------------------------------------------------------
// Wallet measures
// ---------------------------------------------------------------------------------------------

pub fn total_in(a: Asset, ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_in(t), ts)
}

pub fn total_out(a: Asset, ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_out(t), ts)
}

/// Counted outflow strictly before `limit`.
pub fn out_before(a: Asset, limit: u64, ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_out(t) && t.time < limit, ts)
}

/// Counted outflow at `limit` or later. A time of exactly the limit counts as after it.
pub fn out_from(a: Asset, limit: u64, ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_out(t) && limit <= t.time, ts)
}

/// The outflow after listing as a subtraction: the total less the part before.
pub fn out_after_listing(a: Asset, listing: u64, ts: &[Transfer]) -> u128 {
    total_out(a, ts).saturating_sub(out_before(a, listing, ts))
}

pub fn in_after_listing(a: Asset, listing: u64, ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_in(t) && listing <= t.time, ts)
}

pub fn intra_in(a: Asset, cluster: &[Addr], ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_in(t) && in_cluster(cluster, t), ts)
}

pub fn intra_out(a: Asset, cluster: &[Addr], ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_out(t) && in_cluster(cluster, t), ts)
}

/// All value of the asset that entered the wallet: the denominator of every share.
pub fn entered(a: Asset, ts: &[Transfer]) -> u128 {
    total(|t| is_entered(a, t), ts)
}

/// The balance now: every row of the asset, less the funds destroyed up to the cutoff.
pub fn balance_now(a: Asset, ts: &[Transfer], evs: &[Event], cutoff: u64) -> i128 {
    net(a, |_| true, ts).saturating_sub(lost_term(a, destroyed_up_to(cutoff, evs)))
}

/// The balance just before `limit`: rows and destroy events strictly before it.
pub fn balance_at(a: Asset, limit: u64, ts: &[Transfer], evs: &[Event]) -> i128 {
    net(a, |t| t.time < limit, ts).saturating_sub(lost_term(a, destroyed_before(limit, evs)))
}

/// Whole days from the listing time to the freeze time, rounded down, negative when the freeze
/// is before the listing.
pub fn days_between(listing: u64, freeze: u64) -> i64 {
    let diff: i128 = i128::from(freeze).saturating_sub(i128::from(listing));
    let days: i128 = match diff.checked_div_euclid(i128::from(DAY_MS)) {
        Some(q) => q,
        None => 0,
    };
    match i64::try_from(days) {
        Ok(d) => d,
        Err(_) => 0,
    }
}

pub fn days_listing_to_freeze(listing: u64, evs: &[Event]) -> Option<i64> {
    match freeze_time(evs) {
        None => None,
        Some(f) => Some(days_between(listing, f)),
    }
}

// ---------------------------------------------------------------------------------------------
// Shares
// ---------------------------------------------------------------------------------------------

/// The fraction `numerator / denominator` rounded to the nearest whole number, a tie going to
/// the even one. Returns 0 for a denominator of 0.
pub fn round_half_even(numerator: u128, denominator: u128) -> u128 {
    let quotient: u128 = match numerator.checked_div(denominator) {
        Some(q) => q,
        None => return 0,
    };
    let remainder: u128 = match numerator.checked_rem(denominator) {
        Some(r) => r,
        None => return 0,
    };
    let twice: u128 = remainder.saturating_mul(2);
    if twice < denominator {
        quotient
    } else if denominator < twice {
        quotient.saturating_add(1)
    } else if quotient.checked_rem(2) == Some(0) {
        quotient
    } else {
        quotient.saturating_add(1)
    }
}

/// The share `part / whole` in ten-thousandths, rounded half to even. Absent when the whole
/// is 0.
pub fn share(part: u128, whole: u128) -> Option<u128> {
    if whole == 0 {
        None
    } else {
        Some(round_half_even(part.saturating_mul(SHARE_UNIT), whole))
    }
}

// ---------------------------------------------------------------------------------------------
// The flow record of a wallet
// ---------------------------------------------------------------------------------------------

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct Flow {
    pub total_in: u128,
    pub total_out: u128,
    pub balance_now: i128,
    pub balance_at_listing: i128,
    pub out_before_listing: u128,
    pub out_after_listing: u128,
    pub in_after_listing: u128,
    pub balance_at_freeze: Option<i128>,
    pub destroyed: Option<u128>,
    pub share_out_before_listing: Option<u128>,
    pub share_out_before_freeze: Option<u128>,
    pub intra_cluster_in: u128,
    pub intra_cluster_out: u128,
    pub transfers_in: u128,
    pub transfers_out: u128,
}

/// A wallet has a flow for an asset only when it has a row of it, or, for the stable asset, a
/// destroy event up to the cutoff.
pub fn has_flow(a: Asset, ts: &[Transfer], evs: &[Event], cutoff: u64) -> bool {
    for t in ts {
        if t.asset == a {
            return true;
        }
    }
    if a == Asset::Stable {
        for e in evs {
            if is_destroy(e) && e.time <= cutoff {
                return true;
            }
        }
    }
    false
}

pub fn flow_of(
    a: Asset,
    ts: &[Transfer],
    listing: u64,
    evs: &[Event],
    cluster: &[Addr],
    cutoff: u64,
) -> Flow {
    let freeze: Option<u64> = freeze_time(evs);
    Flow {
        total_in: total_in(a, ts),
        total_out: total_out(a, ts),
        balance_now: balance_now(a, ts, evs, cutoff),
        balance_at_listing: balance_at(a, listing, ts, evs),
        out_before_listing: out_before(a, listing, ts),
        out_after_listing: out_after_listing(a, listing, ts),
        in_after_listing: in_after_listing(a, listing, ts),
        balance_at_freeze: if a == Asset::Stable {
            match freeze {
                None => None,
                Some(f) => Some(balance_at(a, f, ts, evs)),
            }
        } else {
            None
        },
        destroyed: if a == Asset::Stable {
            Some(destroyed_up_to(cutoff, evs))
        } else {
            None
        },
        share_out_before_listing: share(out_before(a, listing, ts), entered(a, ts)),
        share_out_before_freeze: match freeze {
            None => None,
            Some(f) => share(out_before(a, f, ts), entered(a, ts)),
        },
        intra_cluster_in: intra_in(a, cluster, ts),
        intra_cluster_out: intra_out(a, cluster, ts),
        transfers_in: count_rows(|t| is_counted(a, t) && is_in(t), ts),
        transfers_out: count_rows(|t| is_counted(a, t) && is_out(t), ts),
    }
}

pub fn wallet_flow(
    a: Asset,
    ts: &[Transfer],
    listing: u64,
    evs: &[Event],
    cluster: &[Addr],
    cutoff: u64,
) -> Option<Flow> {
    if has_flow(a, ts, evs, cutoff) {
        Some(flow_of(a, ts, listing, evs, cluster, cutoff))
    } else {
        None
    }
}

/// Rows left out of the flows for one reason, whatever their asset.
pub fn excluded_count(x: Exclusion, ts: &[Transfer]) -> u128 {
    count_rows(|t| t.excluded == Some(x), ts)
}

// ---------------------------------------------------------------------------------------------
// Entry measures
//
// An entry is a list of wallets. Its flows are computed again from the rows, over the counted
// rows whose counterparty is outside the cluster. Each row is judged by its own wallet's
// listing time and freeze time.
// ---------------------------------------------------------------------------------------------

pub fn sum_nat<F: Fn(&WalletInput<'_>) -> u128>(ws: &[WalletInput<'_>], f: F) -> u128 {
    let mut sum: u128 = 0;
    for w in ws {
        sum = sum.saturating_add(f(w));
    }
    sum
}

pub fn sum_int<F: Fn(&WalletInput<'_>) -> i128>(ws: &[WalletInput<'_>], f: F) -> i128 {
    let mut sum: i128 = 0;
    for w in ws {
        sum = sum.saturating_add(f(w));
    }
    sum
}

pub fn entry_total_in(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| {
        total(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), w.transfers)
    })
}

pub fn entry_total_out(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| {
        total(|t| is_counted(a, t) && is_out(t) && !in_cluster(cluster, t), w.transfers)
    })
}

pub fn entry_out_before(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| {
        total(
            |t| is_counted(a, t) && is_out(t) && !in_cluster(cluster, t) && t.time < w.listing,
            w.transfers,
        )
    })
}

/// A wallet never frozen adds nothing to the outflow before freeze.
pub fn entry_out_before_freeze(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| match freeze_time(w.events) {
        None => 0,
        Some(f) => total(
            |t| is_counted(a, t) && is_out(t) && !in_cluster(cluster, t) && t.time < f,
            w.transfers,
        ),
    })
}

pub fn entry_in_after(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| {
        total(
            |t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t) && w.listing <= t.time,
            w.transfers,
        )
    })
}

/// The share denominator of an entry: what entered from outside the cluster. A reward has no
/// counterparty and counts.
pub fn entry_entered(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| total(|t| is_entered(a, t) && !in_cluster(cluster, t), w.transfers))
}

pub fn entry_balance_now(a: Asset, ws: &[WalletInput<'_>], cutoff: u64) -> i128 {
    sum_int(ws, |w| balance_now(a, w.transfers, w.events, cutoff))
}

pub fn any_frozen(ws: &[WalletInput<'_>]) -> bool {
    for w in ws {
        if freeze_time(w.events).is_some() {
            return true;
        }
    }
    false
}

#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub struct EntryFlow {
    pub total_in: u128,
    pub total_out: u128,
    pub balance_now: i128,
    pub balance_at_listing: i128,
    pub out_before_listing: u128,
    pub out_after_listing: u128,
    pub in_after_listing: u128,
    pub balance_at_freeze: Option<i128>,
    pub destroyed: Option<u128>,
    pub share_out_before_listing: Option<u128>,
    pub share_out_before_freeze: Option<u128>,
    pub intra_cluster_in: u128,
    pub intra_cluster_out: u128,
    pub transfers_in: u128,
    pub transfers_out: u128,
}

/// The entry flow of an asset. Balances and the parts inside the cluster are sums over the
/// wallets that have a flow of the asset; the rest is computed again from the rows. Absent when
/// no wallet has a flow of the asset.
pub fn entry_flow(
    a: Asset,
    ws: &[WalletInput<'_>],
    cluster: &[Addr],
    cutoff: u64,
) -> Option<EntryFlow> {
    let mut any_part: bool = false;
    let mut balance_now_sum: i128 = 0;
    let mut balance_at_listing_sum: i128 = 0;
    let mut frozen: Option<i128> = None;
    let mut lost: Option<u128> = None;
    let mut intra_in_sum: u128 = 0;
    let mut intra_out_sum: u128 = 0;
    for w in ws {
        if has_flow(a, w.transfers, w.events, cutoff) {
            any_part = true;
            balance_now_sum =
                balance_now_sum.saturating_add(balance_now(a, w.transfers, w.events, cutoff));
            balance_at_listing_sum = balance_at_listing_sum
                .saturating_add(balance_at(a, w.listing, w.transfers, w.events));
            intra_in_sum = intra_in_sum.saturating_add(intra_in(a, cluster, w.transfers));
            intra_out_sum = intra_out_sum.saturating_add(intra_out(a, cluster, w.transfers));
            if a == Asset::Stable {
                if let Some(f) = freeze_time(w.events) {
                    let at_freeze: i128 = balance_at(a, f, w.transfers, w.events);
                    frozen = match frozen {
                        None => Some(at_freeze),
                        Some(s) => Some(s.saturating_add(at_freeze)),
                    };
                }
                let destroyed: u128 = destroyed_up_to(cutoff, w.events);
                lost = match lost {
                    None => Some(destroyed),
                    Some(s) => Some(s.saturating_add(destroyed)),
                };
            }
        }
    }
    if !any_part {
        return None;
    }
    let out_total: u128 = entry_total_out(a, cluster, ws);
    let out_before_listing: u128 = entry_out_before(a, cluster, ws);
    let entered_outside: u128 = entry_entered(a, cluster, ws);
    Some(EntryFlow {
        total_in: entry_total_in(a, cluster, ws),
        total_out: out_total,
        balance_now: balance_now_sum,
        balance_at_listing: balance_at_listing_sum,
        out_before_listing,
        out_after_listing: out_total.saturating_sub(out_before_listing),
        in_after_listing: entry_in_after(a, cluster, ws),
        balance_at_freeze: frozen,
        destroyed: lost,
        share_out_before_listing: share(out_before_listing, entered_outside),
        share_out_before_freeze: if any_frozen(ws) {
            share(entry_out_before_freeze(a, cluster, ws), entered_outside)
        } else {
            None
        },
        intra_cluster_in: intra_in_sum,
        intra_cluster_out: intra_out_sum,
        transfers_in: sum_nat(ws, |w| {
            count_rows(|t| is_counted(a, t) && is_in(t) && !in_cluster(cluster, t), w.transfers)
        }),
        transfers_out: sum_nat(ws, |w| {
            count_rows(|t| is_counted(a, t) && is_out(t) && !in_cluster(cluster, t), w.transfers)
        }),
    })
}

// ---------------------------------------------------------------------------------------------
// Median of whole days
// ---------------------------------------------------------------------------------------------

/// A sorted copy, smallest first, by insertion. It uses no index, so it cannot go out of range.
fn sorted_copy(values: &[i64]) -> Vec<i64> {
    let mut sorted: Vec<i64> = Vec::new();
    for v in values {
        let mut next: Vec<i64> = Vec::new();
        let mut placed: bool = false;
        for x in sorted.iter() {
            if !placed && *v < *x {
                next.push(*v);
                placed = true;
            }
            next.push(*x);
        }
        if !placed {
            next.push(*v);
        }
        sorted = next;
    }
    sorted
}

/// The value at place `i` of a list, or 0 when the list is shorter.
fn at_or_zero(values: &[i64], i: usize) -> i128 {
    match values.get(i) {
        Some(v) => i128::from(*v),
        None => 0,
    }
}

/// Twice the median of a list of whole days: twice the middle value, or the sum of the two
/// middle values. Absent for an empty list.
pub fn median(values: &[i64]) -> Option<i128> {
    let sorted: Vec<i64> = sorted_copy(values);
    let n: usize = sorted.len();
    let half: usize = match n.checked_div(2) {
        Some(h) => h,
        None => 0,
    };
    if n == 0 {
        None
    } else if n.checked_rem(2) == Some(1) {
        Some(at_or_zero(&sorted, half).saturating_mul(2))
    } else {
        Some(at_or_zero(&sorted, half.saturating_sub(1)).saturating_add(at_or_zero(&sorted, half)))
    }
}

/// Twice the median of the day counts of the wallets that were frozen.
pub fn entry_median_days(ws: &[WalletInput<'_>]) -> Option<i128> {
    let mut days: Vec<i64> = Vec::new();
    for w in ws {
        if let Some(d) = days_listing_to_freeze(w.listing, w.events) {
            days.push(d);
        }
    }
    median(&days)
}

pub fn frozen_wallets(ws: &[WalletInput<'_>]) -> u128 {
    let mut count: u128 = 0;
    for w in ws {
        if freeze_time(w.events).is_some() {
            count = count.saturating_add(1);
        }
    }
    count
}

// ---------------------------------------------------------------------------------------------
// Cash-out
//
// `labels` gives the service an approved label names for an address: the first pair for an
// address is its label. Only the first hop counts. For an entry the same definitions apply to
// all its wallets' rows put together.
// ---------------------------------------------------------------------------------------------

pub fn label_of(labels: &[(Addr, Service)], t: &Transfer) -> Option<Service> {
    match t.counterparty {
        None => None,
        Some(c) => {
            for pair in labels {
                if pair.0 == c {
                    return Some(pair.1);
                }
            }
            None
        }
    }
}

/// Counted outflow of asset `a` to a counterparty outside the cluster.
pub fn outside_out(a: Asset, cluster: &[Addr], ts: &[Transfer]) -> u128 {
    total(|t| is_counted(a, t) && is_out(t) && !in_cluster(cluster, t), ts)
}

/// The amount of the cash-out item of one service and asset.
pub fn cash_out_amount(
    a: Asset,
    cluster: &[Addr],
    labels: &[(Addr, Service)],
    s: Service,
    ts: &[Transfer],
) -> u128 {
    total(
        |t| {
            is_counted(a, t)
                && is_out(t)
                && !in_cluster(cluster, t)
                && label_of(labels, t) == Some(s)
        },
        ts,
    )
}

/// The share of a cash-out item: its amount over all counted outflow outside the cluster.
pub fn cash_out_share(
    a: Asset,
    cluster: &[Addr],
    labels: &[(Addr, Service)],
    s: Service,
    ts: &[Transfer],
) -> Option<u128> {
    share(cash_out_amount(a, cluster, labels, s, ts), outside_out(a, cluster, ts))
}

// ---------------------------------------------------------------------------------------------
// The shape of a row
//
// The bounds on shares hold for rows shaped like this:
// - only rows of the spam asset are excluded as spam;
// - fees, stakes, unstakes and rewards are in the native asset and name no counterparty;
// - a row in is a transfer, a reward or an unstake.
// ---------------------------------------------------------------------------------------------

pub fn well_formed(t: &Transfer) -> bool {
    (t.excluded != Some(Exclusion::Spam) || t.asset == Asset::Spam)
        && (t.kind == Kind::Transfer || (t.asset == Asset::Native && t.counterparty.is_none()))
        && (t.direction != Direction::Incoming
            || t.kind == Kind::Transfer
            || t.kind == Kind::Reward
            || t.kind == Kind::Unstake)
}

/// Every transfer row of asset `a` paid in by a wallet of the cluster, exclusions included.
pub fn intra_in_all(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| {
        total(
            |t| t.asset == a && t.kind == Kind::Transfer && is_in(t) && in_cluster(cluster, t),
            w.transfers,
        )
    })
}

/// Every transfer row of asset `a` paid out to a wallet of the cluster, exclusions included.
pub fn intra_out_all(a: Asset, cluster: &[Addr], ws: &[WalletInput<'_>]) -> u128 {
    sum_nat(ws, |w| {
        total(
            |t| t.asset == a && t.kind == Kind::Transfer && is_out(t) && in_cluster(cluster, t),
            w.transfers,
        )
    })
}
