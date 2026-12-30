---
name: ieee-literature-pipeline
description: "Orchestrates Siftra-First literature discovery, full-text materialization (research-analyze-paper), reverse-backfill from existing references.bib, and optional corpus synthesis for IEEE manuscript repos. Keeps unpacked papers/<slug>/ gitignored on main and synced to the isolated bib-corpus branch (<7 MB Overleaf editable-text safe) while tracking docs/PAPERS.md on main."
disable-model-invocation: true
---

# IEEE Literature Pipeline

## Paths

Default layout (override root/subpaths for standalone manuscript repos, e.g. `papers/<slug>/` + `docs/PAPERS.md` at repo root):

| Path | Role | Git tracking (`main` vs `bib-corpus`) |
|------|------|--------------|
| `docs/PAPERS.md` + `references_crosscheck_audit.md` | Literature index & L1/L2 audit matrix | **Tracked on `main`** |
| `scripts/sync_papers_corpus.sh` | Zero-checkout `unpack` / `pack [--push]` sync script | **Tracked on `main`** |
| `papers/<slug>/{paper.md,analysis.md,provenance.json,...}` | Verbatim full text & 19-section strict digest | **Gitignored on `main`**; **tracked on `bib-corpus` branch** |
| `papers/<slug>/paper.pdf`, `figures/*.png`, `audit_pages/` | Local PDF & Pass-0 binary caches | **Gitignored everywhere** |

> **CRITICAL OVERLEAF GITHUB-SYNC RULE (< 7 MB Editable-Text Ceiling Across History):**
> **NEVER commit `papers/<slug>/*.md` or `*.json` onto `main`** (not even temporarily and deleting later, because Overleaf GitHub Sync replays intermediate commits and blocks any repo whose commit history crosses ~7 MB of editable plain text). Keep `papers/` in `.gitignore` on `main`, materialize `papers/<slug>/` on local disk for full-text agent auditing, and sync it to the isolated `bib-corpus` branch via `bash scripts/sync_papers_corpus.sh pack --push` (and restore on any fresh clone via `bash scripts/sync_papers_corpus.sh unpack`).

Skill root (repo-local):

```bash
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
PAPERS_MD="$REPO_ROOT/docs/PAPERS.md"
```

See [PATH_MODE.md](../PATH_MODE.md) for symlink and consumer-embedded paths.

## Sub-skills & Backend Routing (Siftra-First + Fallback)

| Step | Default (Siftra-First, zero GPU) | Fallback / Optional |
|------|----------------------------------|---------------------|
| 1 Search / Discovery | `siftra-research` MCP/HTTP (`capabilities` → `search_unified` / `search_papers` / `get_paper`) | `ieee-literature-search` (Xplore API / BibTeX import) |
| 2 Full-text Acquisition | `siftra-research` cached full text (`read_content` exhausting `next_cursor`) → `ensure_resources(wait_seconds=0)` (zero-polling; pace batch ensures sequentially to avoid 503 contention) | `paper-pdf-fetch` / institutional PDF download for non-Siftra or paywalled sources |
| 3 Analyze & Validate | `research-analyze-paper` (`materialize_siftra.py` stdlib-only, or PyMuPDF PDF-Fallback + `validate_analysis.py --strict`) | `paper-pipeline/analyze-research-paper` (optional GPU MinerU layout backend for complex scanned PDFs) |
| 4 Synthesize | `ieee-literature-synthesize` | (uses repo `_corpus/`; no venv required for extract) |

## Two Entry Modes

1. **Forward Literature Discovery (pre-drafting):** Search (`siftra-research` / `ieee-literature-search`) → dedupe into `PAPERS.md` → materialize/analyze via `research-analyze-paper` → optionally synthesize via `ieee-literature-synthesize`.
2. **Reverse-Backfill from Existing `references.bib` (pre-submission / revision):** Parse all cited BibTeX entries, deduplicate across manuscript repos by DOI / normalized title, and classify into 3 tiers:
   - **Journal & conference papers (acquired):** Full `research-analyze-paper` (`paper.md`, `analysis.md`, `provenance.json`) passing `validate_analysis.py --strict`.
   - **Non-paper references (books, technical manuals, standards, open-source PDKs/datasets):** Concise verified `paper.md` + `analysis.md` + `provenance.json` (`"source_backend": "non_paper_reference"`, `"strict_exempt": true`) grounded in official docs/local files.
   - **Unavailable paywalled papers (fail-closed):** Record `"source_backend": "metadata_only_paywalled"`, `"full_text_available": false` with verified Crossref/OpenAlex bibliographic metadata only — never fabricate full-text claims, and flag as `FULLTEXT_UNAVAILABLE` for L2 review.

## Typical commands

```bash
REPO_ROOT="$(git rev-parse --show-toplevel)"
cd "$REPO_ROOT"
ANALYZE="${RESEARCH_ANALYZE_PAPER:-$HOME/.cursor/skills/research-analyze-paper}"

# Path A (Siftra-First, stdlib-only): materialize Siftra payload -> paper.md + provenance.json
python3 "$ANALYZE/scripts/materialize_siftra.py" payload.json \
  --out-dir "$REPO_ROOT/papers/<slug>"
# After writing analysis.md + Pass 2/3 audits:
python3 "$ANALYZE/scripts/validate_analysis.py" "$REPO_ROOT/papers/<slug>" --strict

# Path B (PDF-Fallback): local paper.pdf -> paper.md + figures/tables + audit_manifest.json
bash "$ANALYZE/scripts/analyze_paper_batch.sh" \
  /path/to/paper.pdf "$REPO_ROOT/papers"

# Index check across all materialized papers
python3 "$ANALYZE/scripts/validate_analysis.py" "$REPO_ROOT/papers" --index

# Optional: Xplore API search (if Siftra is unavailable)
AGENT_SKILLS="${AGENT_SKILLS:-$REPO_ROOT}"
SKILL="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-literature-search)"
"$SKILL/scripts/run_python.sh" "$SKILL/scripts/search_ieee.py" \
  --query '("analog synthesis" AND CMOS AND topology)' \
  --start-year 2020 --max-records 20 --format markdown

# Corpus synthesis (after many analysis.md files exist)
SKILL="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-literature-synthesize)"
python3 "$SKILL/scripts/extract_corpus.py" "$REPO_ROOT/papers"
```

## Handoff to manuscript skills

- L1 bibliography hygiene & L2 full-text `\cite{...}` claim cross-checking → `ieee-manuscript-bib` (`references_crosscheck_audit.md`)
- Intro / related work → `ieee-manuscript-prose`
- Pre-submission gate (Source-to-TeX + Ref-to-TeX) → `ieee-manuscript-final-review`
- Figures from analyzed papers → do not `\includegraphics` vendor extracts; regenerate for claims

## Notes

- Prefer **`siftra-research` + `research-analyze-paper`** as the default zero-GPU pipeline; keep `paper-pdf-fetch` and GPU MinerU `analyze-research-paper` as explicit fallbacks.
- Never loop-poll Siftra HTTP 202 queues; submit `ensure` with `wait_seconds=0`, pace batch requests sequentially, save `request_id` receipts, and report queue ETA transparently.
- Keep `research-analyze-paper` as an external single-source-of-truth skill rather than duplicating its scripts inside `ieee-writing/`.