# ieee-writing skills

Canonical repository: [WeLET-chao/ieee-writing-skill](https://github.com/WeLET-chao/ieee-writing-skill).  
In [agent-skills](https://github.com/WeLET-chao/agent-skills), this group is mounted as the `ieee-writing/` git submodule.

IEEE-style manuscript workflows: literature → scoping → drafting → revision → submission.

**Naming:** `ieee-literature-*`, `ieee-manuscript-*`, `ieee-venue-*` — see [NAMING.md](NAMING.md).  
**Paths:** [PATH_MODE.md](PATH_MODE.md) · script index [ARTIFACTS.md](ARTIFACTS.md).

## End-to-end flow

```text
┌─ Literature (Phase A) ─────────────────────────────────────────────┐
│ ieee-literature-pipeline                                           │
│   → Siftra-First (siftra-research) OR ieee-literature-search       │
│   → research-analyze-paper (Siftra-First + PDF-Fallback, default)  │
│     [fallback: paper-pdf-fetch / MinerU analyze-research-paper]    │
│   → (optional) ieee-literature-synthesize                          │
│   [also supports reverse-backfill from an existing references.bib] │
└────────────────────────────────────────────────────────────────────┘
                              ↓
┌─ Drafting (Phase B) ─────────────────────────────────────────────┐
│ ieee-venue-profiles                                                │
│   → ieee-manuscript-scoping                                        │
│   → ieee-manuscript-layout (monolithic) OR ieee-manuscript-journal-tcad (split) │
│   → ieee-manuscript-prose / figures / layout / bib (L1 + L2)       │
└────────────────────────────────────────────────────────────────────┘
                              ↓
┌─ Revision (Phase C) ──────────────────────────────────────────────┐
│ ieee-manuscript-revision (incl. L1 bib + L2 Ref-to-TeX audit)      │
│   → ieee-manuscript-final-review (Source-to-TeX + Ref-to-TeX gate) │
│   → ieee-manuscript-rebuttal (after reviews)                       │
└────────────────────────────────────────────────────────────────────┘
```

External skills: `research-analyze-paper` (default Siftra-First + PDF-Fallback), `siftra-research` (MCP/HTTP catalog), `paper-pdf-fetch`, and optional `analyze-research-paper` (GPU MinerU layout backend) — see PATH_MODE.md.

## Skill map

### Literature (`ieee-literature-*`)

| Skill | Role |
|-------|------|
| `ieee-literature-pipeline` | Orchestrator |
| `ieee-literature-search` | Xplore search → PAPERS.md |
| `ieee-literature-synthesize` | Corpus-level synthesis (optional) |

### Manuscript (`ieee-manuscript-*`)

| Skill | Role |
|-------|------|
| `ieee-manuscript-scoping` | Writing plan + figure plan + scaffold |
| `ieee-manuscript-journal-tcad` | Split-file IEEE journal TeX bootstrap (optional) |
| `ieee-manuscript-prose` | Prose and claims |
| `ieee-manuscript-figures` | Figures and captions |
| `ieee-manuscript-layout` | Layout, compile, page trim |
| `ieee-manuscript-bib` | L1 bibliography hygiene + L2 full-text Ref-to-TeX claim audit |
| `ieee-manuscript-revision` | Full revision orchestrator |
| `ieee-manuscript-final-review` | Pre-submission gate |
| `ieee-manuscript-rebuttal` | Reviewer letter, change log, sentence-level blue tracked PDF |

### Venue (`ieee-venue-*`)

| Skill | Role |
|-------|------|
| `ieee-venue-profiles` | Venue JSON profiles + calibration |

## Quick start

Literature:

```bash
ieee-literature-pipeline
```

New manuscript:

```bash
ieee-venue-profiles → ieee-manuscript-scoping → ieee-manuscript-layout  # or journal-tcad for split TeX
```

Revision:

```bash
ieee-manuscript-revision
```

## Environment setup

| Skill | Setup |
|-------|--------|
| `ieee-literature-search` | `bash scripts/setup.sh` |
| `paper-pdf-fetch` | `bash paper-pdf-fetch/scripts/setup.sh` (agent-skills root) |
| `research-analyze-paper` | Siftra-First (stdlib-only, zero GPU) + optional `scripts/setup.sh` for PDF-Fallback |
| `analyze-research-paper` | optional GPU MinerU layout backend (see `paper-pipeline` README) |

Most other skills are markdown/shell workflows without a shared venv.

## Working assumptions

- Default workspace: `paper/` layout under a consumer git repo.
- Run `ieee-venue-profiles` early so downstream skills share venue constraints.
