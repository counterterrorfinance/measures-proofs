//! Tests of the core crate. They live here so the core crate holds code only.
//!
//! Three kinds: fixed examples; the 25 properties of REQUIREMENTS.md tried on random cases; and
//! inputs far outside the bound, which must not panic. A passing test is evidence and no proof.

use measures_core::*;

// A small generator of random numbers, fixed seed, no dependency.
struct Rng(u64);

impl Rng {
    fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }
    fn below(&mut self, n: u64) -> u64 {
        self.next() % n
    }
    fn pick<T: Copy>(&mut self, items: &[T]) -> T {
        items[self.below(items.len() as u64) as usize]
    }
    fn shuffle<T>(&mut self, items: &mut [T]) {
        for i in (1..items.len()).rev() {
            let j = self.below(i as u64 + 1) as usize;
            items.swap(i, j);
        }
    }
}

const ASSETS: [Asset; 3] = [Asset::Stable, Asset::Native, Asset::Spam];
const CLUSTER: [Addr; 3] = [Addr(0), Addr(1), Addr(2)];
const SERVICES: [Service; 3] = [Service(1), Service(2), Service(3)];
const LABELS: [(Addr, Service); 4] =
    [(Addr(4), Service(1)), (Addr(5), Service(2)), (Addr(6), Service(2)), (Addr(1), Service(3))];

fn row(rng: &mut Rng, wallet: u32, big: bool) -> Transfer {
    let amount = if big { u128::from(rng.next()) << rng.below(40) } else { u128::from(rng.below(1000)) };
    Transfer {
        wallet: Addr(wallet),
        asset: rng.pick(&ASSETS),
        direction: rng.pick(&[Direction::Incoming, Direction::Outgoing]),
        counterparty: if rng.below(5) == 0 { None } else { Some(Addr(rng.below(8) as u32)) },
        amount,
        time: rng.below(12),
        kind: rng.pick(&[Kind::Transfer, Kind::Transfer, Kind::Transfer, Kind::Fee, Kind::Stake, Kind::Unstake, Kind::Reward]),
        excluded: rng.pick(&[None, None, None, Some(Exclusion::Spam), Some(Exclusion::ZeroValue), Some(Exclusion::Lookalike)]),
    }
}

/// The nearest well formed row: the three conditions of `well_formed`, enforced in turn.
fn shaped(mut t: Transfer) -> Transfer {
    if t.kind != Kind::Transfer {
        t.asset = Asset::Native;
        t.counterparty = None;
    }
    if t.direction == Direction::Incoming && (t.kind == Kind::Fee || t.kind == Kind::Stake) {
        t.kind = Kind::Reward;
    }
    if t.excluded == Some(Exclusion::Spam) && t.asset != Asset::Spam {
        t.excluded = None;
    }
    t
}

fn event(rng: &mut Rng, big: bool) -> Event {
    Event {
        name: rng.pick(&[EventName::Added, EventName::Removed, EventName::Destroyed]),
        time: rng.below(12),
        amount: if rng.below(3) == 0 {
            None
        } else if big {
            Some(u128::from(rng.next()) << rng.below(40))
        } else {
            Some(u128::from(rng.below(500)))
        },
    }
}

struct Owned {
    transfers: Vec<Transfer>,
    listing: u64,
    events: Vec<Event>,
}

fn wallets(rng: &mut Rng, well: bool, big: bool) -> Vec<Owned> {
    (0..1 + rng.below(4) as u32)
        .map(|w| Owned {
            transfers: (0..rng.below(9))
                .map(|_| {
                    let t = row(rng, w, big);
                    if well {
                        shaped(t)
                    } else {
                        t
                    }
                })
                .collect(),
            listing: rng.below(12),
            events: (0..rng.below(4)).map(|_| event(rng, big)).collect(),
        })
        .collect()
}

fn inputs(ws: &[Owned]) -> Vec<WalletInput<'_>> {
    ws.iter().map(|w| WalletInput { transfers: &w.transfers, listing: w.listing, events: &w.events }).collect()
}

// Fixed examples

#[test]
fn the_constants() {
    assert_eq!(BOUND, 1u128 << 112);
    assert_eq!(DAY_MS, 24 * 60 * 60 * 1000);
    assert_eq!(SHARE_UNIT, 10_000);
    assert!(BOUND.checked_mul(SHARE_UNIT).unwrap() < 1u128 << 127);
}

