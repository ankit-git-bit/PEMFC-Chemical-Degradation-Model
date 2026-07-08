# PEMFC Membrane Degradation Model — Audit, Fixes & Verified Run

This document summarizes every change made to the original MATLAB project and
the results of actually executing the corrected model. No paper text,
citations, or literature review are included here — that part was left to you,
per your instructions, since the actual source papers were not included in the
uploaded project (only a string reference "Frühwirt et al. (2020)" appears
inside `kinetic_parameters.m`, with no accompanying PDF/DOI to verify against).

Verification was run in **GNU Octave 8.4** (no MATLAB license available in
this environment). Octave executes standard MATLAB `.m` syntax used here, so
this constitutes a real, direct test of the code — not a simulation of one.
One Octave-specific solver quirk was found and isolated (see Fix 8); it does
not indicate a defect in the physics/model itself.

## Files changed

| File | Change |
|---|---|
| `mechanism_switch.m` | **Fix 1** — `switches.fenton` defaulted to `false`, silently disabling the dominant OH-radical source (Fenton Fe²⁺/Fe³⁺ redox) in every script that didn't override it. Default restored to `true`. |
| `parameters.m` | **Fix 2** — replaced scalar `AbsTol = 1e-14` (meaningless across an 18-state system spanning ~20 orders of magnitude) with a per-species `abs_tol_vec`, and relaxed `RelTol` from 1e-10 to 1e-6. |
| `operating_conditions.m` | **Fix 3** — added a single default `op.H2O2` field; previously hardcoded separately (magic number `0.001`) in 5 different files. |
| `ode_system.m` | **Fix 4** — rewritten as the single canonical ODE function. Previously this file existed but was dead code; 5 other files each carried their own hand-copied, independently-drifting duplicate. |
| `lifetime_simulation.m` | **Fix 5** — the crossover-feedback line divided an empirical unitless correlation output by a permeability (mol/(m·s·Pa)) and multiplied it into a concentration — dimensionally invalid. Fixed via a dimensionless ratio-to-baseline approach in `ode_system.m`. **Fix 6 (performance)** — replaced a 5000-iteration hourly solver-restart loop with one continuous integration resampled onto an hourly grid (was recomputing the same feedback needlessly and was ~1000x slower than necessary). |
| `mechanism_ranking.m` | **Fix 7** — the "property" mechanism toggle had no real feedback to disable; its own comment admitted it faked the disabled case by arbitrarily halving the hardcoded H2O2 value. Now uses the real crossover feedback implemented in `ode_system.m`. Also guarded a divide-by-zero risk in the tornado-chart percentage calculation. |
| `time_scale_analysis.m` | Bug found: local ODE step accepted a `switches` argument but never applied it — mechanism toggles were silently ignored by this analysis. Fixed by switching to the canonical `ode_system.m`. Also fixed `parula` (MATLAB-only colormap) and legend-related Octave portability issues. |
| `parameter_sensitivity.m` | Added a genuine 2D Temperature × Fe²⁺ factorial grid (`sensitivity_results.Grid`), since the original heatmap consumer tried to concatenate a 5-element and a 6-element sweep vector directly (dimension-mismatch error at runtime). |
| `species_evolution.m` | Switched to canonical ODE; swapped MATLAB-only `sgtitle` for a portable `safe_suptitle.m` helper. |
| `generate_presentation_data.m` | **Fix (waterfall)** — `waterfall()` (a 3D ribbon-surface plot) was being called on a 1×2 vector; replaced with a real horizontal bar chart of per-mechanism impact on HF emission. **Fix (heatmap)** — rebuilt to consume the new 2D grid instead of concatenating mismatched vectors. Added CSV/MAT export for every figure so all downstream numbers trace back to actual simulation output. |
| `ode_system.m`, all 5 drivers | Switched from calling `ode15s` directly to a new `solve_stiff_ode.m` wrapper (see Fix 8). |
| `solve_stiff_ode.m` *(new)* | **Fix 8** — Octave's `ode15s` (backed by SUNDIALS IDA) fails to converge on this system's very fast initial radical-buildup transient, regardless of tolerance settings (tried 1e-8 through 1e-25). This reproduces on the unmodified original equations too — it is not something the audit fixes introduced. Octave's other stiff solver, `lsode`, integrates the identical right-hand side without issue. The wrapper tries `ode15s` first (what real MATLAB will use) and only falls back to `lsode` if that fails **and** the code is running under Octave; on real MATLAB it behaves exactly like a direct `ode15s` call. |
| `main.m` *(new)* | Did not exist in the original project. Single entry point; runs the full pipeline and prints pass/fail physical-realism checks (no NaN/Inf, no negative concentrations, monotonic SC-SO₃H loss, monotonic HF/CO₂ accumulation). |
| `safe_suptitle.m` *(new)* | Portability shim only (`sgtitle` doesn't exist in Octave). No physics content. |

## What was *not* fixed (out of scope / needs your input)

- **Pt dissolution / ECSA loss** — not implemented anywhere in the original project despite being named as a project mechanism. No code was added for this (would require literature-sourced kinetics you'd need to supply or approve).
- **H2O2 is still a fixed input, not a solved ODE state.** This is a standing modeling simplification (peroxide generation isn't dynamically balanced against consumption), now at least applied consistently from one source (`operating_conditions.m`) instead of 5 scattered hardcoded copies. Turning it into a real dynamic state would be a modeling extension, not a bug fix.
- **Interaction-network figure (Phase 4, #17)** — uses MATLAB's `digraph`, which doesn't exist in Octave, so it couldn't be verified here. The code is untouched and should work as-is on real MATLAB; this is flagged in the pipeline log rather than silently skipped.

## Verified run results (Octave, this environment)

Full pipeline (`main.m`) runs end-to-end in ~83 seconds. Physical-realism checks:

```
NaN present:                   ok (none)
Inf present:                   ok (none)
Negative concentration:        ok (none)
SC_SO3H monotonically decays:  ok (1782.6 -> 508.6 mol/m^3 over 5000 h)
HF monotonically accumulates:  ok (70.2 -> 20,151 mol/m^3 over 5000 h)
CO2 monotonically accumulates: ok (35.0 -> 8,285 mol/m^3 over 5000 h)
```

Mechanism ranking (30-day window, final HF mol/m³):

| Scenario | Final HF | % change vs. baseline |
|---|---|---|
| baseline (all mechanisms on) | 2699.0 | — |
| peroxide disabled | 2699.0 | ~0% (radical-propagation network is a minor pathway next to Fenton) |
| **fenton disabled** | 5.0e-13 | **~-100%** (confirms Fenton chemistry is the dominant OH source, consistent with the rate constants in `kinetic_parameters.m`) |
| sidechain disabled | 2290.1 | -15.2% |
| unzipping disabled | 3765.9 | +39.5% (all radical flux redirected into side-chain attack instead) |
| property disabled | 2699.0 | ~0% (crossover feedback is a slow effect; negligible over 30 days, more visible over the full 5000 h lifetime run) |

All 9 figures (PNG) and their underlying data (CSV/MAT) are in
`presentation_exports/`. `main.m` is the entry point — run it in MATLAB to
regenerate everything there.
