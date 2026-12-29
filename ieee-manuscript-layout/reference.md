# IEEE LaTeX Typography and Layout

Topic-agnostic rules for IEEE conference and journal papers. Skill:
`ieee-manuscript-layout`.

For semicolon, em-dash (`---`), and causal prose rules, see the single canonical
source in `ieee-manuscript-prose/reference.md` §4.2–§4.3.

## 1. IEEE LaTeX Typography

- Number–unit spacing: use `~` or `\,` (e.g., `5\,ns`, `0.5~mV`), never break a
  value from its unit across lines.
- Ranges and paired metrics: use en dashes `--` (e.g., `1--5`, `0.02--0.10\,s`,
  `delay--power`).
- Percentages: `45.9\%` (no space before `\%`).
- Micro-units: load `\usepackage{textcomp}` and write upright `\text{\textmu m}`,
  `\text{\textmu W}` rather than italic math `$\mu$`.
- Notation: keep symbol definitions stable across abstract, text, figures, and
  tables; expand acronyms on first body mention; strip all repository-local
  paths and script names from submission prose.

## 2. Float, Table, and Layout Rules

IEEE two-column layout is sensitive to float placement; blank gaps usually stem
from over-constrained floats rather than prose length.

- Avoid `[H]` pinning in two-column layouts; prefer `[!t]` for figures/tables.
- Use `figure*` / `table*` only when full width is genuinely required, and avoid
  stacking three or more floats onto one page.
- Never fix page budget by falsifying or deleting required reference metadata.
- Do not crush `\tabcolsep` below `~2.5 pt` just to silence `Overfull \hbox`
  (wrap long cells into clean two-line `\tcell` / `p{...}` blocks instead).

If a manuscript exceeds its hard page limit, trim in order:
1. Remove redundant prose (coordinate with `ieee-manuscript-prose`).
2. Merge repeated sentences across sections.
3. Trim weak uncited references (`ieee-manuscript-bib`).
4. Rebalance float placement and order.
5. Reduce figure height/width only while maintaining `>= 6 pt` rendered labels.
6. Last resort: reassess venue page target.

### Short captions and `tablenotes`

Keep `\caption{...}` concise (object + metric family + scope). Place column
definitions, operating conditions, and metric formulas inside
`\begin{tablenotes}` under `threeparttable` (one sentence per `\item`, using
column/symbol notation rather than colloquial prose; avoid meta claim-scope
asides inside table notes).

## 3. Build Commands

Use the auto-detecting build script (works for both root `main.tex` and
`paper/*.tex`):

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
LAYOUT="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-manuscript-layout)"
bash "$LAYOUT/scripts/build_paper.sh"
```

Override with `PAPER_DIR=. MAIN_TEX=main.tex` when needed. After a successful
build, `.latexmkrc` cleans intermediate files automatically.
