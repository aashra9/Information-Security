# Lean-Files

Lean 4 proofs accompanying the Mathematical Preliminaries notes.

## Building

From this directory (requires [elan](https://github.com/leanprover/elan)):

```sh
lake build
lake exe lean-files
```

`lake build` compiles the `LeanFiles` library (including `LeanFiles/Primes.lean`) and the `lean-files` executable. CI runs on pushes and pull requests via the root `.github/workflows/lean_action_ci.yml`.

## Toolchain

`lean-toolchain` pins `v4.34.0-rc1` because the mathlib revision in `lake-manifest.json` was built against that release candidate. Update the manifest and the toolchain together; do not change one alone.
