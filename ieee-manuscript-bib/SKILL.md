---
name: ieee-manuscript-bib
description: "Verifies and cleans IEEE bibliographies and performs two-tier citation auditing: L1 bibliographic metadata verification (primary printed header over upstream index records) and L2 full-text Ref-to-TeX claim verification against materialized papers/<slug>/{paper.md,analysis.md}, producing references_crosscheck_audit.md."
disable-model-invocation: true
---

# IEEE Manuscript Bibliography

## Canonical source

Read `reference.md` in this folder (local §1–§8). Section numbers are
**skill-local**; do not use legacy monolith §7.x from old guideline files.

## Purpose

Treat reference metadata as **technical content**. Never shorten or rewrite bib
fields only to save page space.

## Inputs

- `references.bib` (or `paper/reference.bib`)
- Cited keys and surrounding claim sentences from manuscript `*.tex`
- Materialized reference corpus: `papers/<slug>/{paper.md, analysis.md, provenance.json}` + `docs/PAPERS.md` (produced by `ieee-literature-pipeline` / `research-analyze-paper`)
- Optional local PDFs: `paper/references/<bibkey>.pdf`
- **Venue profile:** `ieee-venue-profiles` → citation density, trim uncited for pages, journal/conference naming policy

If `papers/<slug>/` does not yet exist locally:
- First check if the repo already archives its corpus on `origin/bib-corpus` and unpack it (`bash scripts/sync_papers_corpus.sh unpack`);
- Otherwise run **`ieee-literature-pipeline`** (reverse-backfill mode), keeping `papers/` gitignored on `main` and syncing `papers/<slug>/` to `origin/bib-corpus` (`bash scripts/sync_papers_corpus.sh pack --push`) so `main` never exceeds Overleaf's ~7 MB editable-text GitHub Sync limit.

## Two-Tier Verification Gate (L1 + L2)

Never treat L1 metadata checks as sufficient for L2 claim accuracy:

- **L1 — Bibliographic Metadata Gate:** Verify every cited entry's full tuple (`DOI`, `title`, ordered `author` list, `journal`/`booktitle`, `year`, `volume`, `number`, `pages`, `month`). When both exist, **primary printed document headers (`paper.md` / PDF page 1) override upstream index metadata** (Crossref / IEEE Xplore / OpenAlex), which can contain OCR truncations, wrong initials, dropped `Jr.` suffixes, or garbled compound surnames.
- **L2 — Full-Text `Ref-to-TeX` Claim Gate:** For every `\cite{...}` occurrence in `*.tex` (prose, equations, tables, captions), cross-check the attributed claim against `papers/<slug>/paper.md` and `analysis.md`:
  1. **Quantitative & formal accuracy:** equations, coefficients, signs, units, table values, and direction of change (guard against percentage/ratio inversions).
  2. **Scope & evidence status:** experimental setup, evaluation scope/regime/dataset/technology, and **measured vs. simulated vs. analytical** status.
  3. **Negative verification:** search `paper.md` directly to confirm the cited paper actually contains the attributed method, equation, or concept (0 hits = misattribution).
  4. **Fail-closed boundary:** If a paper is paywalled and lacks local full text (`metadata_only_paywalled`), mark it explicitly as `METADATA_VERIFIED / FULLTEXT_UNAVAILABLE` in `references_crosscheck_audit.md`, do not fabricate quotes, and do not leave unverified sole-source numeric claims resting on it.

## Execution workflow

1. **List cited keys** — Only verify and edit entries that appear in `\cite{...}` (`list_cited_keys.py`).
2. **L1 authoritative metadata check (§2)** — Confirm full `DOI`–`title`–`author`–`venue`–`year`–`pages` tuple, prioritizing the primary printed header in `papers/<slug>/paper.md` or PDF page 1 over upstream index dumps.
3. **L2 full-text claim audit (§9)** — Inspect every `\cite{...}` sentence/table cell in `*.tex` against `papers/<slug>/{paper.md,analysis.md}`. Fix misattributions, wrong numbers/equations, or simulated-as-measured errors directly in `*.tex`.
4. **Title & venue rules (§3–§4, §7)** — Preserve official publisher casing/hyphenation; apply venue-consistent conference `booktitle` style (compact acronym or IEEE Transactions `Proc. ...` form per `ieee-venue-profiles`) and consistent journal naming across the file.
5. **Author/year/pages & DOI hygiene (§5–§6)** — Fix placeholder pages; list all authors without `and others`; preserve `Jr.` suffixes and brace compound surnames; strip exporter noise; sync duplicates.
6. **Write `references_crosscheck_audit.md`** — Record per-entry L1/L2 status (`fulltext_verified`, `non_paper_verified`, `metadata_only_paywalled`), links to `papers/<slug>/{analysis.md,paper.md}`, itemized fixes, and explicit paywalled boundaries.
7. **Compile and inspect** — Build PDF and confirm zero BibTeX/LaTeX warnings and clean rendered references.

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
LAYOUT="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-manuscript-layout)"
bash "$LAYOUT/scripts/build_paper.sh"
```

## Templates

| Path | Purpose |
|------|---------|
| `templates/reference.bib` | **Starter** `paper/reference.bib` (`IEEEexample:BSTcontrol` only) |
| `templates/entry_examples.bib` | Commented journal/conference entry patterns (reference only) |

Installed into `paper/` by:

```bash
bash "$LAYOUT/scripts/init_paper_assets.sh" --bootstrap-tex
```

When adding entries, copy field style from `entry_examples.bib`, then verify
metadata per `reference.md` §2.

## Scripts

| Path | Purpose |
|------|---------|
| `scripts/list_cited_keys.py` | List `\cite{}` keys; `--bib` checks missing entries |

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
BIB="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-manuscript-bib)"

python3 "$BIB/scripts/list_cited_keys.py" \
  --bib paper/reference.bib
```

## Hard rules

- **Never** delete references or falsify metadata to fix page count.
- **Never** use Wikipedia or bare GitHub URLs in submission drafts unless
  explicitly temporary placeholders.
- One citation should not support unrelated claims in prose.

## Output

Write/update `references_crosscheck_audit.md` and report concisely:

```markdown
## Coverage (L1 + L2)
- fulltext_verified: N | non_paper_verified: M | metadata_only_paywalled: K

## L1 Bibliography changes
- [key]: [field corrected + primary source used]

## L2 Ref-to-TeX claim fixes
- [file:line / Table / Eq.]: [mismatch vs papers/<slug>/paper.md + fix]

## Unresolved / paywalled boundaries
- [key]: [FULLTEXT_UNAVAILABLE or missing DOI; what was checked]

## Suggested next skill
- ieee-manuscript-layout | ieee-manuscript-final-review
```