#[test]
fn rounding_half_to_even() {
    assert_eq!(round_half_even(1, 2), 0);
    assert_eq!(round_half_even(3, 2), 2);
    assert_eq!(round_half_even(5, 2), 2);
    assert_eq!(round_half_even(7, 2), 4);
    assert_eq!(round_half_even(7, 3), 2);
    assert_eq!(round_half_even(8, 3), 3);
    assert_eq!(round_half_even(0, 5), 0);
    assert_eq!(round_half_even(9, 0), 0);
    assert_eq!(share(1, 3), Some(3333));
    assert_eq!(share(2, 3), Some(6667));
    assert_eq!(share(1, 8), Some(1250));
    assert_eq!(share(1, 32), Some(312)); // 312.5, a tie, to the even side
    assert_eq!(share(3, 32), Some(938)); // 937.5, a tie, to the even side
    assert_eq!(share(5, 5), Some(10_000));
    assert_eq!(share(7, 5), Some(14_000));
    assert_eq!(share(0, 9), Some(0));
    assert_eq!(share(4, 0), None);
}

#[test]
fn days_round_down() {
    assert_eq!(days_between(0, 0), 0);
    assert_eq!(days_between(0, DAY_MS - 1), 0);
    assert_eq!(days_between(0, DAY_MS), 1);
    assert_eq!(days_between(1, 0), -1);
    assert_eq!(days_between(DAY_MS, 0), -1);
    assert_eq!(days_between(DAY_MS + 1, 0), -2);
    assert_eq!(days_between(0, u64::MAX), (u64::MAX / DAY_MS) as i64);
    assert_eq!(days_between(u64::MAX, 0), -((u64::MAX / DAY_MS) as i64) - 1);
}

#[test]
fn median_is_twice_the_middle() {
    assert_eq!(median(&[]), None);
    assert_eq!(median(&[3]), Some(6));
    assert_eq!(median(&[2, 1]), Some(3));
    assert_eq!(median(&[5, 1, 3]), Some(6));
    assert_eq!(median(&[4, -1, 9, 2]), Some(6));
    assert_eq!(median(&[i64::MAX, i64::MAX]), Some(2 * i128::from(i64::MAX)));
    assert_eq!(median(&[i64::MIN]), Some(2 * i128::from(i64::MIN)));
}

#[test]
fn the_witness_of_property_13() {
    let t = |direction, counterparty, amount| Transfer {
        wallet: Addr(0),
        asset: Asset::Stable,
        direction,
        counterparty: Some(Addr(counterparty)),
        amount,
        time: 0,
        kind: Kind::Transfer,
        excluded: None,
    };
    let rows = [t(Direction::Incoming, 5, 1), t(Direction::Incoming, 7, 100), t(Direction::Outgoing, 6, 101)];
    let ws = [WalletInput { transfers: &rows, listing: 0, events: &[] }];
    let cluster = [Addr(7)];
    assert!(rows.iter().all(well_formed));
    assert!(within_bound(&ws));
    assert_eq!(entry_balance_now(Asset::Stable, &ws, 0), 0);
    assert_eq!(entry_entered(Asset::Stable, &cluster, &ws), 1);
    assert_eq!(entry_total_out(Asset::Stable, &cluster, &ws), 101);
}

#[test]
fn the_first_label_of_an_address_wins() {
    let t = |counterparty| Transfer {
        wallet: Addr(0),
        asset: Asset::Stable,
        direction: Direction::Outgoing,
        counterparty,
        amount: 7,
        time: 0,
        kind: Kind::Transfer,
        excluded: None,
    };
    let labels = [(Addr(4), Service(1)), (Addr(5), Service(2)), (Addr(4), Service(3))];
    assert_eq!(label_of(&labels, &t(Some(Addr(4)))), Some(Service(1)));
    assert_eq!(label_of(&labels, &t(Some(Addr(5)))), Some(Service(2)));
    assert_eq!(label_of(&labels, &t(Some(Addr(6)))), None);
    assert_eq!(label_of(&labels, &t(None)), None);
    let rows = [t(Some(Addr(4)))];
    assert_eq!(cash_out_amount(Asset::Stable, &[], &labels, Service(1), &rows), 7);
    assert_eq!(cash_out_amount(Asset::Stable, &[], &labels, Service(3), &rows), 0);
}

// The properties, on random cases

fn perm_rows(rng: &mut Rng, ws: &[Owned]) -> Vec<Owned> {
    ws.iter()
        .map(|w| {
            let (mut transfers, mut events) = (w.transfers.clone(), w.events.clone());
            rng.shuffle(&mut transfers);
            rng.shuffle(&mut events);
            Owned { transfers, listing: w.listing, events }
        })
        .collect()
}

