---
name: ieee-manuscript-revision
description: "Orchestrates end-to-end IEEE manuscript revision for circuit, device, modeling, EDA, and measurement papers using ieee-venue-profiles, ieee-manuscript-prose, figures, bib, layout, and final-review skills. Use when the user asks for a full paper polish, pre-submission revision pass, or multi-round internal review on IEEE LaTeX manuscripts."
disable-model-invocation: true
---

# IEEE Manuscript Revision (Orchestrator)

## Canonical source

Rules live in each sub-skill's `reference.md`. See
[guidelines-index.md](guidelines-index.md) for the full §-to-skill map.

## Purpose

Run an **ordered, topic-agnostic** revision pass on an existing IEEE LaTeX
manuscript (root `main.tex` or `paper/*.tex`).

## Inputs

- Main TeX (`main.tex`, `paper/main.tex`, or `0_main_*.tex`)
- Bibliography (`references.bib` or `reference.bib`)
- Active venue profile (`venue_profile.json` or user-specified venue)
- Optional: figure scripts (`figures/` or `paper/scripts/`)

## Sub-skills (read `SKILL.md` + `reference.md` before executing)

| Order | Skill | Role |
|-------|-------|------|
| 0 | Venue contract | `ieee-venue-profiles` (page limit, structure, bib policy) |
| 1 | Prose and claims | `ieee-manuscript-prose` (Claim Level, tone, punctuation) |
| 2 | Figures and captions | `ieee-manuscript-figures` (1:1 vector Arial, plot/caption hygiene) |
| 3 | Bibliography & Citations | `ieee-manuscript-bib` (L1 authoritative metadata + L2 full-text `Ref-to-TeX` claim audit against `papers/`, zero BibTeX warnings) |
| 4 | Layout and compile | `ieee-manuscript-layout` (typography, floats, build) |
| 5 | Final gate | `ieee-manuscript-final-review` (PDF raster audit + full checklist) |

## Execution contract

Run stages **in order**. Fix P0 blockers before downstream stages when feasible.

- **Review-only mode**: stop after Stage 5 and record findings without editing
  `.tex` or figure scripts.
- **Multi-round pre-submission audit loop** (recommended for journal drafts):
  store each internal review round under `reviews/round_k/{REVIEWS.md, RESPONSE.md}`
  with explicit baseline commit hash and P0/P1/P2 severity tags. On each new
  round, verify `.tex` source, compiled PDF pages, and underlying data directly
  rather than trusting the previous `RESPONSE.md`. After major evidence
  backfills, re-run the top-level `Claim Level` pass on Abstract, Contributions,
  and Conclusion.
- **Post-submission reviewer rebuttal**: use `ieee-manuscript-rebuttal` for
  external reviewer letters, change logs, and sentence-level blue tracked PDFs.

## Scripts

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
ROOT="$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh"
REVIEW="$(bash "$ROOT" ieee-manuscript-final-review)"

bash "$REVIEW/scripts/build_and_review.sh"
```

## Final deliverables

- Updated `*.tex`, `.bib`, `references_crosscheck_audit.md`, and `figures/` as needed (or `reviews/round_k/REVIEWS.md` in review-only mode)
- Readiness summary: page count, build/linter warnings, top residual risks, next action
