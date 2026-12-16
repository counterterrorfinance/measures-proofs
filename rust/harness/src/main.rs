//! The figures of a case, from the Rust core.
//!
//! This program reads the same JSON lines as the Lean program of step 3 (CaseFigures.lean) and
//! prints the same answers, so the two can be set side by side and both against the engine.
//! It defines no measure: every number it prints is the value of a function of `measures_core`.
//! What it adds is reading and printing, and nothing else. It is never sent anywhere.
//!
//! Addresses and services are numbers in the lines. The asset names of the lines are turned
//! into the neutral names of the core here: the core itself knows no real name.
//!
//! A share is printed as an exact fraction in lowest terms, like Lean prints it: the core
//! gives ten-thousandths, and 2500 becomes "1/4". A median is printed the same way from twice
//! its value.

mod json;
#[cfg(test)]
mod tests;

use json::Json;
use measures_core as mc;
use mc::{Addr, Asset, Service};
use std::io::Write;

struct Wallet {
    transfers: Vec<mc::Transfer>,
    listing: u64,
    events: Vec<mc::Event>,
}

struct Case {
    id: u64,
    cutoff: u64,
    cluster: Vec<Addr>,
    labels: Vec<(Addr, Service)>,
    services: Vec<Service>,
    wallets: Vec<Wallet>,
}

// Reading

fn asset(s: &str) -> Result<Asset, String> {
    match s {
        "USDT" => Ok(Asset::Stable),
        "TRX" => Ok(Asset::Native),
        "SPAM" => Ok(Asset::Spam),
        _ => Err(format!("unknown asset {s}")),
    }
}

fn opt<T>(j: &Json, f: impl Fn(&Json) -> Result<T, String>) -> Result<Option<T>, String> {
    if j.is_null() {
        Ok(None)
    } else {
        f(j).map(Some)
    }
}

fn transfer(j: &Json) -> Result<mc::Transfer, String> {
    Ok(mc::Transfer {
        wallet: Addr(j.field("w")?.number()?),
        asset: asset(j.field("a")?.text()?)?,
        direction: match j.field("d")?.text()? {
            "in" => mc::Direction::Incoming,
            "out" => mc::Direction::Outgoing,
            s => return Err(format!("unknown direction {s}")),
        },
        counterparty: opt(j.field("c")?, |v| v.number().map(Addr))?,
        amount: j.field("m")?.number()?,
        time: j.field("t")?.number()?,
        kind: match j.field("k")?.text()? {
            "transfer" => mc::Kind::Transfer,
            "fee" => mc::Kind::Fee,
            "stake" => mc::Kind::Stake,
            "unstake" => mc::Kind::Unstake,
            "reward" => mc::Kind::Reward,
            s => return Err(format!("unknown kind of row {s}")),
        },
        excluded: opt(j.field("x")?, |v| match v.text()? {
            "spam" => Ok(mc::Exclusion::Spam),
            "zero_value" => Ok(mc::Exclusion::ZeroValue),
            "lookalike" => Ok(mc::Exclusion::Lookalike),
            s => Err(format!("unknown exclusion {s}")),
        })?,
    })
}

fn event(j: &Json) -> Result<mc::Event, String> {
    Ok(mc::Event {
        name: match j.field("n")?.text()? {
            "AddedBlackList" => mc::EventName::Added,
            "RemovedBlackList" => mc::EventName::Removed,
            "DestroyedBlackFunds" => mc::EventName::Destroyed,
            s => return Err(format!("unknown event {s}")),
        },
        time: j.field("t")?.number()?,
        amount: opt(j.field("m")?, |v| v.number())?,
    })
}

fn case(j: &Json) -> Result<Case, String> {
    let list = |key: &str| j.field(key).and_then(|v| v.items());
    Ok(Case {
        id: j.field("id")?.number()?,
        cutoff: j.field("cutoff")?.number()?,
        cluster: list("cluster")?.iter().map(|v| v.number().map(Addr)).collect::<Result<_, _>>()?,
        labels: list("labels")?
            .iter()
            .map(|pair| match pair.items()? {
                [a, s] => Ok((Addr(a.number()?), Service(s.number()?))),
                _ => Err("a label is a pair of an address and a service".to_string()),
            })
            .collect::<Result<_, _>>()?,
        services: list("services")?
            .iter()
            .map(|v| v.number().map(Service))
            .collect::<Result<_, _>>()?,
        wallets: list("wallets")?
            .iter()
            .map(|w| {
                Ok(Wallet {
                    transfers: w.field("rows")?.items()?.iter().map(transfer).collect::<Result<_, _>>()?,
                    listing: w.field("listing")?.number()?,
                    events: w.field("events")?.items()?.iter().map(event).collect::<Result<_, _>>()?,
                })
            })
            .collect::<Result<_, String>>()?,
    })
}

// Printing

fn gcd(a: u128, b: u128) -> u128 {
    if b == 0 {
        a
    } else {
        gcd(b, a % b)
    }
}

