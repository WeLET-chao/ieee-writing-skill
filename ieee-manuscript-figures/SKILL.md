---
name: ieee-manuscript-figures
description: "Revises IEEE manuscript figures and captions for circuit, device, modeling, EDA, and measurement papers: claim-aligned plot types, axis/legend hygiene, caption takeaways, final figure paths under paper/figures/, and results discussion linked to plots. Use when editing figure scripts, regenerating plots, writing captions, or fixing figure-to-text mismatches."
disable-model-invocation: true
---

# IEEE Manuscript Figures and Captions

## Canonical source

Read `reference.md` in this folder (local §1–§3). For results prose tone when
discussing figures, also read `ieee-manuscript-prose/reference.md` §4.1 and §5.

## Purpose

Ensure figures **test claims directly** and captions give reviewers an auditable
takeaway. Works with Python/Matlab/plot scripts or static assets.

## Inputs

- Manuscript: `main.tex` (or `paper/main.tex` / `0_main_*.tex`)
- Figure sources: `figures/`, `scripts/`, or `paper/figures/` / `paper/scripts/`
- Config/data driving plots (YAML, CSV, simulation exports)
- **Venue profile:** `ieee-venue-profiles` → `min_figures`, `min_tables`, column span, concept diagram medium

## Execution workflow

1. **Claim-to-figure map** — For each figure, state which claim or comparison it
   supports; flag decorative-only diagrams.
2. **Figure type audit (§1)** — Prefer traces, baselines, ablations, sweeps,
   hysteresis/memory, error/residual, Pareto, or workflow diagrams when
   methodology-heavy.
3. **Plot & visual hierarchy hygiene (split by figure type)**
   - **Bold 1:1 IEEE Axes, Ticks & Typography (`plot_publication.py`)**: Use **Arial Bold** (`font.weight="bold"`, `axes.labelweight="bold"`, `axes.titleweight="bold"`, custom bold Arial math with `stixsans` fallback) across axis titles (`8 pt`), ticks (`7 pt`), legends (`6 pt`), and callouts, paired with crisp **`1.20 pt` 4-sided spines**, **`1.10 pt` / `0.80 pt` inward major/minor ticks**, **`1.55 pt` curves**, **`0.80 pt` bar borders**, **`0.95–1.05 pt` scatter marker borders**, and subtle dashed/dotted grids (`#CCCCCC`, `0.55 pt`).
   - **Agent-Judged Visual Storytelling (Never Rigid Scripted Annotation Templates)**: Shared library code (`plot_publication.py`) must only set universal typography, spine/line weights, and palettes—**never pre-bake fixed annotation macros or stamp cookie-cutter ovals/arrows onto every subplot**. Instead, render the base data first, inspect the 300-DPI PNG as a human author, and **freely design figure-specific visual cues** tailored to that plot's physical insight and natural whitespace (e.g., color-matched operating-point values tucked beside curves, a circled knee cluster where multiple curves converge, a gap/ratio arrow where a quantitative jump is the main point, or zero extra callouts when clean bars/curves already speak for themselves).
   - **Multi-curve line plots**: Use high-contrast MATLAB/IEEE primaries (`#0000FF`, `#FF0000`, `#008000`, `#7030A0`, `#EA700D`, `#000000` / `#666666` gray) paired with distinct linestyles so `1.55 pt` curves stay razor-sharp at column width.
   - **Grouped bar charts**: Never mix clashing neon fills (`#0000FF` + bright orange + gray); use **single-hue lightness progression (`B1`: `#D6E6F4` → `#6BAED6` → `#08519C`)** or **neutral gray + steel-blue + crimson/navy (`B4`: `#E0E0E0` / `#3B73B9` / `#CC2222`)**.
   - **Pareto scatter plots**: Encode all prior-art baselines in **black/gray hollow or filled geometric shapes (`□`, `○`, `△`, `◇`)**, reserving **1–2 primary emphasis colors (`#0000FF` / `#FF0000`)** strictly for `Ours`.
   - **Circuit schematics & concept diagrams**: Keep base schematics `#000000` black on `#FFFFFF` white (`80%+` B/W/Gray containers; **never put pastel background fills inside schematic dashed boxes—use `fill="none"`**). Combine `#CCCCCC` dimming for off-state devices, `#888888` or `#0000FF`/`#FF0000`/`#008000` `fill="none"` dashed boxes or direct transistor/node highlights, and place **solid straight current arrows cleanly in a dedicated open lane between the transistor body and its shifted designator label (`M_xx`)** with zero wire/text overlap.
   - **Physical GDSII / standard-cell layouts**: Render authentic **Virtuoso/KLayout mask stipple/hatching** on a clean white background (thin N-well outlines `fill="none"`, `P+ Active` magenta `xxxx`, `N+ Active` green `////`, `Poly` red `////`, `M1` blue `////`, `M2` purple `\\\\`, solid gold-orange `#FF9800` contact/via squares, bold red in-rail/pin labels with white halo, and blue `<|-|>` dimension rulers)—never opaque flat solid rectangles that hide underlying gates and contacts.
   - **Zero artificial panel dividers & index-only labels**: Never draw divider lines between sub-panels; print only bare `(a)`, `(b)`, `(c)`, `(d)` (`8 pt`) below sub-panels and leave full descriptions to LaTeX `\caption{}`.
   - Axis labels: symbol + units.
   - Consistent color mapping across related figures.
   - Readable legends; no axis collisions; legend not over markers.
   - Point labels: align by marker position in the axes (`ha=left` on the left
     side, `ha=right` on the right side) via `point_label_ha` so text stays
     inside the plot before visual QA.
   - Column-width survival: adjust canvas, line width, limits before LaTeX shrink.
4. **Data-plot correctness** — Common pitfalls:
   - Time-ordered quasi-static overlays (sort by x before plotting loops).
   - Staggered traces: disclose in caption or text.
   - Representative vs extracted parameters: match table/text provenance.
5. **Caption rewrite (§3)** — What is plotted, under what scope, main visual
   message; no full equation dump or invisible claims.
6. **Body linkage** — One tight paragraph per key figure: behavior, mechanism,
   bounded implication; use `ieee-manuscript-prose/reference.md` §4.1 tone.
7. **Asset path rule** — Commit finals under `paper/figures/`; avoid permanent
   `\includegraphics` paths to temp pipeline output.
8. **Regenerate** — Re-run plot scripts when code or data changed; record command
   in the summary.

## Scripts and templates

| Path | Purpose |
|------|---------|
| `scripts/plot_publication.py` | Canonical Matplotlib IEEE style (repo root shim re-exports this) |
| `templates/generate_figures.template.py` | Starter for new `paper/scripts/*.py` |

See `../ARTIFACTS.md` for commands.

## Build check

After figure or float edits:

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
LAYOUT="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-manuscript-layout)"
bash "$LAYOUT/scripts/build_paper.sh"
```

## Output

```markdown
## Figure revisions
- Fig. N: [plot/caption/text change]

## Regenerated assets
- [path]: [command used]

## Visual risks
- [readability / scaling / missing unit]

## Suggested next skill
- ieee-manuscript-layout | ieee-manuscript-final-review
```