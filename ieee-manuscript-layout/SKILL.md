---
name: ieee-manuscript-layout
description: "Fixes IEEE LaTeX typography, float placement, and page-limit layout for circuit, device, modeling, EDA, and measurement manuscripts: number-unit spacing, ranges, textcomp micro-units, semicolon/dash hygiene, float specifiers, and ordered page-reduction steps. Use when the PDF is over page limit, has float holes, or needs IEEEtran typesetting cleanup."
disable-model-invocation: true
---

# IEEE LaTeX Layout and Typography

## Canonical source

Read `reference.md` in this folder (local §1–§3). Visual checklist:
`ieee-manuscript-final-review/reference.md` §1–§2.

## Purpose

Fix **compiled PDF layout** and IEEE typography without damaging technical
content or bibliography integrity.

For **IEEE TCAD journal** document structure (split TeX, section narrative,
tables/algorithms, conference→journal migration), use
`ieee-manuscript-journal-tcad` first; then apply this skill for typography and
float cleanup.

**Always resolve the active venue profile** (`ieee-venue-profiles`) before
layout work — defaults in this skill assume short conference unless overridden.

## Inputs

- Main TeX (`main.tex`, `paper/main.tex`, or `0_main_*.tex`) and includes
- `.latexmkrc` (intermediate cleanup)
- Target page count from `ieee-venue-profiles` or user

## Typography pass (§1)

- Follow `ieee-manuscript-layout/reference.md` §1 (number–unit spacing, en-dash
  ranges `--`, percentages `\%`, upright `\text{\textmu m}` / `\text{\textmu W}`,
  acronym expansion, zero repo-local paths).
- Apply semicolon and em-dash (`---`) hygiene from the single canonical source
  in `ieee-manuscript-prose/reference.md` §4.2 (report any remaining non-comment
  body `---` to the user).

## Float pass (§2)

- Reduce `[H]` usage; prefer `[!t]` for two-column floats
- Use `figure*` only when full width is required
- Check section affinity for wide floats
- **Do not** fix layout by editing reference metadata
- **Table captions:** keep short (what the table is). Move definitions, parameter
  settings, metric formulas, and claim-scope notes into `\begin{tablenotes}...`
  under `threeparttable` (or an equivalent short note block). Do not paste
  methodology paragraphs into `\caption{...}`.

## Page-limit reduction order (§2)

When over the target page count, apply in order:

1. Remove redundant prose (coordinate with `ieee-manuscript-prose`)
2. Merge repeated sentences
3. Remove weak uncited references (`ieee-manuscript-bib`)
4. Adjust float placement and order
5. Reduce figure width only if readability remains acceptable
6. Last resort: reassess whether the page target is realistic

## Scripts and templates

| Path | Purpose |
|------|---------|
| `templates/PAPER_LAYOUT.md` | **`paper/` folder conventions** |
| `templates/main.tex` | IEEE conference preamble + section skeleton |
| `templates/IEEEtran.cls` | IEEE class (sync to `paper/` via init script) |
| `templates/IEEEabrv.bib` | Abbreviated journal strings |
| `templates/.latexmkrc` | Build PDF + remove intermediates on success |
| `scripts/init_paper_assets.sh` | Create `paper/` tree + install templates |
| `scripts/build_paper.sh` | `latexmk -pdf` + page count |

Starter `reference.bib`: `ieee-manuscript-bib/templates/reference.bib`

Initialize a new paper tree:

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
LAYOUT="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-manuscript-layout)"

bash "$LAYOUT/scripts/init_paper_assets.sh" --bootstrap-tex
```

## Build workflow

```bash
bash "$LAYOUT/scripts/build_paper.sh"
```

## Output

```markdown
## Layout changes
- [file]: [float/typography/page fix]

## Page count
- Before: N | After: M | Target: T

## Residual layout risks
- [hole / overlap / unreadable figure]

## Suggested next skill
- ieee-manuscript-final-review
```