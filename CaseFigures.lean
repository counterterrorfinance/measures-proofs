import Measures

/-!
# The figures of a case

A small program for step 3: it reads cases as JSON lines and prints, for each case, every
figure that `Measures.lean` defines, so the output can be set against the engine's own figures.

It defines no measure. Every number it prints is the value of a definition in the namespace
`Measures`, called by its full name. What this file adds is reading (JSON to the types of the
specification) and printing (their values to JSON), and nothing else.

Addresses and services are natural numbers here. The script that writes the cases maps each
name to a number.

A line is one JSON object, and its `kind` says what it is:
* `case`: wallets with their rows, listing times and events, a cluster, labels and a cutoff;
* `share`: a part and a whole;
* `median`: a list of whole days;
* `days`: a listing time and a freeze time.

A share and a median are printed as exact fractions, `"numerator/denominator"`.
-/

open Lean (Json toJson)

namespace CaseFigures

abbrev Addr := Nat
abbrev Service := Nat

/-! ## Reading -/

def getStr (j : Json) (k : String) : Except String String := do
  (← j.getObjVal? k).getStr?

def getNat (j : Json) (k : String) : Except String Nat := do
  (← j.getObjVal? k).getNat?

def getList (j : Json) (k : String) : Except String (List Json) := do
  return (← (← j.getObjVal? k).getArr?).toList

def getOptNat (j : Json) (k : String) : Except String (Option Nat) := do
  let v ← j.getObjVal? k
  if v.isNull then return none else return some (← v.getNat?)

def getOptStr (j : Json) (k : String) : Except String (Option String) := do
  let v ← j.getObjVal? k
  if v.isNull then return none else return some (← v.getStr?)

def parseAsset : String -> Except String Measures.Asset
  | "USDT" => pure Measures.Asset.usdt
  | "TRX" => pure Measures.Asset.trx
  | "SPAM" => pure Measures.Asset.spam
  | s => throw s!"unknown asset {s}"

def parseDirection : String -> Except String Measures.Direction
  | "in" => pure Measures.Direction.incoming
  | "out" => pure Measures.Direction.outgoing
  | s => throw s!"unknown direction {s}"

def parseKind : String -> Except String Measures.Kind
  | "transfer" => pure Measures.Kind.transfer
  | "fee" => pure Measures.Kind.fee
  | "stake" => pure Measures.Kind.stake
  | "unstake" => pure Measures.Kind.unstake
  | "reward" => pure Measures.Kind.reward
  | s => throw s!"unknown kind of row {s}"

def parseExclusion : String -> Except String Measures.Exclusion
  | "spam" => pure Measures.Exclusion.spam
  | "zero_value" => pure Measures.Exclusion.zeroValue
  | "lookalike" => pure Measures.Exclusion.lookalike
  | s => throw s!"unknown exclusion {s}"

def parseEventName : String -> Except String Measures.EventName
  | "AddedBlackList" => pure Measures.EventName.added
  | "RemovedBlackList" => pure Measures.EventName.removed
  | "DestroyedBlackFunds" => pure Measures.EventName.destroyed
  | s => throw s!"unknown event {s}"

def parseTransfer (j : Json) : Except String (Measures.Transfer Addr) := do
  let wallet ← getNat j "w"
  let asset ← parseAsset (← getStr j "a")
  let direction ← parseDirection (← getStr j "d")
  let counterparty ← getOptNat j "c"
  let amount ← getNat j "m"
  let time ← getNat j "t"
  let kind ← parseKind (← getStr j "k")
  let excluded ← match (← getOptStr j "x") with
    | none => pure none
    | some s => some <$> parseExclusion s
  return { wallet, asset, direction, counterparty, amount, time, kind, excluded }

def parseEvent (j : Json) : Except String Measures.Event := do
  let name ← parseEventName (← getStr j "n")
  let time ← getNat j "t"
  let amount ← getOptNat j "m"
  return { name, time, amount }

def parseWallet (j : Json) : Except String (Measures.WalletInput Addr) := do
  let transfers ← (← getList j "rows").mapM parseTransfer
  let listing ← getNat j "listing"
  let events ← (← getList j "events").mapM parseEvent
  return { transfers, listing, events }

def parsePair (j : Json) : Except String (Addr × Service) := do
  match (← j.getArr?).toList with
  | [a, s] => return (← a.getNat?, ← s.getNat?)
  | _ => throw "a label is a pair of an address and a service"

structure Case where
  id : Nat
  cutoff : Nat
  cluster : Finset Addr
  labels : Addr -> Option Service
  services : List Service
  wallets : List (Measures.WalletInput Addr)

