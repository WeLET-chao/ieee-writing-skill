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

### Five Core Visual Aesthetics & Information-Hierarchy Laws (Mandatory)

1. **Element-Matched Color Hierarchy (Lines vs. Bars vs. Pareto vs. Block Diagrams)**:
   - **Block / Architecture Diagrams**: Keep **80%+** of structural containers, borders, wires, and text in **black / white / neutral gray** (`#ffffff`, `#f6f7f9`, `#888888`, `#333333`, `#111111`), reserving primary accent blue/red strictly for proposed core modules, closed-loop feedback paths, and physical conflict/fault gates (never rainbow pastel stage columns).
   - **Multi-Curve Line / Waveform Plots (`1–1.3 pt` strokes)**: Use crisp MATLAB/JSSC high-contrast primaries (`#0000FF` blue, `#FF0000` red, `#008000` green, `#7030A0` purple, `#EA700D` orange, `#000000` black / `#666666` gray) paired with distinct linestyles.
   - **Grouped Bar Charts (large filled rectangles)**: Avoid clashing multi-hue neon blocks; use **single-hue lightness progression (`B1`: `#D6E6F4` → `#6BAED6` → `#08519C`)** or **gray + steel-blue + crimson/navy (`B4`: `#E0E0E0` / `#3B73B9` / `#CC2222`)**.
   - **Pareto / FoM Scatter Plots**: Plot all prior-art references in **black/gray hollow or filled geometric markers (`□`, `○`, `△`, `◇`)** and highlight **only `Ours`** in **1–2 primary emphasis colors (`#FF0000` red and/or `#0000FF` blue)**.
2. **JSSC-Grade Mechanism Highlights & Non-Overlapping Current Lanes on Transistor Schematics**:
   - Keep base conducting transistors and wires in crisp `#000000` black on a pure `#FFFFFF` white background; **never fill schematic dashed callout boxes with pastel background tints (`fill="none"` mandatory)** and never hang verbose colored slogan banners above schematics.
   - Combine `#CCCCCC` light-gray dimming for off-state transistors/branches, `#888888` or `#0000FF`/`#FF0000`/`#008000` `fill="none"` dashed sub-block boxes, and direct `#0000FF` / `#FF0000` / `#008000` coloring of governing transistors, key nodes/wires, or miniature rising/falling step-edge glyphs.
   - **Dedicated Current-Arrow Lane Rule**: Draw branch current arrows (`#FF0000` pull-up/charging or fault, `#0000FF` pull-down/discharging) as clean straight solid/dashed arrows inside an **open lane between the transistor channel and its shifted designator label (`M_xx`)** (or parallel open whitespace), **never crossing over wires, gate taps, or transistor labels**.
3. **Virtuoso / KLayout Mask-Hatch Standard for Physical GDSII Layouts**:
   - Never render standard-cell or macro GDSII layouts as opaque flat solid blocks or muddy pastel N-well backgrounds that hide underlying diffusion, poly gates, and contacts.
   - Render on a clean `#FFFFFF` background with thin N-well/row outlines (`fill="none"`), translucent vector hatching (`P+ Active` magenta `xxxx`, `N+ Active` green `////`, `Poly` red `////`, `Metal 1` blue `////`, `Metal 2` purple `\\\\`), solid bright gold-orange (`#FF9800`) contact/via squares, bold red (`#CC1111`) in-rail/pin labels (`VDDH`, `VSS`, `VDDL`, `IN`, `OUT`) with crisp white halo, and blue (`#0022CC`) `<|-|>` width/height dimension rulers placed clear of the bottom rail.
4. **Zero Artificial Panel Divider Lines**:
   - Never draw cross-hair or vertical/horizontal grid hairlines (`<line .../>` dividers or card boxes) between `(a)`, `(b)`, `(c)`, `(d)` sub-panels. Separate sub-panels purely through generous whitespace and collinear axes/baselines.
5. **Index-Only In-Figure Panel Labels (`(a)`, `(b)`, `(c)`, `(d)`)**:
   - Inside multi-panel figures (schematics, Matplotlib plots, GDS layouts, and multi-part block diagrams), print **only the bare panel index `(a)`, `(b)`, `(c)`, `(d)`** (`8 pt` Arial, centered on a collinear bottom baseline), never full English subcaption sentences that duplicate the LaTeX `\caption{(a)... (b)...}` below. (For GDS layouts, keep any per-cell process tag above the layout to 2–3 words such as `IHP 130 nm`.)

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

Import `PALETTE`, `SPINE_LW`, `CURVE_LW`, `BAR_EDGE_LW`, `MARKER_EDGE_LW`,
`figsize_publication()`, `apply_publication_style()`, `point_label_ha()`, and
`savefig_publication()` from `scripts/plot_publication.py`:

- **Canvas**: 1:1 physical IEEE widths (`SINGLE_COL_IN = 3.50`,
  `DOUBLE_COL_IN = 7.16`), exported as vector PDF (with optional 300-dpi PNG
  preview) and `pdf.fonttype = 42` TrueType embedding.
- **Typography**: **Arial Bold** (`font.weight = "bold"`, `axes.labelweight = "bold"`)
  + bold Arial math (`mathtext.fallback = "stixsans"`, zero `CM`/`LM` leaks),
  strict `8 / 7 / 6 pt` hierarchy.
- **Stroke & marker weights**: `axes.linewidth = 1.20 pt`, inward ticks on all
  four spines (`1.10 pt` major, `0.80 pt` minor), `lines.linewidth = 1.55 pt`,
  `BAR_EDGE_LW = 0.80 pt`, `MARKER_EDGE_LW = 1.00 pt`, subtle dashed/dotted grid
  (`#cccccc`, `0.55 pt`).
- **Agent-crafted visual callouts (creative judgment, not scripted templates)**:
  Shared plotting utilities define only base style mechanics; **do not** enforce
  fixed annotation helper macros or mechanical per-subplot quotas (which produce
  repetitive ovals on every panel). Instead, inspect the rendered 300-dpi plot
  and exercise editorial judgment: add bespoke operating-point readouts, knee
  callouts, threshold lines, or gain arrows **only where they clarify the specific
  physical mechanism and fit the plot's natural whitespace**, varying visual
  form organically across figures and leaving self-explanatory charts clean.
- **Palette**: Split by visual element type (MATLAB primaries `#0000FF/#FF0000/#008000/#7030A0/#EA700D`
  for curves/schematics, `B1` single-hue blue or `B4` gray/steel-blue/crimson for
  grouped bars, and B/W/Gray baselines + `#FF0000/#0000FF` `Ours` for Pareto scatters).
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
