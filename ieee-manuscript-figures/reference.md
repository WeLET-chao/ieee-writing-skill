# Figures, Tables, and Captions

Topic-agnostic rules for IEEE conference and journal papers. Skill:
`ieee-manuscript-figures`.

For results **prose tone** when discussing figures, also apply
`ieee-manuscript-prose/reference.md` §4.1 and §5.

## 1. Figures

Figures should test or clarify claims directly. Architecture diagrams are useful
only when they explain a method that later figures evaluate.

High-value figure types:

- architecture or CAD flow diagram with clear data/control order,
- transistor-level schematic illustrating governing mechanisms or discovered topologies,
- physical layout / GDSII render with rail and layer clarity,
- measured/simulated comparison against a baseline,
- ablation plot, parameter/sensitivity sweep, error distribution, or Pareto trade-off.

General plot hygiene:

- Axis labels must include symbols and units (e.g., `Propagation Delay (ns)`).
- Legends must sit in empty sky or above the axes (`bbox_to_anchor=(0.5, 1.02)`),
  never over data bars, curves, or markers.
- Keep semantic color roles consistent across all figures in the manuscript.
- Do not connect unordered discrete categories with continuous polylines; use
  discrete markers, bars, or paired dumbbell connectors.
- Lock bounded axes to their physical domain (e.g., `0–15` for 15-corner counts).
- Store final submission figures under the manuscript's `figures/` directory;
  never `\includegraphics` from temporary output paths.

### Point-label alignment (prevent overflow before visual QA)

For scatter / Pareto / annotated marker plots, choose horizontal alignment from
the marker's **relative x position inside the axes** rather than hard-coding
`ha="left"`:

| Marker location in x-span | Prefer `ha=` | Why |
|---------------------------|--------------|-----|
| Left third of the plot | `left` | Label grows into the axes (rightward) |
| Right third of the plot | `right` | Label grows into the axes (leftward) |
| Middle third | `center` (or local override) | Avoids favoring one spine |

Apply the same rule vertically near top/bottom spines (`va="top"` / `va="bottom"`).
Use `point_label_ha(x, x_min, x_max)` from `scripts/plot_publication.py` after
axis limits are finalized.

### Cross-Figure Typography and 1:1 Print Scaling

Apply one unified typography contract across **all** figure types (data plots,
architecture/flow SVGs, transistor schematics, and GDSII layouts), verified at
**final rendered size in the compiled PDF**:

- **Single font family**: Use **Arial** (sans-serif) across every figure for crisp
  legibility at `6–7 pt` and clean visual separation from Times body text. Pair
  Matplotlib math text with `mathtext.fontset = "stixsans"` and ensure zero
  unintended fallback fonts (`DejaVuSerif`, `OpenSymbol`, etc.) via `pdffonts`.
- **True 1:1 physical width**: Export vector PDF/SVG figures at exact IEEE target
  width (`3.50 in` / `252 pt` single-column, `7.16 in` / `515.5 pt` double-column)
  using explicit `subplots_adjust` or `constrained_layout` instead of
  `bbox_inches="tight"` width cropping, so LaTeX inclusion stays near `1.0×`.
- **Three rendered size tiers** (relative to IEEE `10 pt` body and `8 pt`
  captions; avoid scattered fractional sizes):
  - **Tier 1 (`8 pt`)**: panel titles `(a)/(b)` on a collinear bottom baseline,
    axis titles (`xlabel`/`ylabel`), and major flow-stage headers.
  - **Tier 2 (`7 pt`)**: tick labels, primary diagram text, and main callouts.
  - **Tier 3 (`6 pt`)**: legends, secondary annotations, and layout rail labels
    (**hard legibility floor: `>= 5.0–5.5 pt`** after all nested SVG/LaTeX scaling).

### Matplotlib Publication Style (`scripts/plot_publication.py`)

Import `PALETTE`, `figsize_publication()`, `apply_publication_style()`,
`point_label_ha()`, and `savefig_publication()` from `scripts/plot_publication.py`:

