# Visual PDF Review and Final Checklist

Topic-agnostic rules for IEEE conference and journal papers. Skill:
`ieee-manuscript-final-review`.

## 1. Visual and PDF Review

Before calling a paper ready, perform a visual review of the compiled PDF.

Check:

- page count,
- unresolved references or citations,
- overfull boxes,
- text overlap,
- figure readability,
- caption proximity,
- legend readability,
- table scaling,
- last-page column balance,
- whether references spill unexpectedly,
- whether float order is acceptable for the paper length.

Compile and rasterize pages via the auto-detecting scripts (works for root
`main.tex` or `paper/*.tex`):

```bash
AGENT_SKILLS="${AGENT_SKILLS:-$(git rev-parse --show-toplevel)}"
REVIEW="$(bash "$AGENT_SKILLS/ieee-writing/scripts/skill_root.sh" ieee-manuscript-final-review)"
bash "$REVIEW/scripts/build_and_review.sh"
pdfinfo main.pdf | grep -E '^Pages:'
pdffonts main.pdf
```

Do not rely only on LaTeX exit status. A PDF can compile successfully and still
have float holes, label collisions, or unintended fallback fonts.

## 2. Final Revision Checklist

- [ ] Abstract claims appear in the results section.
- [ ] Introduction citations are grouped by purpose.
- [ ] Contribution statements are specific and evidence-backed.
- [ ] Top-level claim-slot audit (Abstract, Contributions, Conclusion) re-run
      after the final evidence backfill (`ieee-manuscript-prose/reference.md`
      §2 `Claim Level`): passes Expert, So-what, Number-placement, and
      Consistency tests; no cross-variant headline metric splicing under one
      subject; any component tied on the primary metric is attributed
      explicitly to its actual benefit/trade-off dimension (distinguishing
      significant gains from directional trends) rather than bundled with
      primary-metric gains, with no unverified module claimed as validated;
      identical qualitative protocol/regime labels and technology counts across
      Abstract, tables, body, and Conclusion.
- [ ] Each figure has readable axes, units, legends, and caption.
- [ ] Cross-figure typography audit: all figures share one consistent font
      family without unintended fallback fonts (`pdffonts`), vector figures are
      included near `1:1` physical width without severe scaling distortion, and
      post-scale labels follow the 3-tier hierarchy (`8 / 7 / 6 pt`, floor
      `>= 5.5 pt`, titles not exceeding `8 pt` captions).
- [ ] Each table has units, precision consistency, and provenance when needed.
- [ ] Table rows are arithmetically self-consistent across columns (evaluated
      $n \le$ subtotal $\le$ total, percentage deltas match exact $k/n$, and
      reported CI widths agree with row denominators).
- [ ] Source-to-TeX data audit: every table and abstract headline number matches
      the underlying result artifact (JSON/CSV/log) in field semantics (measured
      vs. estimated), evaluation grid/setup, denominator, and sub-item breakdown
      sums.
- [ ] Small-sample statistical tests (e.g., $n \le 10$) use exact permutation
      or exact tests rather than unlabeled asymptotic normal $p$-values.
- [ ] Claims are bounded to demonstrated evidence; on multi-round revisions,
      claims and numbers were verified directly in the updated `.tex` source
      and underlying data rather than relying solely on a response memo.
- [ ] Figure-discussion prose follows `ieee-manuscript-prose/reference.md` §4.1
      (`shows`/`presents`, no informal `plots ... so ...` chains).
- [ ] Body text and captions avoid semicolon-chained sentences
      (`ieee-manuscript-prose/reference.md` §4.2).
- [ ] Methodology and results use goal-oriented phrasing where helpful
      (`ieee-manuscript-prose/reference.md` §4.3), without stiff
      `reports ... only` disclaimers.
- [ ] Reference metadata is official and unchanged for layout purposes.
- [ ] Cited `paper/reference.bib` entries were checked against DOI/Crossref,
      OpenAlex, or local PDF title pages.
- [ ] Conference `booktitle` fields use standard acronyms such as `IEEE ISCAS`,
      `IEEE IFETC`, and `IEEE ESSDERC`, without year or `Proceedings of ...`
      wording.
- [ ] Titles, authors, pages, volume, issue, year, and DOI match official records.
- [ ] Journal names are consistent (full titles **or** abbreviations per
      `ieee-manuscript-bib/reference.md` §7); abbreviation is optional layout only.
- [ ] Duplicate BibTeX keys for the same paper are absent or fully synchronized.
- [ ] No repository-local paths remain in manuscript prose.
- [ ] Number-unit, range, percentage, and notation formatting are consistent.
- [ ] PDF page count matches the target.
- [ ] Rendered PDF pages have no large unexplained holes or overlaps.
- [ ] The final PDF was checked visually after the last LaTeX change.