#[test]
fn the_properties_hold_on_random_cases() {
    let mut rng = Rng(0x9E37_79B9_7F4A_7C15);
    let (mut wallet_bound_tried, mut entry_bound_tried) = (0, 0);
    for round in 0..6000 {
        let well = round % 2 == 0;
        let owned = wallets(&mut rng, well, round % 7 == 0);
        let ws = inputs(&owned);
        assert!(within_bound(&ws));
        let cutoff = rng.below(14);
        let limit = rng.below(14);
        for a in ASSETS {
            // Entry properties.
            assert_eq!(
                entry_total_in(a, &CLUSTER, &ws) + sum_nat(&ws, |w| intra_in(a, &CLUSTER, w.transfers)),
                sum_nat(&ws, |w| total_in(a, w.transfers)),
                "6"
            );
            assert_eq!(
                entry_total_out(a, &CLUSTER, &ws) + sum_nat(&ws, |w| intra_out(a, &CLUSTER, w.transfers)),
                sum_nat(&ws, |w| total_out(a, w.transfers)),
                "7"
            );
            assert!(entry_out_before(a, &CLUSTER, &ws) <= entry_total_out(a, &CLUSTER, &ws), "11");
            assert!(entry_out_before_freeze(a, &CLUSTER, &ws) <= entry_total_out(a, &CLUSTER, &ws), "12");
            let all_well = owned.iter().all(|w| w.transfers.iter().all(well_formed));
            if a != Asset::Spam
                && all_well
                && intra_in_all(a, &CLUSTER, &ws) <= intra_out_all(a, &CLUSTER, &ws)
                && entry_balance_now(a, &ws, cutoff) >= 0
            {
                entry_bound_tried += 1;
                assert!(entry_total_out(a, &CLUSTER, &ws) <= entry_entered(a, &CLUSTER, &ws), "10");
            }
            // Order: the wallets, and the rows and events inside each wallet.
            let mut moved = perm_rows(&mut rng, &owned);
            rng.shuffle(&mut moved);
            let ws2 = inputs(&moved);
            assert_eq!(entry_flow(a, &ws, &CLUSTER, cutoff), entry_flow(a, &ws2, &CLUSTER, cutoff), "16 and 25");
            assert_eq!(entry_median_days(&ws), entry_median_days(&ws2), "25");

            for (w, m) in owned.iter().zip(perm_rows(&mut rng, &owned).iter()) {
                let (ts, evs) = (&w.transfers[..], &w.events[..]);
                assert_eq!(out_before(a, limit, ts) + out_from(a, limit, ts), total_out(a, ts), "1");
                assert_eq!(out_after_listing(a, limit, ts), out_from(a, limit, ts), "2");
                if limit <= cutoff {
                    assert_eq!(
                        balance_now(a, ts, evs, cutoff),
                        balance_at(a, limit, ts, evs) + net(a, |t| limit <= t.time, ts)
                            - lost_term(a, destroyed_where(|t| limit <= t && t <= cutoff, evs)),
                        "3"
                    );
                }
                assert_eq!(
                    total_in(a, ts),
                    intra_in(a, &CLUSTER, ts)
                        + total(|t| is_counted(a, t) && is_in(t) && !in_cluster(&CLUSTER, t), ts),
                    "4"
                );
                assert_eq!(total_out(a, ts), intra_out(a, &CLUSTER, ts) + outside_out(a, &CLUSTER, ts), "5");
                assert!(out_before(a, limit, ts) <= total_out(a, ts), "9");
                if a != Asset::Spam && ts.iter().all(well_formed) && balance_now(a, ts, evs, cutoff) >= 0 {
                    wallet_bound_tried += 1;
                    assert!(total_out(a, ts) <= entered(a, ts), "8");
                }
                assert_eq!(
                    wallet_flow(a, ts, w.listing, evs, &CLUSTER, cutoff),
                    wallet_flow(a, &m.transfers, w.listing, &m.events, &CLUSTER, cutoff),
                    "15"
                );
                let paid: u128 = SERVICES.iter().map(|s| cash_out_amount(a, &CLUSTER, &LABELS, *s, ts)).sum();
                assert!(paid <= outside_out(a, &CLUSTER, ts), "18");
                for s in SERVICES {
                    assert_eq!(
                        cash_out_share(a, &CLUSTER, &LABELS, s, ts),
                        cash_out_share(a, &CLUSTER, &LABELS, s, &m.transfers),
                        "25"
                    );
                }
            }
        }
        for (w, m) in owned.iter().zip(perm_rows(&mut rng, &owned).iter()) {
            for x in [Exclusion::Spam, Exclusion::ZeroValue, Exclusion::Lookalike] {
                assert_eq!(excluded_count(x, &w.transfers), excluded_count(x, &m.transfers), "17");
            }
        }
    }
    // The two bounds must have been tried often, or the test shows nothing about them.
    assert!(wallet_bound_tried > 5000, "wallet bound tried {wallet_bound_tried} times");
    assert!(entry_bound_tried > 1000, "entry bound tried {entry_bound_tried} times");
}