def parseCase (j : Json) : Except String Case := do
  let id ← getNat j "id"
  let cutoff ← getNat j "cutoff"
  let members ← (← getList j "cluster").mapM (fun v => v.getNat?)
  let pairs ← (← getList j "labels").mapM parsePair
  let services ← (← getList j "services").mapM (fun v => v.getNat?)
  let wallets ← (← getList j "wallets").mapM parseWallet
  return { id, cutoff, cluster := members.toFinset,
           labels := fun a => (pairs.find? (fun p => p.1 == a)).map (fun p => p.2),
           services, wallets }

/-! ## Printing -/

def natJson (n : Nat) : Json := toJson n

def intJson (z : Int) : Json := toJson z

def ratJson (q : ℚ) : Json := Json.str s!"{q.num}/{q.den}"

def optJson {α : Type} (f : α -> Json) : Option α -> Json
  | none => Json.null
  | some a => f a

def flowJson (f : Measures.Flow) : Json :=
  Json.mkObj [
    ("total_in", natJson f.totalIn),
    ("total_out", natJson f.totalOut),
    ("balance_now", intJson f.balanceNow),
    ("balance_at_listing", intJson f.balanceAtListing),
    ("out_before_listing", natJson f.outBeforeListing),
    ("out_after_listing", natJson f.outAfterListing),
    ("in_after_listing", natJson f.inAfterListing),
    ("balance_at_freeze", optJson intJson f.balanceAtFreeze),
    ("destroyed", optJson natJson f.destroyed),
    ("share_out_before_listing", optJson ratJson f.shareOutBeforeListing),
    ("share_out_before_freeze", optJson ratJson f.shareOutBeforeFreeze),
    ("intra_cluster_in", natJson f.intraClusterIn),
    ("intra_cluster_out", natJson f.intraClusterOut),
    ("transfers_in", natJson f.transfersIn),
    ("transfers_out", natJson f.transfersOut)]

def entryFlowJson (f : Measures.EntryFlow) : Json :=
  Json.mkObj [
    ("total_in", natJson f.totalIn),
    ("total_out", natJson f.totalOut),
    ("balance_now", intJson f.balanceNow),
    ("balance_at_listing", intJson f.balanceAtListing),
    ("out_before_listing", natJson f.outBeforeListing),
    ("out_after_listing", natJson f.outAfterListing),
    ("in_after_listing", natJson f.inAfterListing),
    ("balance_at_freeze", optJson intJson f.balanceAtFreeze),
    ("destroyed", optJson natJson f.destroyed),
    ("share_out_before_listing", optJson ratJson f.shareOutBeforeListing),
    ("share_out_before_freeze", optJson ratJson f.shareOutBeforeFreeze),
    ("intra_cluster_in", natJson f.intraClusterIn),
    ("intra_cluster_out", natJson f.intraClusterOut),
    ("transfers_in", natJson f.transfersIn),
    ("transfers_out", natJson f.transfersOut)]

/-- The two assets the engine prints flows for, with the engine's names. -/
def counted : List (Measures.Asset × String) :=
  [(Measures.Asset.usdt, "USDT"), (Measures.Asset.trx, "TRX")]

def everyAsset : List (Measures.Asset × String) :=
  counted ++ [(Measures.Asset.spam, "SPAM")]

/-- Cash-out of one asset over some rows: one item per service of the case, in the order given.
`transfers` is the number of rows behind the amount, counted with the predicate of
`Measures.cashOutAmount`. The specification defines the amount and the share; the count is here
so the comparison can tell when the engine prints an item. -/
def cashOutJson (c : Case) (a : Measures.Asset) (ts : List (Measures.Transfer Addr)) : Json :=
  Json.arr (c.services.map (fun s => Json.mkObj [
    ("service", natJson s),
    ("amount", natJson (Measures.cashOutAmount a c.cluster c.labels s ts)),
    ("share", optJson ratJson (Measures.cashOutShare a c.cluster c.labels s ts)),
    ("transfers", natJson (Measures.countRows
      (fun t => Measures.isCounted a t && Measures.isOut t && !Measures.inCluster c.cluster t &&
        decide (Measures.labelOf c.labels t = some s)) ts))])).toArray

instance (t : Measures.Transfer Addr) : Decidable (Measures.WellFormed t) := by
  unfold Measures.WellFormed
  infer_instance

