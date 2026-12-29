# References and Bibliography Hygiene

Topic-agnostic rules for IEEE short papers. Skill: `ieee-manuscript-bib`.

**Templates:** `templates/reference.bib` (starter for `paper/`), `templates/entry_examples.bib`
(journal/conference field patterns). Install starter via
`ieee-manuscript-layout/scripts/init_paper_assets.sh --bootstrap-tex`.

## 1. Principles

Reference metadata is technical content, not layout filler.

Do not change reference titles, authors, journal/conference names, years, pages,
or volume information simply to save space. If a bibliography is too long:

- remove unnecessary references,
- merge weak citation groups,
- shorten prose around citations,
- improve float placement,
- optionally switch journal names to a **consistent abbreviated style** (§7),
- or accept an additional page if the venue allows it.

Preferred reference sources:

- peer-reviewed journals and conferences,
- standard textbooks,
- official tool or model documentation,
- canonical process/design-kit/model papers.

Avoid relying on Wikipedia, unsourced web pages, or bare GitHub links in a
submission draft unless they are temporary placeholders.

Citation placement should make the role of each reference clear. Do not make
one citation support unrelated claims. Cite the original paper for every core
algorithm or quality metric used in the method, and verify prior-work mechanism
descriptions against the original paper rather than secondary summaries.

## 2. Verify Metadata Against Authoritative Sources (L1 Gate)

Before finalizing `references.bib` (or `paper/reference.bib`), verify every
**cited** entry against authoritative sources in this precedence order:

1. **Primary printed document header** (first page of `papers/<slug>/paper.md`
   or local PDF) — authoritative whenever available; overrides secondary index
   records on author spelling/initials, `, Jr.` suffixes, compound surnames,
   and exact conference titles (upstream Crossref/IEEE Xplore records for older
   scanned articles can contain OCR truncations or wrong initials),
2. publisher landing page / DOI / Crossref record,
3. verified indexed literature catalogs (e.g., Siftra) or OpenAlex.

Verify the full identity tuple (`DOI` -> `title`, `first author`, `venue`,
`year`): a resolvable DOI can still point to a different paper than the cited
title or author, so never rely on DOI reachability alone.

Do not rewrite titles, author names, pages, volume, issue, year, or conference
names from memory, from another agent's summary, or to make entries look more
uniform. If metadata was changed without permission, restore the official
record.

Minimum fields to check for each cited entry:

- `title`
- `author`
- `journal` or `booktitle`
- `year`
- `volume`, `number` when applicable
- `pages`
- `month` when known
- `doi` when available

Common errors to catch:

- wrong first-author given name,
- placeholder pages such as `1-1` or `1-14` for published journal articles,
- IEEE Early Access placeholders (`volume = {PP}`, `number = {99}`,
  `pages = {1--1}`) left uncleaned instead of omitting them and adding
  `note = {Early Access}`,
- non-ASCII curly quotes or raw accented characters copied from publisher
  exports that break `pdflatex`/`bibtex`,
- missing `volume` or `issue`,
- conference `booktitle` copied from Crossref as `Proceedings of the Nth ...`,
- title capitalization or hyphenation drift,
- duplicate keys for the same paper with inconsistent metadata.

## 3. Title Formatting Rules

Use the official publisher title unless the venue explicitly requires a local
house style. In practice, IEEE records usually imply these conventions:

- preserve official acronym casing, e.g., `VCO-Based`, `LTPS-TFT`, `IGZO-TFT-PDK`,
- use `With` / `Using` rather than lowercased function words when that matches
  the official title,
- use hyphenated compound modifiers, e.g., `Thin-Film`, `N-Type-Only`,
- do not append editorial suffixes such as `[TFT based]` unless they appear on
  the official title page.

Examples of title corrections:

- `Generalized Rapid TFT Modeling ... with Thin Film Transistors`
  -> `Generalized Rapid TFT Modeling ... With Thin-Film Transistors`
- `A 10.23-bit ENOB ... VCO-based ADC with ...`
  -> `A 10.23-Bit ENOB ... VCO-Based ADC With ...`
- `Flexible semiconductor devices: fingerprint sensor ... [TFT based]`
  -> `Flexible Semiconductor Devices: Fingerprint Sensor and Electrophoretic Display on Plastic`

When Crossref and the PDF disagree, prefer the PDF title page for conference
papers and the publisher/journal landing page for journal articles.

## 4. Conference `booktitle` Format

Choose **one file-consistent style** matching `ieee-venue-profiles` (do not mix
styles within the same `.bib`):

- **Compact acronym style** (default for short conference papers / space-bound
  drafts): standard acronym without year or proceedings numbering:

```bibtex
booktitle = "{IEEE ISCAS}",
booktitle = "{IEEE IFETC}",
booktitle = "{IEEE A-SSCC}",
booktitle = "{IEEE ISSCC}",
booktitle = "{IEEE ESSDERC}",
booktitle = "{IEEE ESSCIRC}",
booktitle = "{IEEE CICC}",
booktitle = "{IEEE BioCAS}",
booktitle = "{IEEE NEWCAS}",
booktitle = "{IEEE IRPS}",
```

- **Standard IEEE Transactions proceedings style** (when required by a journal
  profile or reviewer feedback): standard IEEE abbreviated proceedings title
  without year or ordinal numbering, e.g.
  `Proc. {IEEE} Int. Rel. Phys. Symp. ({IRPS})`,
  `Proc. Eur. Solid-State Device Res. Conf. ({ESSDERC})`.

In either style, avoid raw Crossref dumps such as
`Proceedings of the 34th ...` or embedding the publication year inside
`booktitle`.

