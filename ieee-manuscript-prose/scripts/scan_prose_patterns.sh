#!/usr/bin/env bash
# Quick audit pass for common IEEE prose, caption, and parenthetical issues
# (ieee-manuscript-prose/reference.md §3–§4 and ieee-manuscript-figures/reference.md §3).
set -euo pipefail

if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
elif [ -n "${TEX_GLOB:-}" ]; then
  # shellcheck disable=SC2206
  TARGETS=(${TEX_GLOB})
elif [ -f "main.tex" ]; then
  TARGETS=("main.tex")
elif compgen -G "paper/*.tex" >/dev/null; then
  TARGETS=(paper/*.tex)
else
  echo "Usage: $0 <file-or-dir> [...]" >&2
  echo "Or set TEX_GLOB, or run in a directory containing main.tex or paper/*.tex." >&2
  exit 1
fi

RG_TEX=(rg -n -P --glob '*.tex')
# Match non-comment LaTeX prefix: \\. consumes \%, \;, \\, etc., while an unescaped % stops the match.
NON_COMMENT='^(?:[^%\n\\]|\\.)*?'

echo "=== Semicolons in non-comment body (excludes LaTeX \\; math spacing; manual review) ==="
"${RG_TEX[@]}" "${NON_COMMENT};" "${TARGETS[@]}" || true

echo
echo "=== Em dashes --- in non-comment TeX (must report / remove) ==="
"${RG_TEX[@]}" "${NON_COMMENT}---" "${TARGETS[@]}" || true

echo
echo "=== Informal figure verbs / conversational connectors ==="
"${RG_TEX[@]}" "${NON_COMMENT}(\b(plots|plotted|hides|forms a loop)\b|\bThus,)" "${TARGETS[@]}" || true

echo
echo "=== Stray Markdown spans (\`...\` or **bold**) in non-comment TeX ==="
"${RG_TEX[@]}" "${NON_COMMENT}((?<!\`)(\`[^\`\n]+\`)(?!\`)|\*\*[^*\n]+\*\*)" "${TARGETS[@]}" || true

echo
echo "=== Stiff openers / weak phrasing (sample) ==="
"${RG_TEX[@]}" "${NON_COMMENT}(\bFor (the evaluation|comparison)\b|\breports\b.*\bonly\b|\bemploys Table\b)" "${TARGETS[@]}" || true

echo
echo "=== Italic math micro units (prefer upright \\textmu m) ==="
"${RG_TEX[@]}" "${NON_COMMENT}(\\\\mu\\\\,\\\\mathrm\{m\}|\\\\mu\\\\mathrm\{m\}|\\\$\\\\mu\\\$m)" "${TARGETS[@]}" || true

echo
echo "=== Internal pipeline / collection artifacts (manual review) ==="
"${RG_TEX[@]}" -i "${NON_COMMENT}\b(source-pdf|uncached|unparsed|pdf-gated|raw payload|scraper|crawler)\b" "${TARGETS[@]}" || true

echo
echo "=== Chronological lab-diary / patch-log wording (manual review) ==="
"${RG_TEX[@]}" -i "${NON_COMMENT}\b(preflight|legacy imported|initial manual audit|extended [^\n]{0,25}round|repaired [^\n]{0,25}(issues|bugs) in our|prior to the [^\n]{0,25}repair)\b" "${TARGETS[@]}" || true

echo
echo "=== Equation prefix Eq./Eqs./Equation~(ref) (prefer In (\ref{...})) ==="
"${RG_TEX[@]}" "${NON_COMMENT}(?<![A-Za-z])(?:Eqs?\.|Equation)(?:~|\s)*\(\\\\ref\{" "${TARGETS[@]}" || true

echo
echo "=== Heading hierarchy, captions, parentheticals, abstract, unref eqs & tabcolsep ==="
python3 - "${TARGETS[@]}" <<'PY'
import re, sys
from pathlib import Path

def strip_comments(text: str) -> str:
    return "\n".join(re.sub(r"(?<!\\)%.*", "", line) for line in text.splitlines())

def extract_braced(text: str, start: int) -> tuple[str, int]:
    depth, i = 0, start
    while i < len(text):
        ch = text[i]
        if ch == "\\" and i + 1 < len(text):
            i += 2
            continue
        if ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return text[start + 1 : i], i + 1
        i += 1
    return text[start + 1 :], len(text)

def strip_texorpdfstring(s: str) -> str:
    out = []
    i = 0
    token = "\\texorpdfstring{"
    while i < len(s):
        pos = s.find(token, i)
        if pos == -1:
            out.append(s[i:])
            break
        out.append(s[i:pos])
        tex_arg, next_i = extract_braced(s, pos + len(token) - 1)
        if next_i < len(s) and s[next_i] == "{":
            _, after_pdf = extract_braced(s, next_i)
        else:
            after_pdf = next_i
        out.append(tex_arg)
        i = after_pdf
    return "".join(out)

def plain_heading_words(s: str) -> list[str]:
    s = strip_texorpdfstring(s)
    s = s.replace("\\\\", " ")
    s = re.sub(r"\$[^$]*\$", " MATH ", s)
    s = re.sub(r"\\[a-zA-Z]+\*?", " ", s)
    s = re.sub(r"[{}~]", " ", s)
    return [w for w in s.split() if w]

def hyphenated_stats(words: list[str]) -> tuple[int, bool]:
    # Count compound modifiers like Physics-Diagnosed, excluding numeric ranges (R1--R5, 4--7T)
    flags = [bool("-" in w and "--" not in w and re.search(r"[A-Za-z]-[A-Za-z]", w)) for w in words]
    adjacent = any(a and b for a, b in zip(flags, flags[1:]))
    return sum(flags), adjacent

def is_abc_grab_bag(s: str) -> bool:
    return bool(re.search(r",\s+[^,\n]+,\s+and\s+", s, flags=re.I))

TRIVIAL_PCT_RE = re.compile(
    r"(?<!\d)(?:\$?[1-9]/10\$?\s*\(\s*\$?[1-9]0(?:\.0)?\\?%\$?\s*\)"
    r"|\$?([1-5])/\1\$?\s*\(\s*\$?100(?:\.0)?\\?%\$?\s*\))"
)

paths = []
for arg in sys.argv[1:]:
    p = Path(arg)
    if p.is_dir():
        paths.extend(sorted(p.rglob("*.tex")))
    elif p.is_file():
        paths.append(p)

for p in paths:
    raw = p.read_text(encoding="utf-8", errors="ignore")
    clean = strip_comments(raw)

    # 0. Heading hierarchy craft (\title, \section, \subsection, \item \emph{...})
    title_norm = ""
    for m in re.finditer(r"\\title\{", clean):
        content, _ = extract_braced(clean, m.end() - 1)
        words = plain_heading_words(content)
        hy, _ = hyphenated_stats(words)
        title_norm = " ".join(words).lower()
        ln = clean[: m.start()].count("\n") + 1
        if len(words) > 13 or hy >= 4:
            print(f"  [TITLE STACKED/LONG] {p}:{ln} ({len(words)}w, {hy} hyphenated): {' '.join(content.split())}")

    for cmd, max_w, label in [
        ("section", 6, "SECTION"),
        ("subsection", 8, "SUBSECTION"),
    ]:
        for m in re.finditer(rf"\\{cmd}\*?\{{", clean):
            content, _ = extract_braced(clean, m.end() - 1)
            words = plain_heading_words(content)
            hy, adj = hyphenated_stats(words)
            ln = clean[: m.start()].count("\n") + 1
            reasons = []
            if is_abc_grab_bag(content):
                reasons.append("A,B,and-C grab-bag")
            if len(words) > max_w:
                reasons.append(f"{len(words)}w>{max_w}w")
            if hy >= 3 or adj:
                reasons.append(f"{hy} hyphenated" + (" (stacked)" if adj else ""))
            if cmd == "section" and title_norm and len(words) >= 4 and " ".join(words).lower() in title_norm:
                reasons.append("copies paper title")
            if reasons:
                print(f"  [{label} HEADING] {p}:{ln} ({', '.join(reasons)}): {' '.join(content.split())}")

    for m in re.finditer(r"\\item\s+\\emph\{", clean):
        content, _ = extract_braced(clean, m.end() - 1)
        # Strip trailing parenthetical condition tags like (R1, 0.20--0.35 V) before counting lead-in words
        lead = re.sub(r"\([^)]*\)", "", content)
        words = plain_heading_words(lead)
        hy, adj = hyphenated_stats(words)
        ln = clean[: m.start()].count("\n") + 1
        if len(words) > 7 or is_abc_grab_bag(lead) or hy >= 3 or (adj and len(words) >= 5):
            print(f"  [LEAD-IN LONG] {p}:{ln} ({len(words)}w, {hy} hyphenated): {' '.join(content.split())[:85]}")

    # 1. Overlong figure/table captions (>35 words)
    for m in re.finditer(r"\\caption\{", clean):
        content, _ = extract_braced(clean, m.end() - 1)
        words = len(re.sub(r"\\[a-zA-Z]+\*?", " ", content).split())
        if words > 35:
            ln = clean[: m.start()].count("\n") + 1
            snippet = " ".join(content.split())[:95]
            print(f"  [CAPTION >35w] {p}:{ln} ({words}w): {snippet}...")

    # 2. Abstract word count (>250w journal ceiling)
    abs_m = re.search(r"\\begin\{abstract\}(.*?)\\end\{abstract\}", clean, flags=re.S)
    if abs_m:
        abs_raw = abs_m.group(1)
        abs_no_pending = re.sub(r"\\pending\{[^{}]*\}", " ", abs_raw)
        w_all = len(re.findall(r"\b\w[\w-]*\b", re.sub(r"\\[a-zA-Z]+\*?", " ", abs_raw)))
        w_clean = len(re.findall(r"\b\w[\w-]*\b", re.sub(r"\\[a-zA-Z]+\*?", " ", abs_no_pending)))
        if w_all > 250 or w_clean > 250:
            ln = clean[: abs_m.start()].count("\n") + 1
            extra = f", {w_clean}w excl. \\pending" if w_clean != w_all else ""
            print(f"  [ABSTRACT >250w] {p}:{ln} ({w_all}w{extra}; target <=250w)")

    # 3. Unreferenced numbered equations (\label{eq:...}) & crushed \tabcolsep (<2.5pt)
    for m in re.finditer(r"\\label\{(eq:[^}]+)\}", clean):
        lbl = m.group(1)
        if not re.search(rf"\\(?:eq)?ref\{{{re.escape(lbl)}\}}", clean):
            ln = clean[: m.start()].count("\n") + 1
            print(f"  [UNREF EQ] {p}:{ln}: \\label{{{lbl}}} never referenced via \\ref")

    for m in re.finditer(r"\\setlength\{\\tabcolsep\}\{([0-9.]+)\s*pt\}", clean):
        val = float(m.group(1))
        if val < 2.5:
            ln = clean[: m.start()].count("\n") + 1
            print(f"  [TABCOLSEP <2.5pt] {p}:{ln}: {val}pt (keep >=2.5pt)")

    # 4. Prose parenthetical density, long parentheticals (>=15w), multi-paren sentences & trivial-fraction %
    body = clean.split("\\begin{abstract}", 1)[-1]
    prose = re.sub(
        r"\\begin\{(table\*?|equation|align\*?|algorithm|figure\*?)\}.*?\\end\{\1\}",
        "",
        body,
        flags=re.S,
    )
    prose_words = len(re.sub(r"\\[a-zA-Z]+\*?", " ", prose).split())
    parens = []
    for m in re.finditer(r"(?<!\\)\(([^()\n]{4,})\)", prose):
        inside = m.group(1).strip()
        if inside.startswith("\\ref") or inside.startswith("\\eqref"):
            continue
        parens.append(inside)
    if parens and prose_words > 0:
        ratio = prose_words / len(parens)
        if ratio < 40.0:
            print(
                f"  [PAREN DENSITY] {p}: {len(parens)} parentheticals in ~{prose_words} prose words "
                f"(1 every {ratio:.1f} words; target >=40-45)"
            )
    in_env = 0
    for idx, line in enumerate(clean.splitlines(), 1):
        if re.search(r"\\begin\{(table\*?|equation|align\*?|algorithm|figure\*?)\}", line):
            in_env += 1
        if in_env == 0:
            for m in TRIVIAL_PCT_RE.finditer(line):
                print(f"  [TRIVIAL PCT] {p}:{idx}: {m.group(0)}")
            for m in re.finditer(r"(?<!\\)\(([^()\n]{4,})\)", line):
                inside = m.group(1).strip()
                if inside.startswith("\\ref") or inside.startswith("\\eqref"):
                    continue
                wc = len(re.sub(r"\\[a-zA-Z]+\*?", " ", inside).split())
                if wc >= 15:
                    print(f"  [LONG PAREN {wc}w] {p}:{idx}: ({inside[:90]}...)")
            for sent in re.split(r"(?<=[.!?])\s+", line):
                s_parens = [
                    m.group(1).strip()
                    for m in re.finditer(r"(?<!\\)\(([^()\n]{4,})\)", sent)
                    if not m.group(1).strip().startswith(("\\ref", "\\eqref"))
                    and not re.fullmatch(r"[A-Za-z0-9/\\-]+", m.group(1).strip())
                ]
                if len(s_parens) >= 4:
                    print(f"  [MULTI-PAREN SENT] {p}:{idx}: {len(s_parens)} non-acronym parentheticals in one sentence")
        if re.search(r"\\end\{(table\*?|equation|align\*?|algorithm|figure\*?)\}", line):
            in_env = max(0, in_env - 1)
PY

echo
echo "Done. Rewrite hits using ieee-manuscript-prose/reference.md §3–§4 and ieee-manuscript-figures/reference.md §3."
