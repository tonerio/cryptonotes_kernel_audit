# Independent Lean 4.34.1 Kernel Replay and Semantic Boundary Audit of Eight Developments in `anthropics/crypto-notes`

This repository records an independent Linux x86_64 Lean 4.34.1 kernel replay, axiom-footprint verification, and trusted-definition semantic audit of eight formal developments in [`anthropics/crypto-notes`](https://github.com/anthropics/crypto-notes).

## Pinned Versions

- Upstream repository: `anthropics/crypto-notes` at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`
- Toolchain: `leanprover/lean4:v4.34.1`
- Mathlib dependency: `leanprover-community/mathlib4` at commit `d13f23b723b8a846827a245b89c10fc7d3f11612`

## Summary of Kernel Replay Results

1. **Harness and Replayer Audit**: `notes/000017-index-of-encryption-and-complexity-notes/lean/check.py` and `tools/Replay.lean` compile all declared `trusted` and `library` modules in isolation, re-stream untrusted proof declarations into a fresh `Lean.Kernel.Environment`, reject custom axioms, incomplete-proof axioms, `Lean.ofReduceBool`, and `Lean.trustCompiler`, and run three planted negative mutations (`tamper`, `restate`, `corrupt`) per development. Executing `selftest.py` accepted the 1 valid control development and refused all 61 planted fault scenarios.
2. **Eight-Development Replay**: Across all eight developments (`1,815` full modules, `113` isolated trusted/library modules), all `106/106` declared theorems replayed with `DONE bad=0`, all `24/24` per-project negative controls were rejected, and every replayed group depended exclusively on `[propext, Classical.choice, Quot.sound]`.
3. **Stock `lean` Kernel Probe and Clean-Room Equivalence Corollaries**: Independently of `check.py`, [`audit/IndependentKernelProbe.lean`](audit/IndependentKernelProbe.lean) runs directly under stock `lean -DwarningAsError=true` (`v4.34.1`), checking 29 headline and operational-boundary theorems, printing their exact axiom footprints ([`results/independent_kernel_probe.out`](results/independent_kernel_probe.out)), and proving three clean-room semantic corollaries confirming alignment with standard textbook formulations.

| Note | Development | Full / Trusted Modules | Trusted / Library Lines | Theorems | Controls Rejected | Group Hash (`DONE bad=0`) | Axioms |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `000139` | `p-needs-superlinear-circuits` | `368` / `19` | `353` / `1375` | `11/11` | `3/3` | `main 35c8f0d59338940e` | `propext`, `Classical.choice`, `Quot.sound` |
| `000020` | `unconditional-pke` | `456` / `39` | `1083` / `3075` | `14/14` | `3/3` | `main 44415ca4d2265286`, `attacks ff9382979c589e14`, `channels 8b919f889fe2232a`, `wires bd6931d5c2dbcb35` | `propext`, `Classical.choice`, `Quot.sound` |
| `000189` | `two-relators-undecidable` | `134` / `4` | `119` / `12` | `7/7` | `3/3` | `main e6d1c6240fa593c9` | `propext`, `Classical.choice`, `Quot.sound` |
| `000104` | `six-round-feistel-ideal-cipher` | `211` / `14` | `503` / `898` | `18/18` | `3/3` | `main 12802005b88dfe6f` | `propext`, `Classical.choice`, `Quot.sound` |
| `000166` | `sakoda-sipser-one-way-liveness` | `28` / `2` | `246` / `0` | `15/15` | `3/3` | `main 87c084ec555b38ac` | `propext`, `Classical.choice`, `Quot.sound` |
| `000177` | `cutting-planes-need-large-coefficients` | `126` / `10` | `298` / `573` | `7/7` | `3/3` | `main 44c637a10819aec0` | `propext`, `Classical.choice`, `Quot.sound` |
| `000146` | `inner-product-depth-two-threshold` | `266` / `12` | `285` / `1060` | `12/12` | `3/3` | `main f0981a9d12a10266` | `propext`, `Classical.choice`, `Quot.sound` |
| `000152` | `tight-krw-conjecture-false` | `226` / `13` | `426` / `963` | `22/22` | `3/3` | `main 42d76ee6968f130c` | `propext`, `Classical.choice`, `Quot.sound` |

## Semantic Definition and Boundary Audit

Every `trusted` statement module across the eight developments (27 files) and imported `Shared` definitions were audited line-by-line for hidden model restrictions, non-standard encodings, or operational caveats:

- **Note `000139` (`Superlinear.SuperlinearBound`)**: Formalizes a genuine single-bit decision language (`Superlinear.lookupParity : Set (List Bool)` with output index `Unit`, not a multi-output map) in deterministic polynomial time `Complexity.P` (proved equivalent to Mathlib `TM2ComputableInPolyTime` in `Shared/Complexity/Machines/StackEquivalence.lean`). Circuits are unrestricted-depth, unrestricted-fan-out acyclic DAGs over the full binary basis `GateSet.binary` (all Boolean functions of arity at most 2, with free inputs and constants). Corollary `superlinear_at_all_large_lengths` in [`audit/IndependentKernelProbe.lean`](audit/IndependentKernelProbe.lean) verifies that `SuperlinearBound` rules out `C * n` binary gates at **every** sufficiently large length `n >= N`.
- **Note `000020` (`UnconditionalEncryption.MainTheorem` and Formal Caveats)**: Constructs circuit-bounded public-key encryption (`n`-gate honest netlists against `n * (log_2 n)^c` Boolean and quantum circuit adversaries) from `000139`. Crucially, its own trusted statement modules formalize the exact operational limits of this regime:
  - `BrokenByRAM` (`UnconditionalEncryption/Statements/RandomAccess.lean`): broken in linear time on a word-RAM machine with unit-cost random access.
  - `BrokenByCircuits` (`UnconditionalEncryption/Statements/Attacks.lean`): broken by Boolean circuits above `O(n log n)` gates.
  - `StartingSize` (`UnconditionalEncryption/Statements/Attacks.lean`): the asymptotic security gap requires `2^5200 <= log_2 n`.
- **Note `000189` (`TwoRelators.UnsolvableWordProblem`)**: Uses Mathlib's `PresentedGroup`, `FreeGroup.mk`, and `ComputablePred` (`PartrecCode`) directly. Corollary `countable_two_relator_word_problem_undecidable` in [`audit/IndependentKernelProbe.lean`](audit/IndependentKernelProbe.lean) verifies transfer from `Fin 2` generators to countable `Nat` generator indices via free-group retraction; `MinimumIsTwo` also formalizes Magnus's decidability theorem for one-relator groups.
- **Note `000104` (`SixRounds.SixRoundsSuffice`)**: Formalizes adaptive `q`-query indifferentiability of the 6-round Feistel permutation over `(Fin n -> ZMod 2)^2` against distinguishers querying forward/inverse cipher permutations and all six public random round functions, with simulator query bound `2^37 * q^8`, advantage bound `2^39 * q^8 / 2^n`, and polynomial-time simulator efficiency (`IsEfficient`). Setting key length `kappa = 0` (`Str 0` isomorphic to `Unit`) specializes directly to unkeyed 6-round Feistel indifferentiability, matching the classical gap above `FiveRoundsFail` (5 rounds).
- **Note `000166` (`TwoWayAutomata.SakodaSipser`)**: Standalone 28-module formalization (zero `Shared` library files) proving an `Omega(2^(h/7))` state lower bound against **all** unrestricted two-way deterministic finite automata (`TwoDFA` with left and right endmarkers) recognizing a 4-letter one-way NFA liveness witness language (extended to a binary alphabet in `ExponentialGapBinary`).
- **Note `000177` (`LargeCoefficients.CuttingPlanesSeparation`)**: Gives explicit 4-CNFs having `O(m)`-line syntactic Cutting Planes refutations with `O(k)`-bit integer coefficients (`k = m^(1/10 + o(1))`), while proving that **every** syntactic or semantic Cutting Planes refutation with coefficients below `2^(k/3)` requires at least `2^(m^(1/10 - epsilon))` lines. Because the lower bound holds up to `2^(k/3)`, it simultaneously separates general binary-encoded Cutting Planes from polynomial-weight `CP*` and from unary-measured Cutting Planes.
- **Note `000146` (`ThresholdCircuits.InnerProductIsHard`)**: Proves a `2^(c * n^(1/12))` size lower bound for Inner Product modulo 2 (even at correlation `1/2 + epsilon`) against depth-two linear threshold circuits (`THR o THR`) with **arbitrary unbounded real weights (`R`) and real thresholds on both layers** (plus direct input-to-output wires), resolving the unbounded-weight top-gate regime beyond `MAJ o THR`.
- **Note `000152` (`KRW.TightFormsAreFalse` vs `KRW.OpenFormsSeparate`)**: Refutes `Conjecture .depth (fun mn => c * lg mn + C) .total` for **total non-constant deterministic Boolean functions** for all `c < 1` and all `C : R` (including every additive-constant bound `D(f) + D(g) <= D(f o g^m) + C`), and proves `AnyLogarithmicLoss` (refuting arbitrary `c * log_2(mn)` loss unless `P` collapses toward `NC^1`). Corollary `no_additive_total_demorgan_depth_bound` in [`audit/IndependentKernelProbe.lean`](audit/IndependentKernelProbe.lean) verifies equivalence with textbook Boolean formulas allowing constants and zero-depth unary negations. At the same time, `KRW.open_forms_separate` proves that weaker polylogarithmic-loss (`O(log^a(mn))`, `a >= 2`) and `KRW.WeakConjecture` formulations remain open and still suffice to separate `P` from `NC^1`.

## Repository Layout and Verification

- [`audit/IndependentKernelProbe.lean`](audit/IndependentKernelProbe.lean): Clean-room stock Lean 4.34.1 kernel probe and semantic equivalence corollaries.
- [`results/independent_kernel_probe.out`](results/independent_kernel_probe.out): Verbatim stdout from `lean -DwarningAsError=true audit/IndependentKernelProbe.lean`.
- [`results/replay_manifest.json`](results/replay_manifest.json): Structured ledger of module counts, group hashes, axiom lists, and semantic boundaries.
- [`scripts/replay_8_notes.sh`](scripts/replay_8_notes.sh): End-to-end Linux x86_64 reproduction script.
- [`scripts/verify_audit_repo.py`](scripts/verify_audit_repo.py): Offline integrity verifier (`python3 -I -B -W error scripts/verify_audit_repo.py --self-test`).
- [`SHA256SUMS`](SHA256SUMS): SHA-256 digests of all repository deliverables.

## License

Apache License 2.0 ([`LICENSE`](LICENSE)).
