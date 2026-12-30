# Writing Plan

Generated or refreshed by `ieee-manuscript-scoping`. Update as the manuscript evolves.

## Target

- **Venue:**
- **Page limit:**
- **Main TeX:** `paper/main.tex`
- **Title:**

## Narrative (problem → gap → method → evidence → so what)

1. **Problem:**
2. **Gap in prior work:**
3. **Proposed method:**
4. **Strongest evidence (numbers):**
5. **So what:**

## Contributions

1.
2.
3.

## Evidence boundary

<!-- Keep writing_plan.md / PLAN.md strictly focused on THIS single manuscript (store any multi-paper portfolio de-collision tables in an external coordinator doc outside the single-paper repo):
     1. Orthogonal Cohort Selection & Excluded Noise: why each included PDK/regime/benchmark earns its place; what toy models, superseded micro-benchmarks, or workload counters are excluded.
     2. Full-Spectrum 4-Tier Baselines (100% analysis.md verified): (i) canonical milestones, (ii) past 3-5 yr flagship journals + conferences (ISSCC/VLSI/CICC/DAC/ICCAD/JSSC/TCAD/TCAS-I/TVLSI), (iii) open-source & foundry-native IP, (iv) IEEE-cited commercial EDA flows.
     3. Gap-Driven Upstream Requirements (REQ-*): core thesis dimensions requiring new experiments or upstream rework (never shrink core claims out of fear of running experiments).
     4. Prior-Art / Industry-Consensus Demotions: known mechanisms or standard foundry layout styles treated strictly as evaluation protocols rather than claimed contributions. -->

## Section outline

### Introduction

-

### Methodology

-

### Results

-

### Conclusion

-

## Figures and tables

| ID | File | Claim | Source type | Repo path | Status |
|----|------|-------|-------------|-----------|--------|
| Fig. 1 | | | | | |
| Table I | | | | | |

## Simulation and reproduction

<!-- ieee-manuscript-scoping §8: list exact commands after figure script resolution -->

```bash
# Simulation (if applicable):
# <project-cli> run --config configs/...

# Paper figures (create paper/scripts/plot_*.py from ieee-manuscript-figures template, or copy from paper backup):
# python paper/scripts/plot_<slug>_figures.py
```

## Literature slugs used

<!-- paper/literature/<slug>/analysis.md -->

## Handoff

- [ ] **`ieee-manuscript-figures`** — plot scripts + `paper/figures/` (`figure_asset_plan.json`)
- [ ] `ieee-manuscript-prose` — fill TeX comment stubs
- [ ] `ieee-manuscript-bib` — verify cite keys
- [ ] `ieee-manuscript-layout` — compile
- [ ] `ieee-manuscript-revision` — full polish