- **Canvas**: 1:1 physical IEEE widths (`SINGLE_COL_IN = 3.50`,
  `DOUBLE_COL_IN = 7.16`), exported as vector PDF (with optional 300-dpi PNG
  preview) and `pdf.fonttype = 42` TrueType embedding.
- **Typography**: Arial + `stixsans` math, strict `8 / 7 / 6 pt` hierarchy.
- **Stroke & marker weights**: `axes.linewidth = 0.65`, `lines.linewidth = 1.1`,
  `lines.markersize = 4.5`, inward ticks on all four spines, subtle light grid
  (`#dcdcdc`, `0.35 pt`).
- **Palette**: 5 print-friendly semantic colors (`blue`, `red`, `green`, `amber`,
  `gray`, plus `purple`/`black`), consistent across plots and diagrams.
- **PASS/FAIL grids**: Use `draw_pass_fail_heatmap()` with discrete red/green
  patch legend (skip generating a heatmap when all entries pass—report in text).

### Non-Matplotlib IC / EDA Vector Figures

- **Architecture / CAD flow diagrams (SVG → PDF)**: Author in 1:1 `pt` coordinates
  (`width="515.5pt"` or `"252pt"`), convert with exact 72-dpi scaling
  (`rsvg-convert -d 72 -p 72 -f pdf`), use proper math/Unicode symbols (`≤`, `≠`,
  `→`, `±`, `×`, `∅`, `°C`—never raw ASCII `<=`, `!=`, `->`, `A=0`), route
  multi-branch connections orthogonally, and check real glyph widths against box
  borders so text never touches rounded-rectangle strokes.
- **Transistor-level schematics**: Verify schematic-to-SPICE structural parity
  before inclusion; distinguish thick- vs. thin-oxide gates, asymmetric HV
  terminals (`D ≠ S`), and explicit 4th-terminal body ties (`Pin B`) consistently;
  keep device designators adjacent to their own transistors with zero wire
  overlap and printed size `>= 5.0 pt`.
- **Physical layout / GDSII renders**: Externalize power-rail labels (`VDDL`,
  `VSS`, `VDDH`) into a dedicated outer margin with short leader ticks rather than
  printing text over metal/vias; match every rendered layer color 1-to-1 with the
  layer swatch legend.

## 2. Tables

Tables should let reviewers audit operating conditions and quantitative comparisons
quickly.

High-value table types: prior-work capability comparison (`table*`), evaluation
setup / provenance breakdown, multi-arm ablation summary, and physical signoff /
reproducibility summary.

Table requirements:

- Use consistent precision and put units in headers or entries (do not repeat
  redundant `%` inside every cell if `(%)` sits in the header).
- Preserve readable column spacing (`\tabcolsep >= 2.5–3.0 pt`); wrap long text
  cells cleanly with two-line centered/left cells rather than crushing column gaps.
- Keep every row arithmetically self-consistent across columns and use explicit
  subtotal rows or `\multirow` for multi-row aggregations (never place a cross-row
  aggregate inside a single child row).
- State parameter provenance clearly (measured simulation/silicon vs. estimated).

For `threeparttable` `tablenotes` formatting, see
`ieee-manuscript-layout/reference.md` §2.

## 3. Caption Rules

Captions should be concise, scannable, and non-redundant with both the artwork
and the body prose:

- **Length target**: `1–2` short sentences (`~12–20` words for single-panel
  figures; `<= 35` words total for multi-panel figures).
- **What to include**: what is shown and any essential operating condition or
  statistical qualifier (`nominal` vs. `median`, `projected frontier`) not
  already visible inside the artwork.
- **What to omit**:
  - text, metrics, or panel subtitles already printed inside the figure (e.g.,
    cell areas, run counts, or full `(a)/(b)` panel headers drawn below each
    subplot);
  - full equations, methodology paragraphs, or claims invisible in the figure.

Example pattern:

```latex
\caption{Cross-node standard-cell migration and discrete drive-policy ablation.
(a)~Nominal pass rates by technology cohort. (b)~Four-PDK pass rates under
uniform, fixed-ratio, and role-aware sizing.}
```

Then use the body text (`ieee-manuscript-prose/reference.md` §4.1) to explain the
mechanism, full counts, and engineering implication.
