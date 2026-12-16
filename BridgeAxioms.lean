import Bridge

/-!
# The axioms under the bridge

Run from the build folder:

    lake env lean BridgeAxioms.lean

The first command walks every declaration of the namespace `Bridge` (theorems, definitions
and what Lean generates for them), collects the axioms they rest on, all together, and lists
any declaration that rests on an axiom other than propext, Classical.choice and Quot.sound.
The lines after it print the axioms of the main theorems one by one.
-/

open Lean Elab Command in
elab "#bridge_axioms" : command => do
  let env <- getEnv
  let names := (env.constants.map₁.toList.map (fun p => p.1)).filter
    (fun n => (`Bridge).isPrefixOf n)
  let allowed : List Name := [``propext, ``Classical.choice, ``Quot.sound]
  let mut all : Array Name := #[]
  let mut outside : Array Name := #[]
  let mut theorems : Nat := 0
  for n in names do
    let axs <- collectAxioms n
    for ax in axs do
      if !all.contains ax then all := all.push ax
    if axs.any (fun ax => !allowed.contains ax) then outside := outside.push n
    match env.find? n with
    | some (ConstantInfo.thmInfo _) => if !n.isInternal then theorems := theorems + 1
    | _ => pure ()
  logInfo m!"declarations of Bridge walked: {names.length}; theorems among them: {theorems}; axioms they rest on, all together: {all.qsort Name.lt}; declarations with any other axiom: {outside}"

#bridge_axioms

#print axioms Bridge.to_signed_eq
#print axioms Bridge.signed_eq
#print axioms Bridge.well_formed_iff
#print axioms Bridge.total_map
#print axioms Bridge.count_rows_map
#print axioms Bridge.net_map
#print axioms Bridge.freeze_time_eq
#print axioms Bridge.destroyed_where_eq
#print axioms Bridge.lost_term_eq
#print axioms Bridge.total_in_eq
#print axioms Bridge.total_out_eq
#print axioms Bridge.out_before_eq
#print axioms Bridge.out_from_eq
#print axioms Bridge.out_after_listing_eq
#print axioms Bridge.in_after_listing_eq
#print axioms Bridge.intra_in_eq
#print axioms Bridge.intra_out_eq
#print axioms Bridge.entered_eq
#print axioms Bridge.balance_now_eq
#print axioms Bridge.balance_at_eq
#print axioms Bridge.days_between_eq
#print axioms Bridge.days_between_differs_outside_64_bits
#print axioms Bridge.days_listing_to_freeze_eq
#print axioms Bridge.roundHalfEven_div
#print axioms Bridge.share_value
#print axioms Bridge.share_eq
#print axioms Bridge.sorted_copy_eq
#print axioms Bridge.median_value
#print axioms Bridge.median_eq
#print axioms Bridge.has_flow_eq
#print axioms Bridge.flow_of_eq
#print axioms Bridge.wallet_flow_eq
#print axioms Bridge.excluded_count_eq
#print axioms Bridge.sum_nat_map
#print axioms Bridge.sum_int_map
#print axioms Bridge.entry_total_in_eq
#print axioms Bridge.entry_total_out_eq
#print axioms Bridge.entry_out_before_eq
#print axioms Bridge.entry_out_before_freeze_eq
#print axioms Bridge.entry_in_after_eq
#print axioms Bridge.entry_entered_eq
#print axioms Bridge.entry_balance_now_eq
#print axioms Bridge.any_frozen_eq
#print axioms Bridge.frozen_wallets_eq
#print axioms Bridge.intra_in_all_eq
#print axioms Bridge.intra_out_all_eq
#print axioms Bridge.label_of_eq
#print axioms Bridge.outside_out_eq
#print axioms Bridge.cash_out_amount_eq
#print axioms Bridge.cash_out_share_eq
#print axioms Bridge.foldl_entryStep
#print axioms Bridge.entry_flow_eq
#print axioms Bridge.entry_median_days_eq
#print axioms Bridge.property1
#print axioms Bridge.property2
#print axioms Bridge.property3
#print axioms Bridge.property4
#print axioms Bridge.property5
#print axioms Bridge.property6
#print axioms Bridge.property7
#print axioms Bridge.property8
#print axioms Bridge.property9
#print axioms Bridge.property10
#print axioms Bridge.property11
#print axioms Bridge.property12
#print axioms Bridge.property13
#print axioms Bridge.property14
#print axioms Bridge.property15
#print axioms Bridge.property16
#print axioms Bridge.property17
#print axioms Bridge.property18
#print axioms Bridge.property19
#print axioms Bridge.property20
#print axioms Bridge.property21
#print axioms Bridge.property22
#print axioms Bridge.property23
#print axioms Bridge.property13_figures
#print axioms Bridge.property13_figures_measures
#print axioms Bridge.property19_needs_64_bits
#print axioms Bridge.median_twice
#print axioms Bridge.to_signed_clamps