/// Ten-thousandths as a fraction in lowest terms.
pub fn share_text(n: u128) -> String {
    let g = gcd(n, mc::SHARE_UNIT);
    format!("\"{}/{}\"", n / g, mc::SHARE_UNIT / g)
}

/// Twice a median as a fraction in lowest terms.
pub fn median_text(twice: i128) -> String {
    if twice % 2 == 0 {
        format!("\"{}/1\"", twice / 2)
    } else {
        format!("\"{twice}/2\"")
    }
}

fn or_null<T>(o: Option<T>, f: impl Fn(T) -> String) -> String {
    match o {
        None => "null".to_string(),
        Some(v) => f(v),
    }
}

macro_rules! flow_text {
    ($f:expr) => {
        format!(
            concat!(
                "{{\"total_in\":{},\"total_out\":{},\"balance_now\":{},\"balance_at_listing\":{},",
                "\"out_before_listing\":{},\"out_after_listing\":{},\"in_after_listing\":{},",
                "\"balance_at_freeze\":{},\"destroyed\":{},\"share_out_before_listing\":{},",
                "\"share_out_before_freeze\":{},\"intra_cluster_in\":{},\"intra_cluster_out\":{},",
                "\"transfers_in\":{},\"transfers_out\":{}}}"
            ),
            $f.total_in,
            $f.total_out,
            $f.balance_now,
            $f.balance_at_listing,
            $f.out_before_listing,
            $f.out_after_listing,
            $f.in_after_listing,
            or_null($f.balance_at_freeze, |v| v.to_string()),
            or_null($f.destroyed, |v| v.to_string()),
            or_null($f.share_out_before_listing, share_text),
            or_null($f.share_out_before_freeze, share_text),
            $f.intra_cluster_in,
            $f.intra_cluster_out,
            $f.transfers_in,
            $f.transfers_out
        )
    };
}

const COUNTED: [(Asset, &str); 2] = [(Asset::Stable, "USDT"), (Asset::Native, "TRX")];
const EVERY: [(Asset, &str); 3] =
    [(Asset::Stable, "USDT"), (Asset::Native, "TRX"), (Asset::Spam, "SPAM")];

fn by_name(assets: &[(Asset, &str)], f: impl Fn(Asset) -> String) -> String {
    let parts: Vec<String> = assets.iter().map(|(a, name)| format!("\"{name}\":{}", f(*a))).collect();
    format!("{{{}}}", parts.join(","))
}

fn cash_out_text(c: &Case, a: Asset, ts: &[mc::Transfer]) -> String {
    let items: Vec<String> = c
        .services
        .iter()
        .map(|s| {
            format!(
                "{{\"service\":{},\"amount\":{},\"share\":{},\"transfers\":{}}}",
                s.0,
                mc::cash_out_amount(a, &c.cluster, &c.labels, *s, ts),
                or_null(mc::cash_out_share(a, &c.cluster, &c.labels, *s, ts), share_text),
                mc::count_rows(
                    |t| {
                        mc::is_counted(a, t)
                            && mc::is_out(t)
                            && !mc::in_cluster(&c.cluster, t)
                            && mc::label_of(&c.labels, t) == Some(*s)
                    },
                    ts
                )
            )
        })
        .collect();
    format!("[{}]", items.join(","))
}

fn wallet_text(c: &Case, w: &Wallet) -> String {
    let ts = &w.transfers[..];
    let evs = &w.events[..];
    let flow = |a: Asset| {
        or_null(mc::wallet_flow(a, ts, w.listing, evs, &c.cluster, c.cutoff), |f| flow_text!(f))
    };
    format!(
        concat!(
            "{{\"flows\":{},\"freeze_time\":{},\"days\":{},",
            "\"excluded\":{{\"spam\":{},\"zero_value\":{},\"lookalike\":{}}},",
            "\"cash_out\":{},",
            "\"aux\":{{\"well_formed\":{},\"flow_spam\":{},\"by_asset\":{}}}}}"
        ),
        by_name(&COUNTED, flow),
        or_null(mc::freeze_time(evs), |v| v.to_string()),
        or_null(mc::days_listing_to_freeze(w.listing, evs), |v| v.to_string()),
        mc::excluded_count(mc::Exclusion::Spam, ts),
        mc::excluded_count(mc::Exclusion::ZeroValue, ts),
        mc::excluded_count(mc::Exclusion::Lookalike, ts),
        by_name(&COUNTED, |a| cash_out_text(c, a, ts)),
        ts.iter().all(mc::well_formed),
        flow(Asset::Spam),
        by_name(&EVERY, |a| format!(
            "{{\"has_flow\":{},\"entered\":{},\"out_from_listing\":{},\"outside_out\":{}}}",
            mc::has_flow(a, ts, evs, c.cutoff),
            mc::entered(a, ts),
            mc::out_from(a, w.listing, ts),
            mc::outside_out(a, &c.cluster, ts)
        ))
    )
}