For non-IEEE conferences, use the conventional acronym or standard proceedings
abbreviation directly (e.g., `{DATE}`, `{OECC}`, `{SBCCI}`, `{VDAT}`), without
adding an `IEEE` prefix unless the event is actually IEEE-sponsored.

## 5. Author, Year, and Page Consistency

Author lists must match the official record, including:

- given-name spelling,
- missing `and` between authors,
- consistent brace protection for surnames, e.g., `Yongfu {Li}`,
- full author lists with no hardcoded `and others` (let
  `IEEEexample:BSTcontrol` handle truncation uniformly).

Year should reflect the official publication record. If the BibTeX key says
`Lou_2024_TFT` but the journal issue is dated 2025, keep the key if needed for
stable citations, but set the `year` field to the published year unless the
venue requires online-publication year.

Replace placeholder page ranges with the final published range, for example:

- journal article: `3524-3537`, not `1-14`
- dataset/descriptor article: `27-32`, not `1-7`
- express brief: `359-363`, not `1-5`

## 6. DOI, Abstract, and Duplicate Entries

Add `doi = {...}` to cited entries whenever a DOI exists.

Optional `abstract` fields are allowed for internal bibliography maintenance, but
only when copied from the official paper or publisher record. If added:

- convert LaTeX to plain text,
- do not paraphrase or summarize unless clearly marked as internal notes,
- do not let abstract insertion become an excuse to alter the title or venue.

Avoid duplicate BibTeX keys for the same paper. If legacy aliases must remain,
ensure title, authors, venue, pages, year, and DOI stay identical across keys.

Remove exporter noise when it is not needed for BibTeX, such as:

- `keywords = {...}` copied from IEEE Xplore,
- `ISSN = {...}`,
- malformed author lists copied directly from metadata dumps.

## 7. IEEE Journal Names (Full Title vs Abbreviation)

**Full official journal titles are valid** and are often the safest default when
metadata is verified against the publisher record, for example:

```bibtex
journal = "{IEEE Transactions on Electron Devices}",
journal = "{IEEE Journal of Solid-State Circuits}",
```

**Abbreviated forms are optional**, not required. Use them only as a deliberate,
**consistent** layout-compression choice when references spill or a hard page
limit leaves no better fix (after prose cuts and float adjustments). Do not
abbreviate journal names merely to make entries look more uniform.

When abbreviating, pick **one style for the whole file** and apply it
consistently. Common compact IEEE forms include:

```bibtex
journal = "{IEEE JSSC}",
journal = "{IEEE TCAS-I}",
journal = "{IEEE TCAS-II}",
journal = "{IEEE TED}",
journal = "{IEEE JFLEX}",
```

Alternatively, keep full titles in `reference.bib` and rely on `IEEEabrv.bib`
with `\bibliography{./IEEEabrv,./reference}` so BibTeX expands abbreviations at
render time—without editing verified `journal` fields by hand.

Within a chosen style, avoid awkward hybrids in the same file:

- mixing full `IEEE Transactions on ...` titles with hand-abbreviated fragments,
- `IEEE TCAS-II Exp. Briefs` when `IEEE TCAS-II` suffices,
- inconsistent word-by-word fragments such as `IEEE J. Flexible Electron.` next to
  `IEEE JSSC`.

Non-IEEE journals may keep publisher-standard full names or their conventional
abbreviations, e.g. `Analog Integrated Circuits and Signal Processing`.

## 8. Bibliography Maintenance Workflow

Recommended workflow:

1. collect reference PDFs into `references/` (or `paper/references/`) using the BibTeX key as filename,
2. verify cited entries in `references.bib` (or `paper/reference.bib`),
3. build with `ieee-manuscript-layout/scripts/build_paper.sh` (auto-detects root `main.tex` or `paper/*.tex`),
4. inspect the rendered references in the PDF and confirm zero warnings in the
   `.blg` log (when batch-adding entries, validate the full `.bib` against
   `IEEEtran.bst` in a clean BibTeX pass),
5. let `.latexmkrc` remove intermediate files after a successful build.

Every reference cited in the manuscript TeX files is high priority for full
metadata verification even if a local PDF is not yet available.

## 9. Full-Text `Ref-to-TeX` Claim Verification (L2 Gate)

L1 bibliographic verification cannot detect in-text misattributions, copied
formula typos, percentage inversions, scope drift, or simulated-as-measured
errors. Before submission, run an L2 full-text cross-check using materialized
`papers/<slug>/{paper.md, analysis.md, provenance.json}`:

1. **Extract every `\cite{...}` occurrence** across prose, equations, tables,
   and captions in `*.tex`.
2. **Verify positive claims against `paper.md` / `analysis.md`**:
   - exact equations, constants, signs, and denominators;
   - exact numeric values, units, and direction of change (e.g. "reduced *by*
     X%" vs. "reduced *to* X%");
   - evaluation regime, baseline scope, and whether a cited result is
     **measured**, **simulated**, or **analytical**.
3. **Run negative searches directly on `paper.md`**: when a manuscript cites a
   paper for a specific named method, distribution, model, or parameter, grep
   `paper.md` to confirm it actually appears (0 hits indicates misattribution).
4. **Enforce fail-closed disclosure**: references with
   `"source_backend": "metadata_only_paywalled"` (`full_text_available: false`)
   must be recorded as `METADATA_VERIFIED / FULLTEXT_UNAVAILABLE` in
   `references_crosscheck_audit.md`. Never fabricate full-text quotes, and do
   not retain sole-source unverified numerical claims resting on unavailable
   full text.
5. **Persist the concordance table** in `references_crosscheck_audit.md`,
   linking each BibTeX key to `papers/<slug>/{analysis.md,paper.md}` alongside
   its L1/L2 verdict and itemized fixes.