#[test]
fn share_days_and_median_properties() {
    let mut rng = Rng(0xD1B5_4A32_D192_ED03);
    for _ in 0..20_000 {
        // 14: a share of a part within its whole.
        let whole = 1 + u128::from(rng.next()) % [3, 7, 32, 20_000, 1 << 40, 1 << 62][rng.below(6) as usize];
        let part = u128::from(rng.next()) % (whole + 1);
        let n = share(part, whole).unwrap();
        assert!(n <= SHARE_UNIT);
        assert!(2 * (n * whole).abs_diff(SHARE_UNIT * part) <= whole);
        // 19 and 20: the day count.
        let (listing, freeze) = (rng.next() >> rng.below(40), rng.next() >> rng.below(40));
        let d = i128::from(days_between(listing, freeze));
        let diff = i128::from(freeze) - i128::from(listing);
        assert_eq!(d < 0, freeze < listing);
        assert!(d * i128::from(DAY_MS) <= diff && diff < (d + 1) * i128::from(DAY_MS));
        // 21, 22 and 23: the median.
        let xs: Vec<i64> = (0..rng.below(9)).map(|_| rng.below(60) as i64 - 10).collect();
        let mut ys = xs.clone();
        rng.shuffle(&mut ys);
        assert_eq!(median(&xs), median(&ys));
        match median(&xs) {
            None => assert!(xs.is_empty()),
            Some(m) => {
                assert!(!xs.is_empty());
                if xs.len() % 2 == 1 {
                    assert_eq!(m % 2, 0);
                }
                assert!(xs.iter().any(|x| 2 * i128::from(*x) <= m));
                assert!(xs.iter().any(|y| m <= 2 * i128::from(*y)));
            }
        }
    }
}

// Far outside the bound: nothing may panic

#[test]
fn nothing_panics_outside_the_bound() {
    let mut rng = Rng(0xA076_1D64_78BD_642F);
    let extremes = [0u128, 1, u128::MAX, u128::MAX - 1, 1 << 127, (1 << 127) - 1, BOUND, BOUND - 1];
    let times = [0u64, 1, u64::MAX, u64::MAX - 1];
    for round in 0..2000 {
        let mut owned = wallets(&mut rng, false, true);
        for w in owned.iter_mut() {
            w.listing = rng.pick(&times);
            for t in w.transfers.iter_mut() {
                t.amount = rng.pick(&extremes);
                t.time = rng.pick(&times);
            }
            for e in w.events.iter_mut() {
                e.amount = Some(rng.pick(&extremes));
                e.time = rng.pick(&times);
            }
        }
        let ws = inputs(&owned);
        let cutoff = rng.pick(&times);
        let _ = within_bound(&ws);
        for a in ASSETS {
            let _ = entry_flow(a, &ws, &CLUSTER, cutoff);
            let _ = (entry_balance_now(a, &ws, cutoff), entry_out_before_freeze(a, &CLUSTER, &ws));
            let _ = (intra_in_all(a, &CLUSTER, &ws), intra_out_all(a, &CLUSTER, &ws));
            for w in &owned {
                let _ = wallet_flow(a, &w.transfers, w.listing, &w.events, &CLUSTER, cutoff);
                let _ = (out_from(a, cutoff, &w.transfers), outside_out(a, &CLUSTER, &w.transfers));
                for s in SERVICES {
                    let _ = cash_out_share(a, &CLUSTER, &LABELS, s, &w.transfers);
                }
            }
        }
        let _ = (entry_median_days(&ws), frozen_wallets(&ws), any_frozen(&ws));
        let _ = share(rng.pick(&extremes), rng.pick(&extremes));
        let _ = round_half_even(rng.pick(&extremes), rng.pick(&extremes));
        let _ = days_between(rng.pick(&times), rng.pick(&times));
        if round == 0 {
            assert!(!within_bound(&[WalletInput {
                transfers: &[Transfer {
                    wallet: Addr(0),
                    asset: Asset::Stable,
                    direction: Direction::Incoming,
                    counterparty: None,
                    amount: BOUND,
                    time: 0,
                    kind: Kind::Transfer,
                    excluded: None
                }],
                listing: 0,
                events: &[]
            }]));
        }
    }
    let _ = median(&[i64::MIN, i64::MAX, i64::MIN, i64::MAX]);
}

// The printing of the harness

#[test]
fn fractions_are_printed_in_lowest_terms() {
    assert_eq!(crate::share_text(2500), "\"1/4\"");
    assert_eq!(crate::share_text(0), "\"0/1\"");
    assert_eq!(crate::share_text(10_000), "\"1/1\"");
    assert_eq!(crate::share_text(3333), "\"3333/10000\"");
    assert_eq!(crate::share_text(14_000), "\"7/5\"");
    assert_eq!(crate::median_text(6), "\"3/1\"");
    assert_eq!(crate::median_text(3), "\"3/2\"");
    assert_eq!(crate::median_text(-5), "\"-5/2\"");
    assert_eq!(crate::median_text(-4), "\"-2/1\"");
    assert_eq!(crate::median_text(0), "\"0/1\"");
}