fn entry_text(c: &Case, ws: &[mc::WalletInput<'_>]) -> String {
    let every: Vec<mc::Transfer> = c.wallets.iter().flat_map(|w| w.transfers.iter().copied()).collect();
    let flow =
        |a: Asset| or_null(mc::entry_flow(a, ws, &c.cluster, c.cutoff), |f| flow_text!(f));
    format!(
        concat!(
            "{{\"flows\":{},\"median\":{},\"frozen_wallets\":{},\"cash_out\":{},",
            "\"aux\":{{\"any_frozen\":{},\"flow_spam\":{},\"by_asset\":{}}}}}"
        ),
        by_name(&COUNTED, flow),
        or_null(mc::entry_median_days(ws), median_text),
        mc::frozen_wallets(ws),
        by_name(&COUNTED, |a| cash_out_text(c, a, &every)),
        mc::any_frozen(ws),
        flow(Asset::Spam),
        by_name(&EVERY, |a| format!(
            concat!(
                "{{\"entry_entered\":{},\"entry_out_before_freeze\":{},\"entry_balance_now\":{},",
                "\"intra_in_all\":{},\"intra_out_all\":{}}}"
            ),
            mc::entry_entered(a, &c.cluster, ws),
            mc::entry_out_before_freeze(a, &c.cluster, ws),
            mc::entry_balance_now(a, ws, c.cutoff),
            mc::intra_in_all(a, &c.cluster, ws),
            mc::intra_out_all(a, &c.cluster, ws)
        ))
    )
}

/// The answer to one line, and whether the line was refused for being outside the bound.
pub fn answer(line: &str) -> Result<(String, bool), String> {
    let j = json::parse(line)?;
    let id: u64 = j.field("id")?.number()?;
    match j.field("kind")?.text()? {
        "case" => {
            let c = case(&j)?;
            let ws: Vec<mc::WalletInput<'_>> = c
                .wallets
                .iter()
                .map(|w| mc::WalletInput { transfers: &w.transfers, listing: w.listing, events: &w.events })
                .collect();
            if !mc::within_bound(&ws) {
                return Ok((format!("{{\"kind\":\"case\",\"id\":{},\"refused\":\"outside the bound\"}}", c.id), true));
            }
            let wallets: Vec<String> = c.wallets.iter().map(|w| wallet_text(&c, w)).collect();
            Ok((
                format!(
                    "{{\"kind\":\"case\",\"id\":{},\"wallets\":[{}],\"entry\":{}}}",
                    c.id,
                    wallets.join(","),
                    entry_text(&c, &ws)
                ),
                false,
            ))
        }
        "share" => {
            let part: u128 = j.field("part")?.number()?;
            let whole: u128 = j.field("whole")?.number()?;
            if part >= mc::BOUND || whole >= mc::BOUND {
                return Ok((format!("{{\"kind\":\"share\",\"id\":{id},\"refused\":\"outside the bound\"}}"), true));
            }
            Ok((
                format!("{{\"kind\":\"share\",\"id\":{id},\"share\":{}}}", or_null(mc::share(part, whole), share_text)),
                false,
            ))
        }
        "median" => {
            let xs: Vec<i64> =
                j.field("xs")?.items()?.iter().map(|v| v.number()).collect::<Result<_, _>>()?;
            Ok((
                format!("{{\"kind\":\"median\",\"id\":{id},\"median\":{}}}", or_null(mc::median(&xs), median_text)),
                false,
            ))
        }
        "days" => {
            let listing: u64 = j.field("listing")?.number()?;
            let freeze: u64 = j.field("freeze")?.number()?;
            Ok((format!("{{\"kind\":\"days\",\"id\":{id},\"days\":{}}}", mc::days_between(listing, freeze)), false))
        }
        k => Err(format!("unknown kind of line {k}")),
    }
}

fn main() -> std::process::ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let [in_path, out_path] = &args[..] else {
        eprintln!("usage: measures_harness <cases.jsonl> <figures.jsonl>");
        return std::process::ExitCode::from(2);
    };
    let text = match std::fs::read_to_string(in_path) {
        Ok(t) => t,
        Err(e) => {
            eprintln!("cannot read {in_path}: {e}");
            return std::process::ExitCode::from(2);
        }
    };
    let file = match std::fs::File::create(out_path) {
        Ok(f) => f,
        Err(e) => {
            eprintln!("cannot write {out_path}: {e}");
            return std::process::ExitCode::from(2);
        }
    };
    let mut out = std::io::BufWriter::new(file);
    let (mut n, mut refused) = (0u64, 0u64);
    for line in text.lines() {
        if line.is_empty() {
            continue;
        }
        n += 1;
        match answer(line) {
            Ok((text, was_refused)) => {
                refused += u64::from(was_refused);
                if writeln!(out, "{text}").is_err() {
                    eprintln!("cannot write line {n}");
                    return std::process::ExitCode::from(1);
                }
            }
            Err(e) => {
                eprintln!("line {n}: {e}");
                return std::process::ExitCode::from(1);
            }
        }
    }
    if out.flush().is_err() {
        eprintln!("cannot finish writing {out_path}");
        return std::process::ExitCode::from(1);
    }
    eprintln!("{n} lines answered, {refused} refused for being outside the bound");
    std::process::ExitCode::SUCCESS
}
