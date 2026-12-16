# Building the public specifications of `measures_core`

These instructions check that the delivered public specification files
compile on their own. They do not rerun the implementation proofs; those
are machine-checked separately.

## Files

Keep the delivered files at their original relative paths in one directory:

```
Spec/Model.lean            -- mathematical models of the crate's types and functions
Spec/Repr.lean             -- how Rust values are passed and stored (x86-64 layout)
Spec/Rust.lean             -- public function handles of the crate
Spec/ContractsP1.lean      -- property 1 and the contracts of total_out / out_before / out_from
Spec/ContractsRows.lean    -- contracts of the row filters and row sums
Spec/ContractsEvents.lean  -- contracts of the issuer-event functions and day counts
Spec/ContractsWallet.lean  -- contracts of the wallet balances and flow record
Spec/ContractsEntry.lean   -- contracts of the entry measures
Spec/ContractsShares.lean  -- contracts of the rounding and share functions
Spec/ContractsCash.lean    -- contracts of the cash-out functions
Spec/ContractsMedian.lean  -- contracts of the median functions
Spec/Property24.lean       -- property 24 for the functions that take no closure
Spec/Properties9to14.lean  -- properties 9, 11, 12, 13 and 14
Spec/ContractsHarness.lean -- contracts of the calls with the closures of properties 3, 4, 6, 7
Spec/Properties2to18.lean  -- properties 2, 3, 4, 5, 6, 7, 8, 10 and 18
Spec/Properties15to23.lean -- properties 15, 16, 17, 19, 20, 21, 22 and 23
Spec/Property25.lean       -- property 25 for each of its 20 functions, and WalletsReordered
SepLogic/Public.lean
SepLogic/PublicGeneric.lean
SepLogic/Pure.lean
```

## Steps

1. Install `elan` (https://github.com/leanprover/elan).
2. In the directory that holds `Spec/` and `SepLogic/`, create
   `lean-toolchain` containing:

   ```
   leanprover/lean4:v4.34.0
   ```

3. Next to it, create `lakefile.toml`:

   ```toml
   name = "measures_core_spec"
   defaultTargets = ["Spec", "SepLogic"]

   [[require]]
   name = "iris"
   git.url = "https://github.com/leanprover-community/iris-lean"
   git.subDir = "Iris"
   rev = "391b22c69f63169c3b1c9dbb0ff736ebeef6514f"

   [[require]]
   name = "Qq"
   git = "https://github.com/leanprover-community/quote4"
   rev = "6a489d9af5d0c47e5b259e2e8bcdfc1811b5a259"

   [[require]]
   name = "batteries"
   git = "https://github.com/leanprover-community/batteries"
   rev = "f2effa3d803fda822b1f97b806c47cf2adfbcbc2"

   [[require]]
   name = "mathlib"
   git = "https://github.com/leanprover-community/mathlib4"
   rev = "5ed2965256430c3649e86755f9576b54eca72435"

   [[lean_lib]]
   name = "Spec"
   globs = ["Spec.+"]

   [[lean_lib]]
   name = "SepLogic"
   globs = ["SepLogic.+"]
   ```

4. From that directory run:

   ```
   lake update
   lake exe cache get   # optional: downloads prebuilt Mathlib files
   lake build
   ```

A successful `lake build` shows that the specifications type-check. The
proofs that the crate's code meets them are not part of this build.