def walletJson (c : Case) (w : Measures.WalletInput Addr) : Json :=
  Json.mkObj [
    ("flows", Json.mkObj (counted.map (fun p =>
      (p.2, optJson flowJson
        (Measures.walletFlow p.1 w.transfers w.listing w.events c.cluster c.cutoff))))),
    ("freeze_time", optJson natJson (Measures.freezeTime w.events)),
    ("days", optJson intJson (Measures.daysListingToFreeze w.listing w.events)),
    ("excluded", Json.mkObj [
      ("spam", natJson (Measures.excludedCount Measures.Exclusion.spam w.transfers)),
      ("zero_value", natJson (Measures.excludedCount Measures.Exclusion.zeroValue w.transfers)),
      ("lookalike", natJson (Measures.excludedCount Measures.Exclusion.lookalike w.transfers))]),
    ("cash_out", Json.mkObj (counted.map (fun p => (p.2, cashOutJson c p.1 w.transfers)))),
    -- Definitions the engine does not print. They are set against the Python mirror.
    ("aux", Json.mkObj [
      ("well_formed", Json.bool (w.transfers.all (fun t => decide (Measures.WellFormed t)))),
      ("flow_spam", optJson flowJson (Measures.walletFlow Measures.Asset.spam
        w.transfers w.listing w.events c.cluster c.cutoff)),
      ("by_asset", Json.mkObj (everyAsset.map (fun p => (p.2, Json.mkObj [
        ("has_flow", Json.bool (Measures.hasFlow p.1 w.transfers w.events c.cutoff)),
        ("entered", natJson (Measures.entered p.1 w.transfers)),
        ("out_from_listing", natJson (Measures.outFrom p.1 w.listing w.transfers)),
        ("outside_out", natJson (Measures.outsideOut p.1 c.cluster w.transfers))]))))])]

def entryJson (c : Case) : Json :=
  let ws := c.wallets
  let every : List (Measures.Transfer Addr) := ws.foldr (fun w acc => w.transfers ++ acc) []
  Json.mkObj [
    ("flows", Json.mkObj (counted.map (fun p =>
      (p.2, optJson entryFlowJson (Measures.entryFlow p.1 ws c.cluster c.cutoff))))),
    ("median", optJson ratJson (Measures.entryMedianDays ws)),
    ("frozen_wallets", natJson (Measures.frozenWallets ws)),
    ("cash_out", Json.mkObj (counted.map (fun p => (p.2, cashOutJson c p.1 every)))),
    ("aux", Json.mkObj [
      ("any_frozen", Json.bool (Measures.anyFrozen ws)),
      ("flow_spam", optJson entryFlowJson
        (Measures.entryFlow Measures.Asset.spam ws c.cluster c.cutoff)),
      ("by_asset", Json.mkObj (everyAsset.map (fun p => (p.2, Json.mkObj [
        ("entry_entered", natJson (Measures.entryEntered p.1 c.cluster ws)),
        ("entry_out_before_freeze", natJson (Measures.entryOutBeforeFreeze p.1 c.cluster ws)),
        ("entry_balance_now", intJson (Measures.entryBalanceNow p.1 ws c.cutoff)),
        ("intra_in_all", natJson (Measures.intraInAll p.1 c.cluster ws)),
        ("intra_out_all", natJson (Measures.intraOutAll p.1 c.cluster ws))]))))])]

def caseJson (c : Case) : Json :=
  Json.mkObj [
    ("kind", Json.str "case"),
    ("id", natJson c.id),
    ("wallets", Json.arr (c.wallets.map (walletJson c)).toArray),
    ("entry", entryJson c)]

/-- The answer to one line. -/
def answer (j : Json) : Except String Json := do
  match (← getStr j "kind") with
  | "case" => return caseJson (← parseCase j)
  | "share" =>
    let part ← getNat j "part"
    let whole ← getNat j "whole"
    return Json.mkObj [("kind", Json.str "share"), ("id", natJson (← getNat j "id")),
      ("share", optJson ratJson (Measures.share part whole))]
  | "median" =>
    let xs ← (← getList j "xs").mapM (fun v => v.getInt?)
    return Json.mkObj [("kind", Json.str "median"), ("id", natJson (← getNat j "id")),
      ("median", optJson ratJson (Measures.median xs))]
  | "days" =>
    let listing ← getNat j "listing"
    let freeze ← getNat j "freeze"
    return Json.mkObj [("kind", Json.str "days"), ("id", natJson (← getNat j "id")),
      ("days", intJson (Measures.daysBetween listing freeze))]
  | k => throw s!"unknown kind of line {k}"

end CaseFigures

def main (args : List String) : IO UInt32 := do
  match args with
  | [inPath, outPath] =>
    let lines ← IO.FS.lines inPath
    let out ← IO.FS.Handle.mk outPath IO.FS.Mode.write
    let mut n := 0
    for line in lines do
      if line.isEmpty then continue
      n := n + 1
      match Json.parse line >>= CaseFigures.answer with
      | Except.ok j => out.putStrLn j.compress
      | Except.error e =>
        IO.eprintln s!"line {n}: {e}"
        return 1
    out.flush
    IO.eprintln s!"{n} lines answered"
    return 0
  | _ =>
    IO.eprintln "usage: casefigures <cases.jsonl> <figures.jsonl>"
    return 2
